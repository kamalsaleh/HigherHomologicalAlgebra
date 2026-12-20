# A radius-two Auslander–Reiten window for rational A3

Run each command from the repository root in a fresh GAP process.

```sh
gap -q -A DerivedCategories/benchmarks/PerfectYonedaTrianglesA3.g <<'GAP'
r := BenchmarkPerfectYonedaTrianglesA3( true );;
Print( Set( List( r.arrows, e -> [ e.source, e.target ] ) ), "\n" );
QUIT;
GAP
gap -q -A DerivedCategories/benchmarks/PerfectYonedaTrianglesA3.g <<'GAP'
r := BenchmarkPerfectYonedaTrianglesA3( false );;
Print( Set( List( r.arrows, e -> [ e.source, e.target ] ) ), "\n" );
QUIT;
GAP
```

Both runs start at the middle simple in degree zero. The matrix run lifts it through the inverse perfect Yoneda equivalence before timing. Once in the matrix model, it computes Nakayama images using projective or injective resolutions of presheaves, then computes radical annihilators and completes triangles in the homotopy category. The baseline uses roofs in the bounded derived category.

## Direct computation versus transport

For the previous transport algorithm run the first command on commit `b3ff84e`. It constructs a derived triangle at each expansion and transports its almost vanishing map. These measurements used the same benchmark script in separate GAP 4.14 processes without Hecke. Times are CPU seconds excluding setup and seed conversion.

| Computation | Previous transport | Direct |
| --- | ---: | ---: |
| Traversal | 70.299 | 30.804 |
| Six mesh checks | 1.018 | 0.764 |
| Combined | 71.317 | 31.568 |

Both runs produced eight vertices and the same eight directed arrows of valuation (1,1). The partial translations and suspensions agreed. Both verified all six mesh equations with no unresolved interior directions. The combined speedup was 2.26 times for this window. These are individual runs, not estimates of asymptotic performance.

## Earlier roof comparison

The original baseline on the same input took 458.814 CPU seconds for traversal and 570.476 including mesh checks. These historical measurements come from a separate session.
