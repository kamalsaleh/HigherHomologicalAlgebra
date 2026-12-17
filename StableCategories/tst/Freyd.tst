# SPDX-License-Identifier: GPL-2.0-or-later
#@local C, V, arrow, square, S, T, F, G, U, id, z, a
#@local X, f, g, p, q, eq, w, H, Y, b, h

gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> LoadPackage( "StableCategories", false );;

gap> V := MatrixCategory( HomalgFieldOfRationals( ) );;
gap> S := FreydCategoryAsStableCategory( V, "lifting" );;
gap> T := FreydCategoryAsStableCategory( V );;
gap> C := AmbientCategory( S );;
gap> IsIdenticalObj( C, AmbientCategory( T ) );
true
gap> arrow := a -> CreatePreSheafByValues( C, Pair( [ Source( a ), Target( a ) ], [ a ] ) );;
gap> square := { X, u, v, Y } -> CreatePreSheafMorphismByValues( C, X, [ u, v ], Y );;
gap> eq := IsCongruentForMorphisms;;

# The rank-one endomorphism of k^2 presents a one-dimensional cokernel.
gap> U := 1 / V;;
gap> id := IdentityMorphism( U );;
gap> z := ZeroMorphism( U, U );;
gap> a := MorphismBetweenDirectSums( [ [ id, z ], [ z, z ] ] );;
gap> X := arrow( a );;
gap> f := square( X, IdentityMorphism( Source( a ) ), a, X );;
gap> g := IdentityMorphism( X );;
gap> IsWellDefined( X ) and IsWellDefined( f ) and not IsZeroForMorphisms( f );
true
gap> p := MorphismFromLiftingObject( X );;
gap> q := MorphismToColiftingObject( X );;
gap> IsWellDefined( p ) and IsWellDefined( q );
true
gap> IsLiftingObject( Source( p ) ) and IsColiftingObject( Target( q ) );
true
gap> not IsLiftingObject( X ) and not IsColiftingObject( X );
true
gap> eq( PreCompose( WitnessForBeingLiftableAlongMorphismFromLiftingObject( f ), p ), f );
true
gap> eq( PreCompose( q, WitnessForBeingColiftableAlongMorphismToColiftingObject( f ) ), f );
true
gap> eq( PreCompose( LiftingMorphism( f ), p ), PreCompose( p, f ) );
true
gap> eq( PreCompose( q, ColiftingMorphism( f ) ), PreCompose( f, q ) );
true
gap> Y := arrow( ZeroMorphism( U, U ) );;
gap> b := square( X, ZeroMorphism( Source( a ), U ), ProjectionInFactorOfDirectSum( [ U, U ], 2 ), Y );;
gap> IsWellDefined( b ) and not IsZeroForMorphisms( b / S );
true
gap> Assert( 0, eq( PreCompose( LiftingMorphismWithGivenLiftingObjects( LiftingObject( X ), b, LiftingObject( Y ) ),
>     MorphismFromLiftingObject( Y ) ), PreCompose( p, b ) ) );;
gap> Assert( 0, eq( PreCompose( q, ColiftingMorphismWithGivenColiftingObjects( ColiftingObject( X ), b, ColiftingObject( Y ) ) ),
>     PreCompose( b, MorphismToColiftingObject( Y ) ) ) );;
gap> eq( Opposite( p ), MorphismToColiftingObject( Opposite( X ) ) );
true
gap> eq( Opposite( q ), MorphismFromLiftingObject( Opposite( X ) ) );
true
gap> for H in [ S, T ] do
>     Assert( 0, Length( BasisOfExternalHom( X / H, X / H ) ) = 1 );
>     Assert( 0, IsZeroForMorphisms( f / H ) and not IsZeroForMorphisms( g / H ) );
>     Assert( 0, eq( (g + f) / H, g / H ) );
>     F := StableFreydEquivalence( H );
>     G := InverseForMorphisms( F );
>     Assert( 0, IsIdenticalObj( InverseForMorphisms( G ), F ) );
>     Assert( 0, eq( F( PreCompose( (g + f) / H, b / H ) ), PreCompose( F( (g + f) / H ), F( b / H ) ) ) );
>     for w in [ f, g, g + f, b ] do
>         h := F( w / H );
>         Assert( 0, IsWellDefined( h ) and IsZeroForMorphisms( h ) = IsZeroForMorphisms( w / T ) );
>         Assert( 0, eq( G( h ), w / H ) and eq( F( G( h ) ), h ) );
>     od;
> od;
