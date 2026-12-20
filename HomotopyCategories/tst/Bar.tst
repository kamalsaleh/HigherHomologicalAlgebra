# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "Bar" );
gap> LoadPackage( "HomotopyCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> bar := BarResolutionOrFail( A );;
gap> m := MinimalBarResolutionOrFail( A );;
gap> List( bar.endpoints, Length ) = [ 3, 3, 1 ];
true
gap> List( m.endpoints, Length ) = [ 3, 2, 0 ];
true
gap> IsExactBarResolution( bar ) and IsExactBarResolution( m );
true
gap> v := SetOfObjects( A );;
gap> IsExact( AugmentedBarComplex( m, v[1], v[3] ) );
true
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
gap> m := MinimalBarResolutionOrFail( A );;
gap> List( m.endpoints, Length ) = [ 3, 2, 1 ] and BarBettiNumbers( m, 2 )[1][3] = 1;
true
gap> cmp := BarPresentationComparisonOrFail( A );;
gap> Length( cmp.relations ) = 1 and IsIsomorphism( cmp.arrowMap ) and IsIsomorphism( cmp.relationMap );
true
gap> IsExactBarResolution( m );
true
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->z,c:u->w,d:w->z]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) - PreCompose( B.c, B.d ) ] );;
gap> m := MinimalBarResolutionOrFail( A );;
gap> List( m.endpoints, Length ) = [ 4, 4, 1 ] and IsExactBarResolution( m );
true
gap> IsIsomorphism( BarPresentationComparisonOrFail( A ).relationMap );
true
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
gap> bar := BarResolutionOrFail( A );;
gap> m := MinimalBarResolutionOrFail( A );;
gap> List( m.endpoints, Length ) = [ 4, 3, 2, 1 ] and BarBettiNumbers( m, 3 )[1][4] = 1;
true
gap> IsExactBarResolution( m ) and IsIsomorphism( BarPresentationComparisonOrFail( A ).relationMap );
true
gap> v := SetOfObjects( A );;
gap> R := RangeCategoryOfHomomorphismStructure( A );;
gap> G := CapFunctor( "D Hom(-,u)", A, R );;
gap> AddObjectFunction( G, z -> DualOnObjects( HomomorphismStructureOnObjects( z, v[1] ) ) );;
gap> AddMorphismFunction( G, { s, f, t } -> DualOnMorphisms(
>     HomomorphismStructureOnMorphisms( f, IdentityMorphism( v[1] ) ) ) );;
gap> F := CapFunctor( "D Hom(z,-)", Opposite( A ), R );;
gap> AddObjectFunction( F, z -> DualOnObjects( HomomorphismStructureOnObjects( v[4], Opposite( z ) ) ) );;
gap> AddMorphismFunction( F, { s, f, t } -> DualOnMorphisms(
>     HomomorphismStructureOnMorphisms( IdentityMorphism( v[4] ), Opposite( f ) ) ) );;
gap> C := TwoSidedBarComplex( bar, F, G );;
gap> IsWellDefined( C ) and CohomologySupport( C ) = [ -3 ] and RankOfObject( CohomologyAt( C, -3 ) ) = 1;
true
gap> B := k[PathCategory( FinQuiver( "cyc(u,v)[a:u->v,b:v->u]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.a ) ] );;
gap> BarResolutionOrFail( A ) = fail;
true
gap> STOP_TEST( "Bar", 1 );
