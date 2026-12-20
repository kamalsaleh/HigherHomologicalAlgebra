# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The normalized two-sided bar construction
#! For a finite split directed linear category, the off-diagonal Hom
#! spaces form its radical. Each basis string from i to j contributes
#! the bimodule with values Hom(X,i) tensor Hom(j,Y). The complex is
#! stored by its strings and signed faces, independently of coefficients.
#! In degree n the endpoint list is stored at position n+1.
#! @Example
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
bar := BarResolutionOrFail( A );;
m := MinimalBarResolutionOrFail( A );;
List( bar.endpoints, Length ) = [ 3, 3, 1 ];
#! true
List( m.endpoints, Length ) = [ 3, 2, 0 ];
#! true
IsExactBarResolution( bar ) and IsExactBarResolution( m );
#! true
v := SetOfObjects( A );;
IsExact( AugmentedBarComplex( m, v[1], v[3] ) );
#! true
#! @EndExample
#! The internal face cancels the string (a,b) against the composite ab.
#! Killing ab removes this pivot. The degree-two class now represents
#! the unique minimal relation.
#! @Example
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
m := MinimalBarResolutionOrFail( A );;
List( m.endpoints, Length ) = [ 3, 2, 1 ] and BarBettiNumbers( m, 2 )[1][3] = 1;
#! true
cmp := BarPresentationComparisonOrFail( A );;
Length( cmp.relations ) = 1 and IsIsomorphism( cmp.arrowMap ) and IsIsomorphism( cmp.relationMap );
#! true
IsExactBarResolution( m );
#! true
#! @EndExample
#! In the commutative diamond two length-two paths represent the same
#! composite. Only one degree-two generator survives cancellation.
#! @Example
B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->z,c:u->w,d:w->z]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) - PreCompose( B.c, B.d ) ] );;
m := MinimalBarResolutionOrFail( A );;
List( m.endpoints, Length ) = [ 4, 4, 1 ] and IsExactBarResolution( m );
#! true
IsIsomorphism( BarPresentationComparisonOrFail( A ).relationMap );
#! true
#! @EndExample
#! Two overlapping monomial relations produce a third syzygy term.
#! Test the prediction independently by taking the endpoint simples as
#! coefficients. The duals below are supported only at the two ends.
#! @Example
B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
bar := BarResolutionOrFail( A );;
m := MinimalBarResolutionOrFail( A );;
List( m.endpoints, Length ) = [ 4, 3, 2, 1 ] and BarBettiNumbers( m, 3 )[1][4] = 1;
#! true
IsExactBarResolution( m ) and IsIsomorphism( BarPresentationComparisonOrFail( A ).relationMap );
#! true
v := SetOfObjects( A );;
R := RangeCategoryOfHomomorphismStructure( A );;
G := CapFunctor( "D Hom(-,u)", A, R );;
AddObjectFunction( G, z -> DualOnObjects( HomomorphismStructureOnObjects( z, v[1] ) ) );;
AddMorphismFunction( G, { s, f, t } -> DualOnMorphisms(
    HomomorphismStructureOnMorphisms( f, IdentityMorphism( v[1] ) ) ) );;
F := CapFunctor( "D Hom(z,-)", Opposite( A ), R );;
AddObjectFunction( F, z -> DualOnObjects( HomomorphismStructureOnObjects( v[4], Opposite( z ) ) ) );;
AddMorphismFunction( F, { s, f, t } -> DualOnMorphisms(
    HomomorphismStructureOnMorphisms( IdentityMorphism( v[4] ), Opposite( f ) ) ) );;
C := TwoSidedBarComplex( bar, F, G );;
IsWellDefined( C ) and CohomologySupport( C ) = [ -3 ] and RankOfObject( CohomologyAt( C, -3 ) ) = 1;
#! true
#! @EndExample
#! A cycle of radical arrows can yield arbitrarily long strings even
#! when all products of two arrows vanish.
#! @Example
B := k[PathCategory( FinQuiver( "cyc(u,v)[a:u->v,b:v->u]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.a ) ] );;
BarResolutionOrFail( A ) = fail;
#! true
#! @EndExample
