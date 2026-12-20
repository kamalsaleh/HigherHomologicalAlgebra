# SPDX-License-Identifier: GPL-2.0-or-later
# Call BenchmarkTensorBar( true ) or BenchmarkTensorBar( false ) in
# separate fresh sessions so neither model reuses the other's caches.
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;

BenchmarkTensorBar := function( specialized )
    local k, run, B;
    k := HomalgFieldOfRationals( );
    run := function( label, Q )
        local A, start, raw, minimal, built, reduced, first, second, check, sizes;
        A := AlgebroidFromDataTables( Q );
        start := Runtime( );
        if specialized then
            raw := TensorBarResolutionOrFail( A );
        else
            raw := TENSOR_BAR_REALIZE( BarResolutionOrFail( A ) ).complex;
        fi;
        Assert( 0, IsWellDefined( raw ) );
        built := Runtime( ) - start;
        if specialized then
            minimal := MinimalComplex( raw );
        else
            minimal := TENSOR_BAR_REALIZE( MinimalBarResolutionOrFail( A ) ).complex;
        fi;
        Assert( 0, IsWellDefined( minimal ) );
        reduced := Runtime( ) - start;
        if specialized then
            first := AugmentedTensorBarComplexOrFail( A );
            second := AugmentedMinimalTensorBarComplexOrFail( A );
            check := IsWellDefined( first ) and IsExact( first ) and IsWellDefined( second ) and IsExact( second );
        else
            check := IsExactBarResolution( BarResolutionOrFail( A ) )
                and IsExactBarResolution( MinimalBarResolutionOrFail( A ) );
        fi;
        Assert( 0, check );
        sizes := C -> List( [ 0 .. -LowerBound( raw ) ], i -> Length( ObjectList( C[-i] ) ) );
        Print( label, " ms [raw, additional minimal, both augmentations] ",
            [ built, reduced - built, Runtime( ) - start - reduced ], " ", sizes( raw ), " -> ", sizes( minimal ), "\n" );
    end;
    B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];
    run( "A3", B );
    B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->z,c:u->w,d:w->z]" ) )];
    run( "Diamond", B / [ PreCompose( B.a, B.b ) - PreCompose( B.c, B.d ) ] );
    B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z]" ) )];
    run( "A4", B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );
end;;
