# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, eq, check, kill, B, relations, A, V, C, a, b, c
#@local d, u, v, w, x, y, X, Y, f, native, witnesses, arrow
#@local pair

gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> LoadPackage( "StableCategories", false );;

gap> k := HomalgFieldOfRationals( );;
gap> eq := IsCongruentForMorphisms;;

# Compare independently constructed representatives. Only the quotient
# should kill the map, and only when its witness equation is imposed.
gap> check := function ( f, native, kill, model, equivalence )
>     local side, S, F, g, l, r, q, v;
>     Assert( 0, IsWellDefined( f ) and not IsZeroForMorphisms( f ) );
>     Assert( 0, IsWellDefined( native ) and IsZeroForMorphisms( native ) = kill );
>     for side in [ "colifting", "lifting" ] do
>         S := model( V, side );
>         F := equivalence( S );
>         g := f / S;
>         Assert( 0, IsWellDefined( g ) and IsZeroForMorphisms( g ) = kill );
>         # Test the quotient in the range of the Hom structure as well.
>         q := StableHomProjection( Source( g ), Target( g ) );
>         v := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( f );
>         Assert( 0, IsZeroForMorphisms( PreCompose( v, q ) ) = kill );
>         Assert( 0, not IsZeroForObjects( Source( g ) ) and not IsZeroForObjects( Target( g ) ) );
>         Assert( 0, eq( F( g ), native ) and eq( InverseForMorphisms( F )( native ), g ) );
>     od;
>     if kill then
>         l := WitnessForBeingLiftableAlongMorphismFromLiftingObject( f );
>         r := WitnessForBeingColiftableAlongMorphismToColiftingObject( f );
>         Assert( 0, eq( PreCompose( l, MorphismFromLiftingObject( Target( f ) ) ), f ) );
>         Assert( 0, eq( PreCompose( MorphismToColiftingObject( Source( f ) ), r ), f ) );
>     fi;
> end;;

# Freyd square. GAP writes paths in traversal order.
gap> B := k[PathCategory( FinQuiver( "fr(r,m,s,n)[a:r->m,b:s->n,u:r->s,v:m->n,w:m->s]" ) )];;
gap> for kill in [ true, false ] do
>     relations := [ B.a * B.v - B.u * B.b ];
>     if kill then
>         relations := Concatenation( relations, [ B.v - B.w * B.b ] );
>     fi;
>     A := AlgebroidFromDataTables( B / relations );
>     V := AdditiveClosure( A );
>     a := A.a / V; b := A.b / V;
>     u := A.u / V; v := A.v / V; w := A.w / V;
>     Assert( 0, not IsZeroForMorphisms( v ) and eq( v, PreCompose( w, b ) ) = kill );
>     Assert( 0, not eq( u, PreCompose( a, w ) ) );
>     C := FreydPresentationCategory( V );
>     arrow := a -> CreatePreSheafByValues( C, Pair( [ Source( a ), Target( a ) ], [ a ] ) );
>     X := arrow( a );
>     Y := arrow( b );
>     f := CreatePreSheafMorphismByValues( C, X, [ u, v ], Y );
>     native := FreydCategoryMorphism( FreydCategoryObject( a ), v, FreydCategoryObject( b ) );
>     check( f, native, kill, FreydCategoryAsStableCategory, StableFreydEquivalence );
>     if kill then
>         Assert( 0, eq( WitnessForBeingCongruentToZero( native ), w ) );
>     fi;
> od;

# Adelman ladder. Neither diagonal alone accounts for v.
gap> B := k[PathCategory( FinQuiver( Concatenation(
>     "ad(r,m,n,s,t,p)[a:r->m,b:m->n,c:s->t,d:t->p,",
>     "u:r->s,v:m->t,w:n->p,x:m->s,y:n->t]" ) ) )];;
gap> for kill in [ true, false ] do
>     relations := [ B.a * B.v - B.u * B.c, B.b * B.w - B.v * B.d ];
>     if kill then
>         relations := Concatenation( relations, [ B.v - B.x * B.c - B.b * B.y ] );
>     fi;
>     A := AlgebroidFromDataTables( B / relations );
>     V := AdditiveClosure( A );
>     a := A.a / V; b := A.b / V; c := A.c / V; d := A.d / V;
>     u := A.u / V; v := A.v / V; w := A.w / V;
>     x := A.x / V; y := A.y / V;
>     Assert( 0, not IsZeroForMorphisms( v ) and eq( v, PreCompose( x, c ) + PreCompose( b, y ) ) = kill );
>     Assert( 0, not IsLiftable( v, c ) and not IsColiftable( b, v ) );
>     Assert( 0, not IsZeroForMorphisms( PreCompose( a, b ) ) and
>         not IsZeroForMorphisms( PreCompose( c, d ) ) );
>     C := AdelmanPresentationCategory( V );
>     pair := { a, b } -> CreatePreSheafByValues( C,
>         Pair( [ Source( a ), Target( a ), Target( b ) ], [ a, b ] ) );
>     X := pair( a, b );
>     Y := pair( c, d );
>     f := CreatePreSheafMorphismByValues( C, X, [ u, v, w ], Y );
>     native := AdelmanCategoryMorphism( AdelmanCategoryObject( a, b ), v, AdelmanCategoryObject( c, d ) );
>     check( f, native, kill, AdelmanCategoryAsStableCategory, StableAdelmanEquivalence );
>     if kill then
>         witnesses := WitnessPairForBeingCongruentToZero( native );
>         Assert( 0, eq( witnesses[1], x ) and eq( witnesses[2], y ) );
>     fi;
> od;
