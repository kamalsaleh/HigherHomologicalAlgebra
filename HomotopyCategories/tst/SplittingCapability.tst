# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, D, K, u, X, T, d, C, B, E, L, a, b
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "SplittingCapability.tst" );
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> u := CreateComplex( K, AsAdditiveClosureObject( A.u ), 1 );;
gap> X := DirectSum( K, [ u, u ] );; T := UnderlyingCell( X );;
gap> CanCompute( CapCategory( T ), "IdempotentSplitting" );
true
gap> d := KrullSchmidtDecompositionOfObject( K, X );;
gap> [ HasKrullSchmidtDecompositionFromAmbientCategory( X ), Length( d[1] ) ];
[ true, 2 ]
gap> IsCongruentForMorphisms( K, Sum( ListN( d[2], d[1], { p, i } -> PreCompose( K, p, i ) ) ), IdentityMorphism( X ) );
true

# A single uncertified term rules out the degreewise certificate.
gap> C := CategoryOfRows( k );;
gap> B := AlgebroidFromDataTables( DataTablesOfLinearCategory( C, [ 1 / C, 2 / C ] ) );;
gap> E := AdditiveClosure( B );;
gap> L := ComplexesCategoryByChains( E );;
gap> a := CreateComplex( L, AsAdditiveClosureObject( B.X1 ), -1 );;
gap> b := CreateComplex( L, AsAdditiveClosureObject( B.X2 ), 1 );;
gap> [ CanSplitIdempotents( L, a ), CanSplitIdempotents( L, DirectSum( L, [ a, b ] ) ) ];
[ true, false ]
gap> STOP_TEST( "SplittingCapability.tst", 1 );
