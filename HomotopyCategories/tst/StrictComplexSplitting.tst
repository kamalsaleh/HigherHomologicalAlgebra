# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "StrictComplexSplitting.tst" );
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
>     s := SplittingOfIdempotent( e );
>     Assert( 0, IsWellDefined( s.summand ) and IsWellDefined( s.inclusion )
>         and IsWellDefined( s.projection ) );
>     Assert( 0, IsOne( PreCompose( s.inclusion, s.projection ) ) );
>     Assert( 0, IsCongruentForMorphisms( C, PreCompose( s.projection, s.inclusion ), e ) );
> end;;
gap> check( ComplexesCategoryByCochains( D ) );
gap> check( ComplexesCategoryByChains( D ) );
gap> STOP_TEST( "StrictComplexSplitting.tst", 1 );
