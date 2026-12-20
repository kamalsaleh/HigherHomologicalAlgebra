# Nakayama without presheaves

Run from the repository root in separate GAP processes with the packages installed.

```sh
gap -q -A <<'GAP'
Read( "HomotopyCategories/benchmarks/IntrinsicNakayamaA3.g" );
r := BenchmarkIntrinsicNakayamaA3( );;
QUIT;
GAP
gap -q -A <<'GAP'
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
Read( "HomotopyCategories/benchmarks/IntrinsicNakayamaA3.g" );
r := BenchmarkIntrinsicNakayamaA3( );;
QUIT;
GAP
```

Both runs begin with the matrix complex given by the first arrow in degrees -1 and 0, over the rationals. Timings are GAP 4.14 CPU seconds without Hecke. The clock starts after creating the seed and includes constructing the functors during traversal.

| Radius two | Algebroid | Presheaves |
| --- | ---: | ---: |
| Traversal | 19.253 | 39.607 |
| Mesh checks | 1.216 | 0.813 |
| Combined | 20.469 | 40.420 |
| Independent run, combined | 17.970 | 36.480 |

The eight vertices, eight directed edges, valuations and partial translation and suspension maps agreed. Each run checked six mesh relations. FunctorCategories was unloaded for both algebroid runs.

## Why the construction terminates

For a directed split algebroid the nonidentity off-diagonal Hom spaces form the radical. A length-n string of basis morphisms from v0 through vn indexes a copy of v0 for every dual basis vector of Hom(X^i,vn), in degree i-n. This is the normalized bar resolution of the dual Hom functor. Its faces act on the representable, compose adjacent factors, or act on the dual Hom space. The vertical differential has sign (-1)^n. For the inverse, reverse the algebroid and transpose back. The two degree reversals give degree i+n. The maximum length is strictly smaller than the number of vertices, but the number of strings can grow exponentially.

For a path algebra we use only vertices and generating arrows. With Hom dimension matrix D and generator count matrix G, the equality D = I + GD certifies the path count by first arrow. The standard two-term resolution suffices here. In the first experiment the full normalized bar construction took 42.923 seconds including checks on A3.

A separate one-object test checks for a basis coordinate giving a symmetric nondegenerate product pairing. This identifies the dual bimodule with the regular bimodule. Failure to find such a coordinate is inconclusive. The algebroid method returns fail for unsupported cycles. The presheaf route remains available separately.
