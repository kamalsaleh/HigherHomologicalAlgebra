# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, C, V, arrow, square, relation, left, right, S, T, D
#@local F, G, U, id, z, a, X, f, g, p, q, eq
#@local w, H, Y, b, h

gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> LoadPackage( "StableCategories", false );;

# Presheaves reverse the generating arrow, hence the order (target,source).
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "fr(t,s)[a:t->s]" ) )] );;
gap> C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
gap> V := Target( C );;
gap> arrow := a -> CreatePreSheafByValues( C, Pair( [ Target( a ), Source( a ) ], [ a ] ) );;
gap> square := { X, u, v, Y } -> CreatePreSheafMorphismByValues( C, X, [ v, u ], Y );;
gap> relation := X -> ValuesOfPreSheaf( X )[2][1];;

# The distinguished objects are split epimorphisms. For a:R -> M
# the left approximation has target [a,1]:R + M -> M.
gap> left := function ( cat, X )
>     local a, id, i;
>     a := relation( X );
>     id := IdentityMorphism( Target( a ) );
>     i := InjectionOfCofactorOfDirectSum( [ Source( a ), Target( a ) ], 1 );
>     return square( X, i, id, arrow( UniversalMorphismFromDirectSum( [ a, id ] ) ) );
> end;;

# The right approximation has source pr_1:R + ker(a) -> R.
gap> right := function ( cat, X )
>     local a, j, r;
>     a := relation( X );
>     j := KernelEmbedding( a );
>     r := ProjectionInFactorOfDirectSum( [ Source( a ), Source( j ) ], 1 );
>     return square( arrow( r ), UniversalMorphismFromDirectSum( [ IdentityMorphism( Source( a ) ), j ] ), a, X );
> end;;
gap> AddMorphismFromLiftingObject( C, right );
gap> AddMorphismToColiftingObject( C, left );
gap> Finalize( C );;
gap> S := StableCategoryByClassOfLiftingObjects( C );;
gap> T := StableCategoryByClassOfColiftingObjects( C );;
gap> D := FreydCategory( V );;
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
>     # Forget the relation component. In the other direction choose a witness.
>     F := CapFunctor( "From stable squares to Freyd presentations", H, D );
>     AddObjectFunction( F, X -> FreydCategoryObject( relation( UnderlyingCell( X ) ) ) );
>     AddMorphismFunction( F, { X, f, Y } -> FreydCategoryMorphism( X, ValuesOnAllObjects( UnderlyingCell( f ) )[1], Y ) );
>     G := CapFunctor( "From Freyd presentations to stable squares", D, H );
>     AddObjectFunction( G, X -> arrow( RelationMorphism( X ) ) / H );
>     AddMorphismFunction( G, { X, f, Y } -> StableCategoryMorphism( X,
>         square( UnderlyingCell( X ), MorphismWitness( f ), UnderlyingMorphism( f ), UnderlyingCell( Y ) ), Y ) );
>     Assert( 0, eq( F( PreCompose( (g + f) / H, b / H ) ), PreCompose( F( (g + f) / H ), F( b / H ) ) ) );
>     for w in [ f, g, g + f, b ] do
>         h := F( w / H );
>         Assert( 0, IsWellDefined( h ) and IsZeroForMorphisms( h ) = IsZeroForMorphisms( w / T ) );
>         Assert( 0, eq( G( h ), w / H ) and eq( F( G( h ) ), h ) );
>     od;
> od;
