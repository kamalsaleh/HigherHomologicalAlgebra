# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Nonzero classes between shifted stalks
#! The two stalks have a one-dimensional Hom cohomology in degree minus one.
#! Its generator has no primitive. Its inverse lives in degree one.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
T := TotalDgCategory( dg );;
U := CategoryOfRowsObject( V, 1 );;
u := IdentityMorphism( U );;
z := UniversalMorphismIntoZeroObject( U );;
a := DgCochainComplex( dg, [ z ], 0 );;
b := DgCochainComplex( dg, [ z ], -1 );;
s := ObjectConstructor( T, a );;
t := ObjectConstructor( T, b );;
p := DgCochainComplexMorphism( a, b, -1, [ u ], 0 );;
q := DgCochainComplexMorphism( b, a, 1, [ u ], -1 );;
f := TotalDgMorphism( s, [ p ], t );;
g := TotalDgMorphism( t, [ q ], s );;
DgHomCohomologyAt( s, t, -1 ) = U and DgHomCohomologyAt( t, s, 1 ) = U;
#! true
IsZeroForObjects( DgHomCohomologyAt( s, t, 0 ) );
#! true
IsClosedDgMorphism( f ) and not IsExactDgMorphism( f ) and WitnessForExactnessOfDgMorphismOrFail( f ) = fail;
#! true
v := DgHomCohomologyClassAtOrFail( f, -1 );;
w := DgHomCohomologyClassAtOrFail( g, 1 );;
v = DgHomCohomologyClass( p ) and w = DgHomCohomologyClass( q ) and not IsZeroForMorphisms( v );
#! true
r := DgRepresentativeOfCohomologyClassOrFail( s, t, -1, v );;
l := DgRepresentativeOfCohomologyClassOrFail( t, s, 1, w );;
IsClosedDgMorphism( r ) and DgHomCohomologyClassAtOrFail( r, -1 ) = v;
#! true
PreCompose( r, l ) = IdentityMorphism( s ) and PreCompose( l, r ) = IdentityMorphism( t );
#! true
zeroClass := DgHomCohomologyClassAtOrFail( f, 5 );;
IsZeroForMorphisms( zeroClass ) and DgRepresentativeOfCohomologyClassOrFail( s, t, 5, zeroClass ) = ZeroMorphism( s, t );
#! true
#! @EndExample
