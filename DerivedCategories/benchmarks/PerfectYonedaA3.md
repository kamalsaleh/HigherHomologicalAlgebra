# Two models of perfect complexes over A3

Run `gap -q -A DerivedCategories/benchmarks/PerfectYonedaA3.g </dev/null` from the repository root with the packages installed. Repeat in fresh processes to avoid reusing cached answers.

For the rational path algebroid on $u \xrightarrow{a} v \xrightarrow{b} w$, take the two complexes $X=(u\to v)$ and $Y=(v\to w)$ in degrees 0 and 1. Compute the endomorphism dimension and Krull–Schmidt decomposition of $X\oplus Y\oplus X$. Then construct the cone of the identity on $X$ and test whether it is zero. Repeat with the images under the perfect Yoneda equivalence.

The table reports GAP CPU milliseconds from three fresh GAP 4.14 processes without Hecke. Each pair of rows compares the same operation. The final row measures a separate application of the inverse functor.

| Operation | Model | Run 1 | Run 2 | Run 3 | Median |
| --- | --- | ---: | ---: | ---: | ---: |
| Endomorphism dimension | Matrices | 144 | 156 | 182 | 156 |
| Endomorphism dimension | Roofs | 1187 | 1424 | 1274 | 1274 |
| Krull–Schmidt | Matrices | 2327 | 2471 | 2468 | 2468 |
| Krull–Schmidt | Roofs | 85654 | 88732 | 87838 | 87838 |
| Identity cone and zero test | Matrices | 29 | 30 | 30 | 30 |
| Identity cone and zero test | Roofs | 694 | 294 | 277 | 294 |
| Inverse on the identity of F(X) | Roofs to matrices | 376 | 325 | 266 | 325 |

Both models returned dimension 5, three summands and a zero cone in all runs. The timings exclude package loading, functor construction and initial input conversion. Operations within a run can reuse previous calculations. In particular, decomposition follows the dimension computation. These are measurements for this workload alone.
