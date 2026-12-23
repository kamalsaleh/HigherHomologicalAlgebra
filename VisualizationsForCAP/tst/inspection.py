# SPDX-License-Identifier: GPL-2.0-or-later
"""Browser regression for the exported Ext example."""
import os
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright


def scene(page):
    return page.evaluate("""() => ({
        pos, camera: camera(), step: frames[pos], vertices: current.vs,
        edges: Object.keys(current.es), policy: $('policy').value,
        view: $('view').value, mode: $('mode').value
    })""")


with sync_playwright() as playwright:
    browser = playwright.chromium.launch(executable_path=os.getenv("CHROMIUM"))
    page = browser.new_page(viewport={"width": 1280, "height": 960})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto(Path(sys.argv[1]).resolve().as_uri())
    page.uncheck("#motion")
    page.evaluate("frames.forEach((id, i) => go(i))")
    panel = page.locator("#inspect")
    for space in (True, False):
        page.set_checked("#space", space)
        before = scene(page)
        for key in ("graph.chain[0]", "graph.homArrows[0]", "graph.roots.at(-1)"):
            arrow = page.evaluate(key)
            page.locator(f'#world [data-id="{arrow}"] text').click()
            assert panel.locator("pre").count() > 0
            assert scene(page) == before
            panel.get_by_text("Open matrices", exact=True).click()
            page.click("#back")
            assert scene(page) == before
            assert page.evaluate("inspected") == arrow
            page.keyboard.press("Escape")
        vertex = page.evaluate("graph.ext.cycles")
        page.locator(f'#world [data-id="{vertex}"] text').click()
        assert "Rank 2" in panel.inner_text()
        assert scene(page) == before
        page.keyboard.press("Escape")
    assert not errors, errors
    browser.close()
