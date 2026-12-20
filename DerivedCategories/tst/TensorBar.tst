# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "TensorBar" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> bar := TensorBarResolutionOrFail( A );;
gap> terms := C -> List( [ 0 .. -LowerBound( C ) ], i -> Length( ObjectList( C[-i] ) ) );;
gap> terms( bar ) = [ 3, 3, 1 ] and IsWellDefined( bar );
true
gap> terms( MinimalComplex( bar ) ) = [ 3, 2, 0 ];
true
gap> aug := AugmentedTensorBarComplexOrFail( A );;
gap> IsEqualForObjects( aug[1], AlgebroidAsObjectInPreSheavesCategory( A ) ) and IsExact( aug );
true
gap> checkBarPair := pair -> ForAll( pair, IsWellDefined ) and
>     IsOne( PreCompose( pair[1], pair[2] ) ) and IsOne( PreCompose( pair[2], pair[1] ) );;
gap> checkTensorBar := function( A )
>     local cmp, C, M;
>     cmp := TensorBarComparisonOrFail( A );
>     C := AugmentedTensorBarComplexOrFail( A );
>     M := AugmentedMinimalTensorBarComplexOrFail( A );
>     return checkBarPair( cmp.raw ) and checkBarPair( cmp.minimal )
>         and IsWellDefined( C ) and IsExact( C ) and IsWellDefined( M ) and IsExact( M );
> end;;
gap> checkTensorBar( A );
true
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->z,c:u->w,d:w->z]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) - PreCompose( B.c, B.d ) ] );;
gap> checkTensorBar( A ) and terms( MinimalComplex( TensorBarResolutionOrFail( A ) ) ) = [ 4, 4, 1 ];
true
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
gap> checkTensorBar( A ) and terms( MinimalComplex( TensorBarResolutionOrFail( A ) ) ) = [ 4, 3, 2, 1 ];
true
gap> STOP_TEST( "TensorBar", 1 );
