# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "PerfectAuslanderReiten" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> C := PreSheaves( AlgebroidFromDataTables( B / [ B.x^2 ] ) : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C : ARResolutionBound := 1 );;
gap> K := UnderlyingCategory( D );;
gap> S := StalkFunctor( D, 0 );;
gap> M := SimpleObjects( C )[1];;
gap> P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
gap> AuslanderReitenTriangleEndingInOrFail( S( M ) ) = fail;
true
gap> AuslanderReitenTriangleStartingInOrFail( S( M ) ) = fail;
true
gap> not ( HasIsCategoryWithRightSerreDuality( D ) and IsCategoryWithRightSerreDuality( D ) );
true
gap> a := BasisOfJacobsonRadicalOfEndomorphismAlgebra( P )[1];;
gap> y := ObjectConstructor( D, CreateComplex( K, [ a ], -1 ) );;
gap> ForAll( [ -1, 0 ], n -> not IsZero( CohomologyFunctor( D, n )( y ) ) );
true
gap> for x in [ S( P ), y ] do
>     r := AuslanderReitenTriangleEndingInOrFail( x );
>     l := AuslanderReitenTriangleStartingInOrFail( x );
>     Assert( 0, IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] ) );
>     Assert( 0, IsEqualForObjects( Range( l[1] ), x ) and not IsZero( l[1] ) );
>     Assert( 0, ForAll( [ r, l ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) ) );
> od;
gap> disk := CreateComplex( K, [ IdentityMorphism( M ) ], -1 );;
gap> x := ObjectConstructor( D, DirectSum( [ UnderlyingCell( S( P ) ), disk ] ) );;
gap> r := AuslanderReitenTriangleEndingInOrFail( x );;
gap> ForAll( r, IsWellDefined ) and IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] );
true
gap> B := k[PathCategory( FinQuiver( "q(u,v)[x:u->u,a:u->v]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2, PreCompose( B.x, B.a ) ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C );;
gap> M := SimpleObjects( C )[2];;
gap> IsInjective( M ) and not IsProjective( M );
true
gap> x := StalkFunctor( D, 0 )( M );;
gap> AuslanderReitenTriangleEndingInOrFail( x ) = fail;
true
gap> l := AuslanderReitenTriangleStartingInOrFail( x );;
gap> ForAll( l, IsWellDefined ) and CallFuncList( IsExactTriangle, l );
true
gap> STOP_TEST( "PerfectAuslanderReiten", 1 );
