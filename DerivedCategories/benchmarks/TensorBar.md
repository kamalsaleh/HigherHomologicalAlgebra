# Comparing the two bar resolutions

Run from the repository root with the packages installed. Each invocation starts a new GAP process.

```sh
for specialized in false true
do
    for run in 1 2 3
    do
        gap -q -A DerivedCategories/benchmarks/TensorBar.g <<GAP
BenchmarkTensorBar( $specialized );
QUIT;
GAP
    done
done
```

Both methods produce actual cochain complexes over the additive closure of the enveloping algebroid. The generic method realizes its signed faces and replays its cancellation plan. The specialized method prepends basis maps, constructs elementary tensors for the two outer faces and calls CAP's MinimalComplex. Both timings include well-definedness tests. The clock starts after construction of the input algebroid.

The augmentation column includes construction and exactness checks for both resolutions. The generic method evaluates on every vertex pair. The specialized method uses Yoneda and the diagonal presheaf. These checks certify the same exactness using different representations. TensorBarComparisonOrFail verifies the chain isomorphisms separately, outside the timings.

## GAP 4.14 CPU milliseconds without Hecke

Medians of three fresh processes per method. Combined columns are medians of per-run sums.

| Example | Method | Raw | Additional minimal | Both complexes | Augmentations | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| A3 | Generic | 310 | 620 | 930 | 1267 | 2292 |
| A3 | Tensor | 269 | 195 | 475 | 2122 | 2655 |
| Diamond | Generic | 286 | 811 | 1185 | 2704 | 3889 |
| Diamond | Tensor | 598 | 454 | 1052 | 10223 | 11196 |
| A4 | Generic | 307 | 417 | 724 | 2051 | 2775 |
| A4 | Tensor | 248 | 158 | 397 | 5783 | 6282 |

A3 is the free line, Diamond imposes equality of the two branches, and A4 kills both paths of length two. The raw term counts in homological order are (3,3,1), (4,5,2) and (4,3,2,1). The corresponding minimal counts are (3,2,0), (4,4,1) and (4,3,2,1).

## Individual runs

Each triple gives raw construction, additional minimization and both augmentation checks, in milliseconds.

- A3 Generic (310, 620, 1267), (279, 585, 1428), (531, 769, 1245)
- Diamond Generic (642, 543, 2704), (279, 1044, 3206), (286, 811, 2590)
- A4 Generic (307, 417, 2051), (343, 453, 3573), (299, 293, 1979)
- A3 Tensor (280, 195, 2242), (269, 264, 2122), (254, 148, 2083)
- Diamond Tensor (598, 454, 11012), (567, 406, 10223), (611, 507, 9908)
- A4 Tensor (211, 158, 6617), (271, 228, 5783), (248, 149, 5060)
