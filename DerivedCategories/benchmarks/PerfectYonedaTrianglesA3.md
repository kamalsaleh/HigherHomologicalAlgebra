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

Both runs start at the middle simple in degree zero. The matrix run lifts it through the inverse perfect Yoneda equivalence before timing. Each expansion still constructs an AR triangle in the perfect derived category. It then transports the almost vanishing map, completes it in the homotopy category and simplifies the middle term. The baseline uses roofs in the bounded derived category directly.

GAP 4.14 CPU seconds without Hecke, excluding setup and seed conversion.

| Measurement | Matrices | Roofs |
| --- | ---: | ---: |
| Traversal | 84.381 | 458.814 |
| Six mesh checks | 1.064 | 111.662 |
| Combined | 85.445 | 570.476 |
| Independent run, combined only | 81.678 | 651.890 |

The two models gave eight vertices at depths 0, 1, 1, 2, 2, 2, 2, 2 and eight arrows of valuation (1,1). All six mesh equations held. The directed edge sets, partial translations and partial suspensions agreed in the instrumented run. Neither run left an unresolved interior direction. Missing image indices describe the finite window only. Timing ratios depend on this seed and radius.
