# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, D, check, C, a, b, q, X, e, s
gap> LoadPackage( "ComplexesCategories", false );;
gap> START_TEST( "IdempotentSplitting.tst" );
gap> LoadPackage( "FpLinearCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> check := function( C )
>     local a, b, l, T, e, s;
>     a := AsAdditiveClosureObject( A.u );
>     b := AsAdditiveClosureObject( A.v );
>     l := [ CreateComplex( C, [ AsAdditiveClosureMorphism( A.a ) ], -2 ),
>            CreateComplex( C, b, 1 ) ];
>     T := DirectSum( C, l );
>     e := PreCompose( ProjectionInFactorOfDirectSum( C, l, 1 ),
>         InjectionOfCofactorOfDirectSum( C, l, 1 ) );
>     Assert( 0, CanCompute( C, "IdempotentSplitting" ) );
>     s := IdempotentSplitting( C, e );
>     Assert( 0, IsWellDefined( Source( s[1] ) ) and IsWellDefined( s[1] )
>         and IsWellDefined( s[2] ) );
>     Assert( 0, IsOne( PreCompose( s[1], s[2] ) ) );
>     Assert( 0, IsCongruentForMorphisms( C, PreCompose( s[2], s[1] ), e ) );
> end;;
gap> check( ComplexesCategoryByCochains( D ) );
gap> check( ComplexesCategoryByChains( D ) );

gap> STOP_TEST( "IdempotentSplitting.tst", 1 );
