# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section A window in the derived Auslander-Reiten quiver of A3
#! Starting at a simple stalk, follow irreducible maps in both directions.
#! The radius counts arrows. The third term of a mesh can lie outside
#! the window. We retain its maps to check the relation in the category.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
C := PreSheaves( A : check_admissibility := true );;
D := DerivedCategoryByCochains( C );;
x := StalkFunctor( D, 0 )( SimpleObjects( C )[2] );;
r := AuslanderReitenComponent( x, 1 );;
r.depths = [ 0, 1, 1 ] and IsEmpty( r.unresolved );
#! true
Length( r.arrows ) = 2 and ForAll( r.arrows, e -> e.valuation = [ 1, 1 ] );
#! true
ForAll( r.arrows, e -> ForAll( e.maps, f -> IsWellDefined( f ) and not IsZero( f ) ) );
#! true
Length( r.meshes ) = 2 and ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
#! true
StartsWith( DotOfAuslanderReitenComponent( r ), "digraph AR" );
#! true
#! @EndExample
#! For larger windows increase the radius and use
#! <C>PrintTo( "AR.dot", DotOfAuslanderReitenComponent( r ) )</C>.
#! Each solid edge is labelled by the dimensions of the irreducible
#! morphism space over the source and target residue division algebras.
#! The maps are a basis over the source for incoming edges and over the
#! target for outgoing edges, as indicated by <C>e.ending</C>.
