# SPDX-License-Identifier: GPL-2.0-or-later
#@local V, S, T, C, U, id, z, d, i, p, a, b
#@local X, Y, f, g, h, m, l, r, F, G, H, eq
#@local w, v, t, native, diagram, Z, outer, k, B, A, P, M
#@local x, pair

gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> LoadPackage( "StableCategories", false );;

gap> V := MatrixCategory( HomalgFieldOfRationals( ) );;
gap> S := AdelmanCategoryAsStableCategory( V, "lifting" );;
gap> T := AdelmanCategoryAsStableCategory( V );;
gap> C := AmbientCategory( S );;
gap> IsIdenticalObj( C, AmbientCategory( T ) );
true
gap> eq := IsCongruentForMorphisms;;
gap> U := 1 / V;;
gap> id := IdentityMorphism( U );;
gap> z := ZeroMorphism( U, U );;
gap> d := [ U, U, U ];;
gap> i := n -> InjectionOfCofactorOfDirectSum( d, n );;
gap> p := n -> ProjectionInFactorOfDirectSum( d, n );;
gap> diagram := { a, b } -> CreatePreSheafByValues( C,
>     Pair( [ Source( a ), Target( a ), Target( b ) ], [ a, b ] ) );;

# X is a complex. Y has nonzero composite, as allowed by Adelman.
gap> a := i( 1 );;
gap> b := p( 2 );;
gap> X := diagram( a, b );;
gap> Y := diagram( a, p( 1 ) );;
gap> IsWellDefined( X ) and IsWellDefined( Y ) and eq( PreCompose( a, p( 1 ) ), id );
true

# This middle map needs both summands of the Adelman ideal.
gap> m := PreCompose( p( 1 ), a ) + PreCompose( b, i( 2 ) );;
gap> not IsLiftable( m, a ) and not IsColiftable( b, m );
true
gap> f := CreatePreSheafMorphismByValues( C, X, [ id, m, id ], X );;
gap> g := IdentityMorphism( X );;
gap> h := CreatePreSheafMorphismByValues( C, X, [ z, PreCompose( p( 3 ), i( 3 ) ), z ], Y );;
gap> IsWellDefined( f ) and IsWellDefined( h ) and not IsZeroForMorphisms( f );
true
gap> l := MorphismToColiftingObject( X );;
gap> r := MorphismFromLiftingObject( X );;
gap> IsWellDefined( l ) and IsWellDefined( r );
true
gap> eq( PreCompose( l, WitnessForBeingColiftableAlongMorphismToColiftingObject( f ) ), f );
true
gap> eq( PreCompose( WitnessForBeingLiftableAlongMorphismFromLiftingObject( f ), r ), f );
true

# A zero middle map does not force the outer components to vanish.
gap> Z := diagram( z, z );;
gap> outer := CreatePreSheafMorphismByValues( C, Z, [ id, z, id ], Z );;
gap> IsWellDefined( outer ) and not IsZeroForMorphisms( outer );
true
gap> Assert( 0, eq( PreCompose( MorphismToColiftingObject( Z ),
>     WitnessForBeingColiftableAlongMorphismToColiftingObject( outer ) ), outer ) );;
gap> Assert( 0, eq( PreCompose( WitnessForBeingLiftableAlongMorphismFromLiftingObject( outer ),
>     MorphismFromLiftingObject( Z ) ), outer ) );;

gap> for H in [ S, T ] do
>     F := StableAdelmanEquivalence( H );
>     G := InverseForMorphisms( F );
>     Assert( 0, IsIdenticalObj( InverseForMorphisms( G ), F ) );
>     Assert( 0, IsZeroForMorphisms( outer / H ) and not IsZeroForObjects( Z / H ) );
>     Assert( 0, IsZeroForMorphisms( f / H ) and not IsZeroForMorphisms( g / H ) );
>     Assert( 0, not IsZeroForMorphisms( h / H ) and eq( (g + f) / H, g / H ) );
>     Assert( 0, IsZeroForObjects( Target( l ) / H ) and IsZeroForObjects( Source( r ) / H ) );
>     Assert( 0, Length( BasisOfExternalHom( X / H, X / H ) ) = 1 );
>     Assert( 0, eq( F( PreCompose( (g + f) / H, h / H ) ), PreCompose( F( (g + f) / H ), F( h / H ) ) ) );
>     for w in [ f, g, g + f, h, outer, IdentityMorphism( Y ) ] do
>         v := F( w / H );
>         Assert( 0, IsWellDefined( v ) and IsZeroForMorphisms( v ) = IsZeroForMorphisms( w / H ) );
>         Assert( 0, eq( G( v ), w / H ) and eq( F( G( v ) ), v ) );
>     od;
>     Assert( 0, IsEqualForObjects( G( F( Y / H ) ), Y / H ) );
>     Assert( 0, eq( F( g / H ), IdentityMorphism( F( X / H ) ) ) );
>     native := AdelmanCategoryObject( a, b );
>     t := AdelmanCategoryMorphism( native, m, native );
>     Assert( 0, IsZeroForMorphisms( t ) and IsZeroForMorphisms( G( t ) ) );
>     Assert( 0, eq( F( G( t ) ), t ) );
> od;

# A nonsplit map distinguishes arbitrary pairs from complexes even
# when the middle identity factors through just one adjacent arrow.
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "adreg(v)[x:v->v]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> V := PreSheaves( A : check_admissibility := true );;
gap> P := IndecomposableProjectiveObjects( V )[1];;
gap> U := 1 / Target( V );;
gap> M := CreatePreSheafByValues( V, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> x := PreCompose( BasisOfExternalHom( P, M )[1], BasisOfExternalHom( M, P )[1] );;
gap> id := IdentityMorphism( P );;
gap> not IsZeroForMorphisms( x ) and IsZeroForMorphisms( PreCompose( x, x ) );
true
gap> S := AdelmanCategoryAsStableCategory( V, "lifting" );;
gap> T := AdelmanCategoryAsStableCategory( V );;
gap> C := AmbientCategory( S );;
gap> pair := { a, b } -> CreatePreSheafByValues( C, Pair( [ P, P, P ], [ a, b ] ) );;
gap> X := pair( id, x );;
gap> Y := pair( x, id );;
gap> IsZeroForObjects( X / T ) and IsZeroForObjects( Y / S );
true
gap> IsZeroForObjects( X / S ) and IsZeroForObjects( Y / T );
true
