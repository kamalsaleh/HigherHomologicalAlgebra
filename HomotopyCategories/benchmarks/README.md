# Replacement on morphisms

The benchmark compares local lifts with the former adjunction calculation in GAP 4.14 without Julia or Hecke. Run the following in a fresh GAP process for each choice of example, multiplicity and order.

```gap
example := "long";;
copies := 2;;
recursiveFirst := true;;
ReadPackage( "HomotopyCategories", "benchmarks/Replacement.g" );
```

A3 and Beilinson use an arrow between stalks after mutating the first generator. The chain case uses the convolution of a three-term complex with two nonzero differentials over the second A3 mutation. Its source and target coincide, so constructing the target hits the cache. The long case takes direct sums of three consecutive shifts of the A3 stalks. Its differentials are zero. Multiplicity two doubles each summand.

The input morphisms are the first basis element and the sum of the first and last. In dimension one this second input is twice the first. Each run checks both outputs for congruence in the homotopy category. The recursive measurement calls the lift directly so that a cached functor result cannot hide the cost. The adjunction measurement includes the counit. The timings exclude setup of the category, sequence and input maps.

## Measurements

Each cell gives GAP CPU milliseconds and cumulative allocated MB (decimal), including garbage later collected. Each row is one fresh process. R and A indicate the first algorithm run, followed by the other algorithm on the same pair. Compare methods run first in separate processes to minimize cross-method cache effects. These are single runs in a shared environment, so small differences should be treated cautiously.

| Example | Copies | First | Source | Target | Recursive 1 | Recursive 2 | Adjunction 1 | Adjunction 2 |
|---|---:|:---:|---:|---:|---:|---:|---:|---:|
| A3 | 1 | R | 778 / 110.78 | 179 / 17.44 | 118 / 11.52 | 81 / 8.18 | 1594 / 166.75 | 34 / 2.55 |
| A3 | 1 | A | 830 / 111.80 | 163 / 19.72 | 125 / 10.10 | 86 / 8.60 | 1431 / 163.15 | 55 / 4.21 |
| Beilinson | 1 | R | 1086 / 195.50 | 310 / 32.40 | 117 / 13.41 | 133 / 10.38 | 2044 / 219.49 | 82 / 10.67 |
| Beilinson | 1 | A | 1349 / 198.65 | 268 / 27.39 | 101 / 13.37 | 96 / 12.10 | 1879 / 212.84 | 89 / 8.45 |
| chain | 1 | R | 979 / 146.33 | 0 / 0.00 | 216 / 25.37 | 200 / 22.97 | 2370 / 286.17 | 78 / 8.32 |
| chain | 1 | A | 973 / 146.33 | 0 / 0.00 | 220 / 24.46 | 273 / 24.05 | 2632 / 293.17 | 23 / 3.20 |
| long | 1 | R | 940 / 151.94 | 339 / 43.98 | 262 / 40.14 | 237 / 33.48 | 7411 / 805.90 | 3606 / 322.17 |
| long | 1 | A | 855 / 143.43 | 306 / 44.17 | 424 / 37.34 | 296 / 25.55 | 8398 / 866.89 | 3553 / 330.31 |
| long | 2 | R | 1198 / 162.26 | 493 / 52.35 | 464 / 56.39 | 396 / 46.89 | 25365 / 2060.74 | 5458 / 533.16 |
| long | 2 | A | 1133 / 162.26 | 492 / 52.36 | 940 / 53.66 | 492 / 48.67 | 23593 / 2030.68 | 5533 / 577.32 |

The recursive algorithm was faster on the first map in all five cases. On the repeated map, the cached adjunction calculation was competitive or faster on the two stalk examples and the three-term chain. The shifted sums continued to favor recursion. These measurements concern morphisms, not the unit or suspension comparison.
