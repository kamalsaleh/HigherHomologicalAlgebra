# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, D, K, u, X, T, d, C, B, E, L, a, b, l, e, s
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "SplittingCapability.tst" );

# Over a finite field the total decomposition uses the ambient cache.
gap> k := HomalgRingOfIntegers( 5 );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> u := CreateComplex( K, AsAdditiveClosureObject( A.u ), 1 );;
gap> X := DirectSum( K, [ u, u ] );; T := UnderlyingCell( X );;
gap> CanCompute( CapCategory( T ), "IdempotentSplitting" );
true
gap> d := KrullSchmidtDecompositionOfObject( K, X );;
gap> [ HasKrullSchmidtDecompositionOfObject( UnderlyingCell( X ) ), Length( d[1] ) ];
[ true, 2 ]
gap> IsCongruentForMorphisms( K, Sum( ListN( d[2], d[1], { p, i } -> PreCompose( K, p, i ) ) ), IdentityMorphism( X ) );
true

# Over the rationals verify the partial operation on the same input.
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> u := CreateComplex( K, AsAdditiveClosureObject( A.u ), 1 );;
gap> X := DirectSum( K, [ u, u ] );; T := UnderlyingCell( X );;
gap> CanCompute( CapCategory( T ), "IdempotentSplitting" );
true
gap> d := KrullSchmidtDecompositionOfObjectOrFail( K, X );;
gap> d <> fail and Length( d[1] ) = 2;
true
gap> IsCongruentForMorphisms( K, Sum( ListN( d[2], d[1], { p, i } -> PreCompose( K, p, i ) ) ), IdentityMorphism( X ) );
true

# Try the actual projectors in a category without a uniform splitter.
gap> C := CategoryOfRows( k );;
gap> B := AlgebroidFromDataTables( DataTablesOfLinearCategory( C, [ 1 / C, 2 / C ] ) );;
gap> E := AdditiveClosure( B );;
gap> L := ComplexesCategoryByChains( E );;
gap> a := CreateComplex( L, AsAdditiveClosureObject( B.X1 ), -1 );;
gap> b := CreateComplex( L, AsAdditiveClosureObject( B.X2 ), 1 );;
gap> l := [ a, b ];;
gap> e := PreCompose( ProjectionInFactorOfDirectSum( L, l, 1 ), InjectionOfCofactorOfDirectSum( L, l, 1 ) );;
gap> s := IdempotentSplittingOrFail( e );;
gap> IsOne( PreCompose( s[1], s[2] ) ) and IsCongruentForMorphisms( PreCompose( s[2], s[1] ), e );
true
gap> STOP_TEST( "SplittingCapability.tst", 1 );
