# SPDX-License-Identifier: GPL-2.0-or-later
# Read in a fresh GAP process. Preload FunctorCategories and
# DerivedCategories to time the presheaf implementation instead.
LoadPackage( "HomotopyCategories", false );;

BenchmarkIntrinsicNakayamaA3 := function( )
    local k, B, A, K, x, model, t, r, traversal, checks, total;
    k := HomalgFieldOfRationals( );
    B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];
    A := AlgebroidFromDataTables( B );
    K := HomotopyCategoryByCochains( AdditiveClosure( A ) );
    x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], -1 );
    model := A;
    if IsPackageMarkedForLoading( "FunctorCategories", "0" ) then
        Assert( 0, IsPackageMarkedForLoading( "DerivedCategories", "0" ) );
        model := ValueGlobal( "PreSheaves" )( A : check_admissibility := true );
    fi;
    t := Runtime( );
    r := PerfectYonedaAuslanderReitenComponent( model, x, 2 );
    traversal := Runtime( ) - t;
    checks := List( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
    total := Runtime( ) - t;
    Assert( 0, IsEmpty( r.unresolved ) and Length( r.arrows ) = 8 );
    Assert( 0, r.depths = [ 0, 1, 1, 2, 2, 2, 2, 2 ] );
    Assert( 0, Length( checks ) = 6 and ForAll( checks, b -> b ) );
    Print( "Presheaves ", IsPackageMarkedForLoading( "FunctorCategories", "0" ),
        ", traversal ", traversal, " ms, including checks ", total, " ms\n" );
    Print( Set( List( r.arrows, e -> [ e.source, e.target, e.valuation ] ) ),
        "\n", r.translation, "\n", r.suspension, "\n" );
    return r;
end;;
