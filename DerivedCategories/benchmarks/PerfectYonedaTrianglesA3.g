# SPDX-License-Identifier: GPL-2.0-or-later
# Read this file, then call BenchmarkPerfectYonedaTrianglesA3( true )
# for matrices or BenchmarkPerfectYonedaTrianglesA3( false ) for roofs.
# Use a fresh GAP process for each call to avoid sharing caches.
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;

BenchmarkPerfectYonedaTrianglesA3 := function( matrices )
    local k, B, A, C, D, x, r, start, traversal, checks, elapsed;
    k := HomalgFieldOfRationals( );
    B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];
    A := AlgebroidFromDataTables( B );
    C := PreSheaves( A : check_admissibility := true );
    D := DerivedCategoryByCochains( C );
    x := StalkFunctor( D, 0 )( SimpleObjects( C )[2] );
    if matrices then
        x := InversePerfectYonedaEquivalence( C )( PerfectObjectOrFail( x, 1 ) );
    fi;
    start := Runtime( );
    if matrices then
        r := PerfectYonedaAuslanderReitenComponent( C, x, 2 );
    else
        r := AuslanderReitenComponent( x, 2 );
    fi;
    traversal := Runtime( ) - start;
    checks := List( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
    elapsed := Runtime( ) - start;
    Assert( 0, IsEmpty( r.unresolved ) and Length( r.arrows ) = 8 );
    Assert( 0, r.depths = [ 0, 1, 1, 2, 2, 2, 2, 2 ] );
    Assert( 0, ForAll( r.arrows, e -> e.valuation = [ 1, 1 ] ) );
    Assert( 0, Length( checks ) = 6 and ForAll( checks, b -> b ) );
    Print( "Traversal ", traversal, " ms, including mesh checks ", elapsed, " ms\n" );
    Print( "Translation ", r.translation, "\nSuspension ", r.suspension, "\n" );
    return r;
end;;
