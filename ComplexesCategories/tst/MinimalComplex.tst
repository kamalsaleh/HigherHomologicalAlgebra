# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "ComplexesCategories", false );;
gap> LoadPackage( "FpLinearCategories", false );;
gap> START_TEST( "MinimalComplex.tst" );
gap> k := HomalgFieldOfRationals();;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> a := AsAdditiveClosureMorphism( A.a );;
gap> u := Source( a );;
gap> e := IdentityMorphism( u );;
gap> d := [ UniversalMorphismIntoDirectSum( [ e, e ] ),
>     MorphismBetweenDirectSums( D, [ u, u ], [ [ e, e ], [ -e, -e ] ], [ u, u ] ),
>     UniversalMorphismFromDirectSum( [ e, -e ] ) ];;
gap> check := function( C, step )
>     local dec, i, p, h, M, N, n, r;
>     Assert( 0, IsWellDefined( C ) and not IsMinimalComplex( C ) );
>     dec := MinimalComplexDecompositionOrFail( C );
>     i := dec[1]; p := dec[2]; h := dec[3];
>     M := MinimalComplex( C ); N := ContractibleSummand( C );
>     Assert( 0, IsMinimalComplex( M ) and IsWellDefined( M ) and IsWellDefined( N ) );
>     Assert( 0, IsIdenticalObj( MinimalComplex( M ), M ) );
>     Assert( 0, ForAll( Concatenation( i, p ), IsWellDefined ) );
>     Assert( 0, IsOne( PreCompose( i[1], p[1] ) ) and IsOne( PreCompose( i[2], p[2] ) ) );
>     Assert( 0, IsZeroForMorphisms( PreCompose( i[1], p[2] ) ) and IsZeroForMorphisms( PreCompose( i[2], p[1] ) ) );
>     Assert( 0, IsOne( PreCompose( p[1], i[1] ) + PreCompose( p[2], i[2] ) ) );
>     r := n -> PreCompose( [ i[2][n], h[n], p[2][n-step] ] );
>     for n in [ LowerBound( C ) .. UpperBound( C ) ] do
>         Assert( 0, IsCongruentForMorphisms( PreCompose( C^n, h[n+step] ) +
>             PreCompose( h[n], C^(n-step) ), PreCompose( p[2][n], i[2][n] ) ) );
>         Assert( 0, IsOne( PreCompose( N^n, r( n+step ) ) + PreCompose( r( n ), N^(n-step) ) ) );
>     od;
> end;;
gap> for s in [ 1, -1 ] do
>     if s = 1 then
>         K := ComplexesCategoryByCochains( D );
>         C := CreateComplex( K, d, -2 );
>     else
>         K := ComplexesCategoryByChains( D );
>         C := CreateComplex( K, Reversed( d ), -1 );
>     fi;
>     check( C, s );
>     Assert( 0, IsZeroForObjects( MinimalComplex( C ) ) );
>     B := CreateComplex( K, [ a ], -1 );
>     Assert( 0, IsIdenticalObj( MinimalComplex( B ), B ) );
>     Assert( 0, IsZeroForObjects( ContractibleSummand( B ) ) );
>     F := DirectSum( K, [ C, B, C ] );
>     check( F, s );
>     Assert( 0, IsCongruentForMorphisms( MinimalComplex( F )^(-1), a ) );
>     Assert( 0, IsMinimalComplex( ZeroObject( K ) ) );
>     unbounded := CreateComplex( K, j -> u, j -> ZeroMorphism( D, u, u ), -infinity, infinity );
>     Assert( 0, MinimalComplexOrFail( unbounded ) = fail );
> od;
gap> STOP_TEST( "MinimalComplex.tst", 1 );
