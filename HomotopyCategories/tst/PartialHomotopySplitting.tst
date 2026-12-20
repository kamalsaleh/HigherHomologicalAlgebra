# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, D, u, v, B, C, a, b, check
gap> LoadPackage( "HomotopyCategories", false );;
gap> LoadPackage( "FpLinearCategories", false );;
gap> START_TEST( "PartialHomotopySplitting.tst" );
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> u := AsAdditiveClosureObject( A.u );; v := AsAdditiveClosureObject( A.v );;
gap> B := AlgebroidFromDataTables( DataTablesOfLinearCategory( D, [ u, DirectSum( D, [ v, v ] ) ] ) );;
gap> C := AdditiveClosure( B );;
gap> a := AsAdditiveClosureObject( B.X1 );; b := AsAdditiveClosureObject( B.X2 );;
gap> check := function( K )
>     local u, l, block, w, defect, s, d, incomplete;
>     u := a;
>     l := [ CreateComplex( K, u, -1 ), CreateComplex( K, [ IdentityMorphism( b ) ], 0 ),
>            CreateComplex( K, u, 2 ) ];
>     Assert( 0, IsZeroForObjects( MinimalComplex( l[2] ) ) );
>     incomplete := CreateComplex( K, [ UniversalMorphismIntoDirectSum(
>         [ IdentityMorphism( b ), IdentityMorphism( b ) ] ) ], -2 );
>     Assert( 0, MinimalComplexOrFail( incomplete ) = fail );
>     Assert( 0, IsEqualForObjects( SimplifyObject( incomplete, infinity ), incomplete ) );
>     Assert( 0, IsOne( SimplifyObject_IsoToInputObject( incomplete, infinity ) ) );
>     block := j -> PreCompose( ProjectionInFactorOfDirectSum( K, l, j ),
>         InjectionOfCofactorOfDirectSum( K, l, j ) );
>     w := block( 1 ) + 2 * block( 2 );
>     defect := PreCompose( w, w ) - w;
>     Assert( 0, not IsZeroForMorphisms( UnderlyingCell( defect ) ) );
>     Assert( 0, IsZeroForMorphisms( K, defect ) );
>     Assert( 0, not IsOne( w ) and not IsZeroForMorphisms( K, w ) );
>     s := IdempotentSplittingOrFail( w );
>     Assert( 0, IsWellDefined( s[1] ) and IsWellDefined( s[2] ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s[1], s[2] ),
>         IdentityMorphism( Source( s[1] ) ) ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s[2], s[1] ), w ) );
>     d := KrullSchmidtDecompositionOfObjectOrFail( Source( w ) );
>     Assert( 0, Length( d[1] ) = 2 and IsOne( Sum( ListN( d[2], d[1], { p, i } -> PreCompose( K, p, i ) ) ) ) );
>     Assert( 0, KrullSchmidtDecompositionOfObjectOrFail( CreateComplex( K, b, 2 ) ) = fail );
> end;;
gap> check( HomotopyCategoryByCochains( C ) );
gap> check( HomotopyCategoryByChains( C ) );
gap> STOP_TEST( "PartialHomotopySplitting.tst", 1 );
