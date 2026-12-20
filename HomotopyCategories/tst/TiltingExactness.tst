# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "TiltingExactness" );
gap> ReadPackage( "HomotopyCategories", "examples/TiltingA3.g" );;
gap> checkExact := function( J, a )
>     local c, j, T, TJ, U;
>     c := CommutativityNaturalTransformationWithShiftFunctor( J );
>     j := x -> ApplyFunctor( J, x );
>     Assert( 0, IsIsomorphism( c( Source( a ) ) ) and IsIsomorphism( c( Range( a ) ) ) );
>     Assert( 0, IsCongruentForMorphisms( PreCompose( j( ShiftOfMorphism( a ) ), c( Range( a ) ) ),
>         PreCompose( c( Source( a ) ), ShiftOfMorphism( j( a ) ) ) ) );
>     T := StandardExactTriangle( a );
>     TJ := ExtendFunctorToCategoryOfTriangles( J );
>     U := ApplyFunctor( TJ, T );
>     Assert( 0, IsExactTriangle( U^0, U^1, U^2 ) );
>     Assert( 0, IsWellDefined( ApplyFunctor( TJ, IdentityMorphism( T ) ) ) );
>     return U;
> end;;
gap> H := SourceOfFunctor( F );;
gap> stalk := x -> CreateComplex( H, x / DefiningCategory( H ), 0 );;
gap> a := BasisOfExternalHom( stalk( seq[1] ), stalk( seq[2] ) )[1];;
gap> b := BasisOfExternalHom( P[1], P[2] )[1];;

# These nonsplit triangles over Q detect the sign on the connecting map.
gap> images := [ checkExact( F, a ), checkExact( F, ShiftOfMorphism( a ) ),
>     checkExact( F, StandardExactTriangle( a )^2 ), checkExact( G, b ) ];;
gap> ForAll( images, T -> not IsExactTriangle( T^0, T^1, -(T^2) ) );
true

# The unit and counit commute with suspension.
gap> sigmaF := CommutativityNaturalTransformationWithShiftFunctor( F );;
gap> f := x -> ApplyFunctor( F, x );;
gap> g := x -> ApplyFunctor( G, x );;
gap> checkUnit := x -> IsCongruentForMorphisms(
>     PreComposeList( [ eta( ShiftOfObject( x ) ), g( sigmaF( x ) ), sigmaG( f( x ) ) ] ),
>     ShiftOfMorphism( eta( x ) ) );;
gap> checkUnit( Source( a ) ) and checkUnit( StandardConeObject( a ) );
true
gap> IsCongruentForMorphisms( PreComposeList( [ f( sigmaG( P[1] ) ), sigmaF( g( P[1] ) ),
>     ShiftOfMorphism( eps( P[1] ) ) ] ), eps( ShiftOfObject( P[1] ) ) );
true

# Check the change of presentation in both directions.
gap> FA := ConvolutionFunctorFromHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid( seq );;
gap> GA := ReplacementFunctorIntoHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid( seq );;
gap> HA := SourceOfFunctor( FA );;
gap> stalkA := x -> CreateComplex( HA, x / DefiningCategory( HA ), 0 );;
gap> vtx := List( SetOfObjects( B ), stalkA );;
gap> checkExact( FA, BasisOfExternalHom( vtx[1], vtx[2] )[1] );;
gap> checkExact( GA, b );;

# The mate is invertible even when the counit at the third stalk is not.
gap> pair := CreateStrongExceptionalSequence( P{[1,2]} );;
gap> checkExact( ReplacementFunctor( pair ), BasisOfExternalHom( P[2], P[3] )[1] );;
gap> STOP_TEST( "TiltingExactness", 1 );
