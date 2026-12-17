<!-- BEGIN HEADER -->
# StableCategories&ensp;<sup><sup>[![View code][code-img]][code-url]</sup></sup>

### Stable categories of additive categories

| Documentation | Latest Release | Build Status of [HigherHomologicalAlgebra](/../../) | Code Coverage |
| ------------- | -------------- | ------------ | ------------- |
| [![HTML stable documentation][html-img]][html-url] [![PDF stable documentation][pdf-img]][pdf-url] | [![version][version-img]][version-url] [![date][date-img]][date-url] | [![Build Status][tests-img]][tests-url] | [![Code Coverage][codecov-img]][codecov-url] |

<!-- END HEADER -->

## Computing a stable category

Load `FunctorCategories` for the examples. The core package uses CAP,
QuotientCategories and TriangulatedCategories.

```gap
LoadPackage( "FunctorCategories" );
LoadPackage( "StableCategories" );
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
AddExactStructureFromAbelianCategory( C );
AddFrobeniusStructure( C,
    MonomorphismIntoInjectiveEnvelopeObject,
    EpimorphismFromProjectiveCoverObject );
Finalize( C );
S := StableCategoryOfFrobeniusCategory( C );;
V := 1 / Target( C );;
M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );;
List( [ 1 .. 4 ], n -> Length( BasisOfExternalHom( M / S, ShiftOfObjectByInteger( M / S, n ) ) ) );
# [ 1, 1, 1, 1 ]
```

The ring is self-injective. The last line computes the dimensions of
the positive self-extensions of its simple module in degrees 1 through 4.
Use `IsCongruentForMorphisms` for equality modulo projectives.

## Choosing the quotient

- `StableCategory( C, test )` takes a predicate for membership in an additive ideal.
- `StableCategoryByClassOfLiftingObjects( C, p )` takes right approximations.
- `StableCategoryByClassOfColiftingObjects( C, i )` takes left approximations.
- `StableCategoryOfFrobeniusCategory( C )` uses the exact operations on C.
  The caller certifies that the two approximations in `AddFrobeniusStructure`
  exhibit enough projectives and injectives and that those classes coincide.
  The three-argument constructor remains available for finalized categories
  whose ambient operations already compute the exact constructions.

The last three constructors also compute stable Hom objects when the
ambient Hom structure has a suitable abelian range with a projective
distinguished object. The Frobenius constructor provides shifts, unit and
counit comparisons, standard cones and maps between them. It also computes
witnesses in both directions for rotation, inverse rotation and the octahedral axiom.

See [TriangleWitnesses](tst/TriangleWitnesses.tst) for diagram checks
over the truncated polynomial ring. Given composable stable morphisms
`f` and `g`, the following calls store explicit comparisons with standard triangles.

```gap
t := StandardExactTriangle( f );;
Rotation( t : compute_witnesses := true );;
InverseRotation( t : compute_witnesses := true );;
ExactTriangleByOctahedralAxiom( f, g, PreCompose( f, g ) : compute_witnesses := true );;
```

## Migration and tests

Choose the exact structure before finalization. Use a fresh category for
each choice, since CAP constructors can return cached categories.
`AddSplitExactStructure( C )` supplies identity approximations and yields
a zero stable category. [ExactStructures](tst/ExactStructures.tst)
compares the usual and split structures on modules over the dual numbers.

Run `gap -A -q makedoc.g` to extract the examples as GAP tests.
Then run `gap -A -q tst/testall.g` from this directory with the suggested
packages installed. See [Arrows](examples/Arrows.g),
[DualNumbers](examples/DualNumbers.g) and
[PeriodicResolution](examples/PeriodicResolution.g).


<!-- BEGIN FOOTER -->
[html-img]: https://img.shields.io/badge/🔗%20HTML-stable-blue.svg
[html-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/doc/chap0_mj.html

[pdf-img]: https://img.shields.io/badge/🔗%20PDF-stable-blue.svg
[pdf-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/download_pdf.html

[version-img]: https://img.shields.io/endpoint?url=https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/badge_version.json&label=🔗%20version&color=yellow
[version-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/view_release.html

[date-img]: https://img.shields.io/endpoint?url=https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/badge_date.json&label=🔗%20released%20on&color=yellow
[date-url]: https://homalg-project.github.io/HigherHomologicalAlgebra/StableCategories/view_release.html

[tests-img]: https://github.com/homalg-project/HigherHomologicalAlgebra/actions/workflows/Tests.yml/badge.svg?branch=master
[tests-url]: https://github.com/homalg-project/HigherHomologicalAlgebra/actions/workflows/Tests.yml?query=branch%3Amaster

[codecov-img]: https://codecov.io/gh/homalg-project/HigherHomologicalAlgebra/branch/master/graph/badge.svg?flag=StableCategories
[codecov-url]: https://app.codecov.io/gh/homalg-project/HigherHomologicalAlgebra/tree/master/StableCategories

[code-img]: https://img.shields.io/badge/-View%20code-blue?logo=github
[code-url]: https://github.com/homalg-project/HigherHomologicalAlgebra/tree/master/StableCategories#top
<!-- END FOOTER -->
