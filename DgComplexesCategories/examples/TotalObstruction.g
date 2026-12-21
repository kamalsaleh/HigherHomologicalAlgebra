# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A mixed cycle with exactly one obstruction
#! Include one copy of the ground field into two copies.
#! The differential itself is a boundary but the identity acts
#! nontrivially on the remaining cohomology.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
T := TotalDgCategory( dg );;
U := CategoryOfRowsObject( V, 1 );;
i := InjectionOfCofactorOfDirectSum( [ U, U ], 1 );;
c := DgCochainComplex( dg, [ i ], 0 );;
a := ObjectConstructor( T, c );;
e := IdentityMorphism( a );;
b := TotalDgMorphism( a, [ DgCochainComplexMorphism( c, c, 1, [ i ], 0 ) ], a );;
f := b + e;;
IsClosedDgMorphism( f ) and IsExactDgMorphism( b ) and not IsExactDgMorphism( f );
#! true
WitnessForExactnessOfDgMorphismOrFail( f ) = fail;
#! true
v := DgHomCohomologyClassAtOrFail( f, 0 );;
not IsZeroForMorphisms( v ) and IsZeroForMorphisms( DgHomCohomologyClassAtOrFail( f, 1 ) );
#! true
r := DgRepresentativeOfCohomologyClassOrFail( a, a, 0, v );;
IsClosedDgMorphism( r ) and DgHomCohomologyClassAtOrFail( r, 0 ) = v;
#! true
h := WitnessForExactnessOfDgMorphismOrFail( f - r );;
h <> fail and DifferentialOfMorphism( h ) = f - r;
#! true
DgHomCohomologyAt( a, a, 0 ) = CohomologyAt( AsCochainComplex( HomStructure( c, c ) ), 0 );
#! true
#! @EndExample
