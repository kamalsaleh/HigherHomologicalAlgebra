# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "AuslanderReitenComponent" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> D := DerivedCategoryByCochains( C );;
gap> x := StalkFunctor( D, 0 )( SimpleObjects( C )[2] );;
gap> r := AuslanderReitenComponent( x, 1 );;
gap> r.depths = [ 0, 1, 1 ] and IsEmpty( r.unresolved );
true
gap> Length( r.arrows ) = 2 and ForAll( r.arrows, e -> e.valuation = [ 1, 1 ] );
true
gap> ForAll( r.arrows, e -> ForAll( e.maps, f -> IsWellDefined( f ) and not IsZero( f ) ) );
true
gap> Length( r.meshes ) = 2 and ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
true
gap> StartsWith( DotOfAuslanderReitenComponent( r ), "digraph AR" );
true
gap> STOP_TEST( "AuslanderReitenComponent", 1 );
