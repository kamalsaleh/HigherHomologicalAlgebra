# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The bar resolution over the enveloping algebroid
#! A string from i to j gives the representable at the pair (j,i)
#! in the opposite times the original algebroid. The specialized
#! construction prepends basis maps, so its order of summands can
#! differ from that of the generic bar resolution.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
bar := TensorBarResolutionOrFail( A );;
terms := C -> List( [ 0 .. -LowerBound( C ) ], i -> Length( ObjectList( C[-i] ) ) );;
terms( bar ) = [ 3, 3, 1 ] and IsWellDefined( bar );
#! true
terms( MinimalComplex( bar ) ) = [ 3, 2, 0 ];
#! true
aug := AugmentedTensorBarComplexOrFail( A );;
IsEqualForObjects( aug[1], AlgebroidAsObjectInPreSheavesCategory( A ) ) and IsExact( aug );
#! true
#! @EndExample
#! The first map in each pair goes from the generic realization to
#! the specialized one. Check the differentials, both inverse equations
#! and exactness of both augmentations, including after cancellation.
#! @Example
checkBarPair := pair -> ForAll( pair, IsWellDefined ) and
    IsOne( PreCompose( pair[1], pair[2] ) ) and IsOne( PreCompose( pair[2], pair[1] ) );;
checkTensorBar := function( A )
    local cmp, C, M;
    cmp := TensorBarComparisonOrFail( A );
    C := AugmentedTensorBarComplexOrFail( A );
    M := AugmentedMinimalTensorBarComplexOrFail( A );
    return checkBarPair( cmp.raw ) and checkBarPair( cmp.minimal )
        and IsWellDefined( C ) and IsExact( C ) and IsWellDefined( M ) and IsExact( M );
end;;
checkTensorBar( A );
#! true
B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->z,c:u->w,d:w->z]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) - PreCompose( B.c, B.d ) ] );;
checkTensorBar( A ) and terms( MinimalComplex( TensorBarResolutionOrFail( A ) ) ) = [ 4, 4, 1 ];
#! true
B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
checkTensorBar( A ) and terms( MinimalComplex( TensorBarResolutionOrFail( A ) ) ) = [ 4, 3, 2, 1 ];
#! true
#! @EndExample
