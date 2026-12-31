<!-- BEGIN HEADER -->
# DerivedCategories&ensp;<sup><sup>[![View code][code-img]][code-url]</sup></sup>

### Derived categories of Abelian categories

| Documentation | Latest Release | Build Status of [HigherHomologicalAlgebra](/../../) | Code Coverage |
| ------------- | -------------- | ------------ | ------------- |
| [![HTML stable documentation][html-img]][html-url] [![PDF stable documentation][pdf-img]][pdf-url] | [![version][version-img]][version-url] [![date][date-img]][date-url] | [![Build Status][tests-img]][tests-url] | [![Code Coverage][codecov-img]][codecov-url] |

<!-- END HEADER -->

The package computes with cochain complexes in derived categories of abelian categories.

## A first computation

Over the integers, let `M` be the cyclic group of order 3 and `N` the cyclic group of order 2.
The first Tor group of `M` with itself is nonzero. With `N` it vanishes.

```gap
LoadPackage( "DerivedCategories", false );;

rows := CategoryOfRows( HomalgRingOfIntegers( ) );;

A := FreydCategory( rows );;

M := FreydCategoryObject( 3 * IdentityMorphism( 1 / rows ) );;

N := FreydCategoryObject( 2 * IdentityMorphism( 1 / rows ) );;

Tor1 := TorFunctor( A, 1 );;

IsZeroForObjects( ApplyFunctor( Tor1, M, M ) );
# false

IsZeroForObjects( ApplyFunctor( Tor1, M, N ) );
# true
```

## Working with complexes

Start with `D := DerivedCategoryByCochains( A )` and `S := StalkFunctor( D, 0 )`.
Then `S( M )` places `M` in degree zero. Use `CohomologyFunctor( D, i )` to take cohomology in degree `i`.

For a longer example, see [Happel’s theorem](examples/HappelTheorem.g). It also uses FunctorCategories.

<!-- BEGIN FOOTER -->
[html-img]: https://img.shields.io/badge/🔗%20HTML-stable-blue.svg
[html-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/doc/chap0_mj.html

[pdf-img]: https://img.shields.io/badge/🔗%20PDF-stable-blue.svg
[pdf-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/download_pdf.html

[version-img]: https://img.shields.io/endpoint?url=https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/badge_version.json&label=🔗%20version&color=yellow
[version-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/view_release.html

[date-img]: https://img.shields.io/endpoint?url=https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/badge_date.json&label=🔗%20released%20on&color=yellow
[date-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/DerivedCategories/view_release.html

[tests-img]: https://github.com/homalg-project/HigherHomologicalAlgebra/actions/workflows/Tests.yml/badge.svg?branch=master
[tests-url]: https://github.com/homalg-project/HigherHomologicalAlgebra/actions/workflows/Tests.yml?query=branch%3Amaster

[codecov-img]: https://codecov.io/gh/homalg-project/HigherHomologicalAlgebra/branch/master/graph/badge.svg?flag=DerivedCategories
[codecov-url]: https://app.codecov.io/gh/homalg-project/HigherHomologicalAlgebra/tree/master/DerivedCategories

[code-img]: https://img.shields.io/badge/-View%20code-blue?logo=github
[code-url]: https://github.com/homalg-project/HigherHomologicalAlgebra/tree/master/DerivedCategories#top
<!-- END FOOTER -->
