# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedAuslanderReiten" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgRingOfIntegers( 5 );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C : GlobalDimensionBound := 2 );;
gap> S := StalkFunctor( D, 0 );;
gap> x := S( SimpleObjects( C )[1] );;
gap> r := AuslanderReitenTriangleEndingInOrFail( x );;
gap> l := AuslanderReitenTriangleStartingInOrFail( x );;
gap> ForAll( [ r, l ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) );
true
gap> IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] );
true
gap> IsEqualForObjects( Range( l[1] ), x ) and not IsZero( l[1] );
true
gap> IsEqualForObjects( Source( r[1] ), AuslanderReitenTranslateOrFail( x ) );
true
gap> IsEqualForObjects( Range( l[3] ), InverseAuslanderReitenTranslateOrFail( x ) );
true
gap> IsCongruentForMorphisms( r[2], MinimalRightAlmostSplitMorphism( x ) );
true
gap> IsCongruentForMorphisms( l[2], MinimalLeftAlmostSplitMorphism( x ) );
true
gap> AuslanderReitenTriangleEndingInOrFail( DirectSum( [ x, x ] ) ) = fail;
true
gap> AuslanderReitenTriangleStartingInOrFail( ZeroObject( D ) ) = fail;
true
gap> P := List( SimpleObjects( C ), a -> Source( EpimorphismFromProjectiveCoverObject( a ) ) );;
gap> d := BasisOfExternalHom( P[2], P[3] )[1];;
gap> K := UnderlyingCategory( D );;
gap> y := ObjectConstructor( D, CreateComplex( K, [ d ], -1 ) );;
gap> ForAll( [ -1, 0 ], n -> not IsZero( CohomologyFunctor( D, n )( y ) ) );
true
gap> t := AuslanderReitenTriangleEndingInOrFail( y );;
gap> ForAll( t, IsWellDefined ) and not IsZero( t[3] ) and CallFuncList( IsExactTriangle, t );
true
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C );;
gap> u := 1 / Target( C );;
gap> v := DirectSum( [ u, u ] );;
gap> n := PreCompose( ProjectionInFactorOfDirectSum( [ u, u ], 1 ), InjectionOfCofactorOfDirectSum( [ u, u ], 2 ) );;
gap> m := CreatePreSheafByValues( C, Pair( [ v, v ], [ IdentityMorphism( v ), n ] ) );;
gap> x := StalkFunctor( D, 0 )( m );;
gap> rad := BasisOfJacobsonRadicalOfEndomorphismAlgebra( x );;
gap> Length( rad ) = 1;
true
gap> r := AuslanderReitenTriangleEndingInOrFail( x );;
gap> l := AuslanderReitenTriangleStartingInOrFail( x );;
gap> not IsZero( r[3] ) and IsZero( PreCompose( rad[1], r[3] ) );
true
gap> not IsZero( l[1] ) and IsZero( PreCompose( l[1], rad[1] ) );
true
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> C := PreSheaves( AlgebroidFromDataTables( B / [ B.x^2 ] ) : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C );;
gap> not CanCompute( D, "AuslanderReitenTriangleEndingInOrFail" ) and not CanCompute( D, "AuslanderReitenTriangleStartingInOrFail" );
true
gap> STOP_TEST( "DerivedAuslanderReiten", 1 );
