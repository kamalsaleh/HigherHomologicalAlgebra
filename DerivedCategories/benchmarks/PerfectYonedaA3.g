# SPDX-License-Identifier: GPL-2.0-or-later
# Run in a fresh GAP process. Runtime measures CPU milliseconds.
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;

BenchmarkPerfectYonedaA3 := function( )
    local k, B, A, C, F, G, K, x, y, fx, fy, t, measure, trial, left, right;
    k := HomalgFieldOfRationals( );
    B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];
    A := AlgebroidFromDataTables( B );
    C := PreSheaves( A : check_admissibility := true );
    F := PerfectYonedaEquivalence( C );
    G := InversePerfectYonedaEquivalence( C );
    K := SourceOfFunctor( F );
    x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], 0 );
    y := CreateComplex( K, [ AsAdditiveClosureMorphism( A.b ) ], 0 );
    measure := function( label, compute )
        local start, result;
        start := Runtime( );
        result := compute( );
        Print( label, " ", Runtime( ) - start, " ms\n" );
        return result;
    end;
    fx := ApplyFunctor( F, x );
    fy := ApplyFunctor( F, y );
    trial := function( m, n )
        local obj, dim, split, cone;
        obj := DirectSum( [ m, n, m ] );
        dim := measure( "End", { } -> DimensionOfExternalHom( obj, obj ) );
        split := measure( "KS", { } -> KrullSchmidtDecompositionOfObjectOrFail( obj ) );
        Assert( 0, split <> fail and Length( split[1] ) = 3 );
        cone := measure( "cone", { } -> IsZeroForObjects( StandardConeObject( IdentityMorphism( m ) ) ) );
        Assert( 0, cone );
        return [ dim, Length( split[1] ), cone ];
    end;
    Print( "Matrices\n" );
    left := trial( x, y );
    Print( "Roofs\n" );
    right := trial( fx, fy );
    Assert( 0, left = right );
    Print( "Same results ", left, "\n" );
    t := measure( "Inverse on identity", { } -> ApplyFunctor( G, IdentityMorphism( fx ) ) );
    Assert( 0, IsCongruentForMorphisms( t, IdentityMorphism( ApplyFunctor( G, fx ) ) ) );
end;;
BenchmarkPerfectYonedaA3( );
