#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Run PackageJanitor GAP tests with a bounded pool of POSIX processes."""
import argparse
import asyncio
from collections import Counter, deque
import json
import math
import os
from pathlib import Path
import random
import re
import signal
import time
import tempfile
from contextlib import asynccontextmanager

SETUP = "tst/100_LoadPackage.tst"


def discover(args):
    groups = []
    order = args.recnames
    if order == "random":
        order = random.choice(["normal", "reversed"])
    modes = ["normal", "reversed"] if order == "both" else [order]
    for root in args.packages:
        state = root / ".parallel-tests"
        state.mkdir(exist_ok=True)
        manifest = state / "failed.json"
        files = sorted(p.relative_to(root).as_posix()
                       for p in (root / "tst").rglob("*.tst") if p.is_file())
        if not files:
            raise SystemExit(f"No GAP tests in {root}/tst")
        # AutoDoc "Single" fragments can depend on previous blocks in the
        # same source. Keep their lexicographic TestDirectory order.
        units = {}
        for f in files:
            if "\n" in f or "\r" in f:
                raise SystemExit(f"Unsupported test path {f!r}")
            key = source(root / f).rsplit(":", 1)[0] or f
            units.setdefault(key, []).append(f)
        if args.failed:
            previous = json.loads(manifest.read_text()) if manifest.exists() else []
            missing = {f for _, f in previous} - set(files)
            if missing:
                raise SystemExit(f"{root}: missing rerun files {sorted(missing)}")
            selected = set(map(tuple, previous))
        else:
            selected = {(mode, f) for mode in modes for key, unit in units.items()
                        for f in unit if args.filter.lower() in (key + " " + f).lower()}
        for mode in ("normal", "reversed"):
            pending = deque(unit for unit in units.values()
                            if any((mode, f) in selected for f in unit))
            if pending:
                groups.append((root, mode, pending))
    return groups


def source(path):
    with path.open(errors="replace") as stream:
        for i, line in enumerate(stream):
            if i > 30:
                break
            match = re.match(r"# (.+\.g[di]?:\d+(?:-\d+)?)\s*$", line)
            if match:
                return match[1]
    return ""


def save_json(path, data):
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
    tmp.replace(path)


def number(path):
    try:
        return int(Path(path).read_text())
    except (OSError, ValueError):
        return None


def capacity():
    cpu = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else os.cpu_count() or 1
    try:
        quota, period = Path("/sys/fs/cgroup/cpu.max").read_text().split()
        if quota != "max":
            cpu = min(cpu, max(1, int(quota) // int(period)))
    except (OSError, ValueError):
        pass
    available = None
    try:
        available = int(re.search(r"MemAvailable:\s+(\d+)", Path("/proc/meminfo").read_text())[1])
    except (OSError, TypeError):
        pass
    limit = number("/sys/fs/cgroup/memory.max")
    used = number("/sys/fs/cgroup/memory.current")
    if limit is not None and used is not None:
        free = max(0, limit - used) // 1024
        available = min(available, free) if available is not None else free
    return cpu, available


def auto_jobs(units, times, private_kib):
    cpu, available = capacity()
    # Reserve 25% of available memory. Use at least 512 MiB per worker.
    budget = max(512 * 1024, int(private_kib * 1.25))
    memory = max(1, int(available * .75) // budget) if available is not None else 2
    costs = [sum(times.get(f, 0) for f in unit) for unit in units]
    longest = max(costs, default=0)
    useful = math.ceil(sum(costs) / longest) if longest and all(costs) else 2
    return max(1, min(len(units), cpu, memory, useful, 4))


def snapshot(line):
    keys = ("partial", "full", "pss_kib", "private_dirty_kib", "shared_dirty_kib", "rss_kib")
    values = list(map(int, line.split()[1:]))
    if len(values) != len(keys):
        raise RuntimeError("Incomplete GAP memory report")
    return dict(zip(keys, values))


def measurement(samples):
    before, after = samples
    return dict(before=before, after=after,
                delta={key: after[key] - before[key] for key in before})


async def probe(server, records, repetitions):
    for _ in range(repetitions):
        for kind in ("control", "partial", "full", "flush", "start"):
            async with server.child(["PJ_GC_" + kind]) as stream:
                samples = [snapshot(line) async for line in stream if line.startswith(b"PJ_MEM ")]
            if len(samples) != 2:
                raise RuntimeError("GAP memory probe failed")
            row = measurement(samples)
            records.append(dict(kind=kind, **row))
            delta = row["delta"]
            print(f"GC probe {kind}: private dirty {delta['private_dirty_kib']/1024:+.1f} MiB, "
                  f"partial={delta['partial']} full={delta['full']}", flush=True)


async def monitor(pids, stats):
    while True:
        total = 0
        for pid in list(pids):
            try:
                raw = Path(f"/proc/{pid}/smaps_rollup").read_text()
            except OSError:
                continue
            fields = dict(re.findall(r"^(\w+):\s+(\d+)", raw, re.M))
            total += int(fields.get("Pss", 0))
            dirty = int(fields.get("Private_Dirty", 0))
            stats["peak_private_dirty_kib"] = max(stats["peak_private_dirty_kib"], dirty)
        stats["peak_pss_kib"] = max(stats["peak_pss_kib"], total)
        await asyncio.sleep(.2)


async def start_gap(root, mode, memory, directory=None, skip_start_gc=False):
    env = dict(os.environ, PJ_RECNAMES=mode, PJ_WORKER="1")
    env.pop("PJ_FORK", None)
    env.pop("PJ_SKIP_START_GC", None)
    if skip_start_gc:
        env["PJ_SKIP_START_GC"] = "1"
    env.pop("PJ_MEMORY", None)
    if memory:
        env["PJ_MEMORY"] = "1"
    if directory:
        env["PJ_FORK"] = directory + "/"
    return await asyncio.create_subprocess_exec(
        "gap", "-q", "--quitonbreak", "tst/testall.g", cwd=root, env=env,
        stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.STDOUT, start_new_session=True,
        limit=16 * 1024 * 1024)


async def shutdown(proc, graceful):
    if graceful:
        proc.stdin.close()
        try:
            await asyncio.wait_for(proc.wait(), 2)
        except asyncio.TimeoutError:
            pass
    try:
        os.killpg(proc.pid, signal.SIGKILL)
    except ProcessLookupError:
        pass
    await proc.communicate()


async def response(proc, prefix, output=None):
    while True:
        line = await proc.stdout.readline()
        if not line:
            raise RuntimeError("GAP exited before " + prefix.decode())
        if output:
            output.write(line)
        if line.startswith(prefix):
            return line.strip()
        if not output:
            print(line.decode(errors="replace").rstrip(), flush=True)


class ForkServer:
    """One initialized GAP per package and RecNames order. Only the parent
    reads commands. Each child has its own output FIFO and private GAP state.
    """
    def __init__(self, proc, directory, pids):
        self.pids = pids
        self.proc = proc
        self.directory = Path(directory)
        self.lock = asyncio.Lock()
        self.serial = 0

    async def command(self, data, prefix):
        async with self.lock:
            self.proc.stdin.write(data)
            await self.proc.stdin.drain()
            return await asyncio.wait_for(response(self.proc, prefix), 10)

    @asynccontextmanager
    async def child(self, unit):
        self.serial += 1
        path = self.directory / str(self.serial)
        os.mkfifo(path, 0o600)
        reader = asyncio.StreamReader(limit=16 * 1024 * 1024)
        pipe = os.fdopen(os.open(path, os.O_RDONLY | os.O_NONBLOCK), "rb", 0)
        transport, _ = await asyncio.get_running_loop().connect_read_pipe(
            lambda: asyncio.StreamReaderProtocol(reader), pipe)
        try:
            command = "\n".join(["PJ_FORK", *unit, "", path.name, ""])
            reply = await self.command(os.fsencode(command), b"PJ_PID ")
            pid = int(reply.split()[1])
            self.pids.add(pid)
            try:
                yield reader
            finally:
                self.pids.discard(pid)
            reply = await self.command(f"PJ_REAP\n{pid}\n".encode(), b"PJ_")
            if reply != b"PJ_EXIT":
                raise RuntimeError(f"GAP child {pid} exited abnormally in {unit}")
        finally:
            transport.close()
            path.unlink(missing_ok=True)


class AbortGroup(Exception):
    pass


async def run(args, groups):
    start = time.monotonic()
    counts = Counter()
    stop = asyncio.Event()
    histories = {}
    remaining = {}
    for root, mode, pending in groups:
        path = root / ".parallel-tests/timings.json"
        if root not in histories:
            histories[root] = json.loads(path.read_text()) if path.exists() else {}
        times = histories[root].setdefault(mode, {})
        remaining.setdefault(root, set()).update((mode, f) for unit in pending for f in unit)
        # Longest estimated example first. Never reorder fragments within it.
        ordered = sorted(pending, key=lambda u: -sum(times.get(f, 0) for f in u))
        pending.clear()
        pending.extend(ordered)
    total = sum(map(len, remaining.values()))
    print(f"{total} tests, jobs={args.jobs}, "
          f"{'fork per example' if args.fork else 'batch=' + str(args.batch)}, "
          f"RecNames={','.join(sorted({g[1] for g in groups}))}", flush=True)

    def report(root, mode, name, status, elapsed, log):
        counts[status] += 1
        origin = source(root / name)
        print(f"[{sum(counts.values())}/{total}] {status} {root.resolve().name}/"
              f"{name} [{mode}] {elapsed:.2f}s {origin}".rstrip(), flush=True)
        if status in ("PASS", "SKIP"):
            remaining[root].discard((mode, name))
            if status == "PASS":
                histories[root][mode][name] = round(elapsed, 6)
        else:
            print(f"  log {log}", flush=True)
            if args.fail_fast:
                stop.set()

    async def receive(reader, root, mode, name, output, log, samples):
        diff = skipped = False
        while True:
            line = await reader.readline()
            if not line:
                return "ERROR"
            output.write(line)
            output.flush()
            if args.memory and line.startswith(b"PJ_MEM "):
                samples.append(snapshot(line))
            if line.startswith(b"skipping: "):
                skipped = True
            if line.startswith(b"PJ_DIFF ") and not diff:
                diff = True
                number = line.split()[-1].decode(errors="replace")
                print(f"DIFF {root.resolve().name}/{name} [{mode}] line {number} "
                      f"{source(root / name)} -> {log}", flush=True)
                if args.fail_fast:
                    return "FAIL"
            if line == b"PJ_PASS\n":
                return "FAIL" if diff else ("SKIP" if skipped else "PASS")
            if line == b"PJ_FAIL\n":
                return "FAIL"

    async def execute(root, mode, name, proc=None, reader=None, setup_log=None):
        log = setup_log or root / ".parallel-tests" / mode / (name + ".log")
        log.parent.mkdir(parents=True, exist_ok=True)
        begin = time.monotonic()
        samples = []
        with log.open("wb") as output:
            async def exchange():
                if proc:
                    proc.stdin.write(os.fsencode(name) + b"\n")
                    await proc.stdin.drain()
                return await receive(proc.stdout if proc else reader, root, mode, name, output, log, samples)
            try:
                status = await asyncio.wait_for(exchange(), args.timeout or None)
            except asyncio.TimeoutError:
                status = "TIMEOUT"
            except (BrokenPipeError, ConnectionResetError, ValueError):
                status = "ERROR"
        elapsed = time.monotonic() - begin
        if len(samples) == 2 and not setup_log:
            stats["files"][name] = measurement(samples)
        if setup_log:
            print(f"SETUP {root.resolve().name}/{name} [{mode}] {status} {elapsed:.2f}s",
                  flush=True)
            if status != "PASS":
                raise AbortGroup(f"setup failed, see {log}")
        else:
            report(root, mode, name, status, elapsed, log)
        return status

    async def group(root, mode, pending):
        folder = root / ".parallel-tests" / mode
        folder.mkdir(parents=True, exist_ok=True)
        explicit = [SETUP] in pending
        if explicit:
            pending.remove([SETUP])
        serial = 0

        async def initialize(proc):
            nonlocal serial, explicit
            pids.add(proc.pid)
            serial += 1
            index = serial
            log = folder / f"startup-{index}.log"
            begin = time.monotonic()
            with log.open("wb") as output:
                try:
                    await asyncio.wait_for(response(proc, b"PJ_READY", output),
                                           args.timeout or None)
                except (RuntimeError, asyncio.TimeoutError) as exc:
                    reason = "TIMEOUT" if isinstance(exc, asyncio.TimeoutError) else "ERROR"
                    raise AbortGroup(f"{reason} during GAP startup, see {log}") from exc
            print(f"START {root.resolve().name} [{mode}] pid={proc.pid} "
                  f"{time.monotonic()-begin:.2f}s", flush=True)
            if (root / SETUP).exists():
                setup_log = None if explicit else folder / f"setup-{index}.log"
                explicit = False
                status = await execute(root, mode, SETUP, proc=proc, setup_log=setup_log)
                if status != "PASS":
                    raise AbortGroup("package setup failed")

        async def plain():
            while (pending or explicit) and not stop.is_set():
                # Reserve work before starting GAP, including on the last batch.
                unit = pending.popleft() if pending else []
                proc = await start_gap(root, mode, args.memory)
                clean = False
                try:
                    await initialize(proc)
                    for index in range(args.batch):
                        if stop.is_set():
                            break
                        if index:
                            if not pending or not clean:
                                break
                            unit = pending.popleft()
                        clean = True
                        for name in unit:
                            status = await execute(root, mode, name, proc=proc)
                            if status not in ("PASS", "SKIP"):
                                clean = False
                            if status in ("TIMEOUT", "ERROR") or stop.is_set():
                                break
                finally:
                    await shutdown(proc, clean)
                    pids.discard(proc.pid)

        async def forked(server):
            while pending and not stop.is_set():
                unit = pending.popleft()
                async with server.child(unit) as reader:
                    for name in unit:
                        status = await execute(root, mode, name, reader=reader)
                        if status in ("ERROR", "TIMEOUT") or stop.is_set():
                            raise AbortGroup(f"stopping fork group at {name}")

        async def pool(worker):
            jobs = args.jobs
            if jobs == "auto":
                jobs = auto_jobs(pending, histories[root][mode], previous_peak)
                print(f"AUTO {root.resolve().name} [{mode}] jobs={jobs}", flush=True)
            stats["jobs"] = jobs
            tasks = [asyncio.create_task(worker())
                     for _ in range(min(jobs, max(1, len(pending))))]
            try:
                await asyncio.gather(*tasks)
            finally:
                for task in tasks:
                    task.cancel()
                await asyncio.gather(*tasks, return_exceptions=True)

        if not args.fork:
            await pool(plain)
            return
        with tempfile.TemporaryDirectory(prefix="pj-") as directory:
            proc = await start_gap(root, mode, args.memory, directory, args.skip_start_gc)
            clean = False
            try:
                await initialize(proc)
                server = ForkServer(proc, directory, pids)
                if args.parent_gc:
                    await server.command(b"PJ_COLLECT\n", b"PJ_COLLECTED")
                if args.probes:
                    await probe(server, stats["probes"], args.probes)
                await pool(lambda: forked(server))
                clean = True
            finally:
                await shutdown(proc, clean)

    aborted = False
    for root, mode, pending in groups:
        if stop.is_set():
            break
        pids = set()
        path = root / ".parallel-tests" / mode / "memory.json"
        previous_peak = 0
        if args.jobs == "auto" and path.exists():
            previous_peak = json.loads(path.read_text()).get("peak_private_dirty_kib", 0)
        stats = dict(peak_pss_kib=0, peak_private_dirty_kib=0, files={}, probes=[],
                     fork=args.fork, parent_gc=args.parent_gc, skip_start_gc=args.skip_start_gc)
        sampler = asyncio.create_task(monitor(pids, stats)) if args.memory else None
        try:
            await group(root, mode, pending)
        except (AbortGroup, RuntimeError, OSError, asyncio.TimeoutError) as exc:
            print(f"ERROR {root.resolve().name} [{mode}] {exc}", flush=True)
            aborted = True
            if args.fail_fast:
                break
        finally:
            if sampler:
                sampler.cancel()
                await asyncio.gather(sampler, return_exceptions=True)
                save_json(path, stats)
                print(f"Sampled peak GAP PSS {stats['peak_pss_kib']/1024:.1f} MiB -> {path}")
    for root, entries in remaining.items():
        save_json(root / ".parallel-tests/failed.json", sorted(entries))
        save_json(root / ".parallel-tests/timings.json", histories[root])
    print(f"{dict(counts)}  unrun={total - sum(counts.values())}  "
          f"wall={time.monotonic() - start:.2f}s")
    return int(aborted or any(remaining.values()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("packages", nargs="+", type=Path)
    parser.add_argument("--failed", action="store_true")
    parser.add_argument("--jobs", default=os.getenv("JOBS", "2"))
    parser.add_argument("--batch", type=int, default=os.getenv("BATCH", "1"))
    parser.add_argument("--timeout", type=int, default=os.getenv("TIMEOUT", "0"))
    parser.add_argument("--filter", default=os.getenv("FILTER", ""))
    parser.add_argument("--fail-fast", action="store_true", default=os.getenv("FAIL_FAST") == "1")
    parser.add_argument("--recnames", default=os.getenv("RECNAMES", "random"))
    parser.add_argument("--fork", action="store_true", default=os.getenv("FORK") == "1")
    parser.add_argument("--memory", action="store_true", default=os.getenv("MEMORY") == "1")
    parser.add_argument("--parent-gc", action="store_true", default=os.getenv("PARENT_GC") == "1")
    parser.add_argument("--probes", type=int, default=os.getenv("GC_PROBE", "0"))
    parser.add_argument("--skip-start-gc", action="store_true", default=os.getenv("SKIP_START_GC") == "1")
    args = parser.parse_args()
    if args.skip_start_gc and not args.fork:
        parser.error("SKIP_START_GC requires FORK=1")
    if args.probes < 0 or ((args.probes or args.parent_gc) and not args.fork):
        parser.error("GC_PROBE needs a nonnegative count. GC_PROBE and PARENT_GC require FORK=1")
    args.memory = args.memory or bool(args.probes)
    if args.memory and not Path("/proc/self/smaps_rollup").is_file():
        parser.error("MEMORY requires Linux /proc/self/smaps_rollup")
    if args.jobs != "auto":
        if not args.jobs.isdecimal() or int(args.jobs) < 1:
            parser.error("JOBS must be auto or a positive integer")
        args.jobs = int(args.jobs)
    if args.batch < 1 or args.timeout < 0:
        parser.error("JOBS and BATCH must be positive, TIMEOUT nonnegative")
    if args.recnames not in ("normal", "reversed", "random", "both"):
        parser.error("RECNAMES must be normal, reversed, random or both")
    groups = discover(args)
    if not groups:
        if args.failed:
            print("No failed tests to rerun")
            return 0
        parser.error("No matching tests")
    return asyncio.run(run(args, groups))


if __name__ == "__main__":
    raise SystemExit(main())
