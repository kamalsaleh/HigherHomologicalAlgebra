# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, D, u, v, B, C, a, b, q, check
gap> LoadPackage( "ComplexesCategories", false );;
gap> LoadPackage( "FpLinearCategories", false );;
gap> START_TEST( "PartialComplexSplitting.tst" );
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> u := AsAdditiveClosureObject( A.u );; v := AsAdditiveClosureObject( A.v );;
gap> B := AlgebroidFromDataTables( DataTablesOfLinearCategory( D, [ u, DirectSum( D, [ v, v ] ) ] ) );;
gap> C := AdditiveClosure( B );;
gap> a := AsAdditiveClosureObject( B.X1 );; b := AsAdditiveClosureObject( B.X2 );;
gap> q := PrimitiveIdempotentsOfIdentity( b )[1];;
gap> check := function( L )
>     local disk, l, e, s, X, f, Y;
>     Assert( 0, not CanCompute( L, "IdempotentSplitting" ) );
>     disk := CreateComplex( L, [ IdentityMorphism( a ) ], -2 );
>     l := [ disk, CreateComplex( L, b, 2 ) ];
>     e := PreCompose( ProjectionInFactorOfDirectSum( L, l, 1 ),
>         InjectionOfCofactorOfDirectSum( L, l, 1 ) );
>     s := IdempotentSplittingOrFail( L, e );
>     Assert( 0, IsWellDefined( Source( s[1] ) ) and ForAll( s, IsWellDefined ) );
>     Assert( 0, IsOne( PreCompose( s[1], s[2] ) ) and IsCongruentForMorphisms( PreCompose( s[2], s[1] ), e ) );
>     X := CreateComplex( L, [ ZeroMorphism( C, b, b ) ], 0 );
>     f := CreateComplexMorphism( L, X, [ IdentityMorphism( b ), q ], LowerBound( X ), X );
>     Assert( 0, IsIdempotent( f ) and IdempotentSplittingOrFail( f ) = fail );
>     Y := CreateComplex( L, j -> b, j -> ZeroMorphism( C, b, b ), -infinity, infinity );
>     f := CreateComplexMorphism( L, Y, j -> q, Y );
>     SetIsIdempotent( f, IsIdempotent( q ) );
>     Assert( 0, IdempotentSplittingOrFail( L, f ) = fail );
> end;;
gap> check( ComplexesCategoryByCochains( C ) );
gap> check( ComplexesCategoryByChains( C ) );
gap> STOP_TEST( "PartialComplexSplitting.tst", 1 );
