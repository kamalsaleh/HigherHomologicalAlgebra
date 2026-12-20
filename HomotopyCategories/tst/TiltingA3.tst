# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "TiltingA3" );
gap> ReadPackage( "HomotopyCategories", "examples/TiltingA3.g" );;
gap> IsStrongExceptionalSequence( seq ) and IsFullStrongExceptionalSequenceOrFail( seq );
true
gap> IsTiltingComplexOrFail( DirectSum( L ) );
true
gap> IsTiltingComplexOrFail( Reversed( L ) );
true
gap> IsStrongExceptionalSequenceOfObjects( Reversed( L ) );
false
gap> IsExceptionalSequenceOfObjects( [ P[1], Shift( P[2], 3 ) ] );
true
gap> IsStrongExceptionalSequenceOfObjects( [ P[1], Shift( P[2], 3 ) ] );
false
gap> IsTiltingComplexOrFail( [ P[1], P[3], firstCone ] );
false
gap> IsStrongExceptionalSequenceOfObjects( [ P[1], P[3], firstCone ] );
false
gap> HomomorphismStructureOnObjectsRanks( B );
[ [ 1, 1, 1 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ]
gap> checkAdjunction := function( seq, P )
>     local K, H, F, G, f, g, eta, eps, unit, counit, left, right, check, a, b;
>     K := AmbientCategory( seq );
>     F := ConvolutionFunctor( seq );
>     G := ReplacementFunctor( seq );
>     H := SourceOfFunctor( F );
>     f := x -> ApplyFunctor( F, x );
>     g := x -> ApplyFunctor( G, x );
>     eta := UnitOfConvolutionReplacementAdjunction( seq );
>     eps := CounitOfConvolutionReplacementAdjunction( seq );
>     unit := x -> ApplyNaturalTransformation( eta, x );
>     counit := x -> ApplyNaturalTransformation( eps, x );
>     left := x -> IsCongruentForMorphisms( K, PreCompose( f( unit( x ) ), counit( f( x ) ) ), IdentityMorphism( f( x ) ) );
>     right := y -> IsCongruentForMorphisms( H, PreCompose( unit( g( y ) ), g( counit( y ) ) ), IdentityMorphism( g( y ) ) );
>     Assert( 0, ForAll( P, right ) and ForAll( List( P, g ), left ) );
>     Assert( 0, right( Shift( P[1], 1 ) ) );
>     Assert( 0, ForAll( P, x -> IsCongruentForMorphisms( H, g( IdentityMorphism( x ) ), IdentityMorphism( g( x ) ) ) ) );
>     check := function( h )
>         local t;
>         t := g( h );
>         return IsCongruentForMorphisms( K, PreCompose( f( t ), counit( Range( h ) ) ),
>                    PreCompose( counit( Source( h ) ), h ) ) and
>                IsCongruentForMorphisms( H, PreCompose( t, unit( Range( t ) ) ),
>                    PreCompose( unit( Source( t ) ), g( f( t ) ) ) );
>     end;
>     a := BasisOfExternalHom( P[1], P[2] )[1];
>     b := BasisOfExternalHom( P[2], P[3] )[1];
>     Assert( 0, ForAll( [ a, b, PreCompose( a, b ) ], check ) );
>     Assert( 0, IsCongruentForMorphisms( H, g( PreCompose( a, b ) ), PreCompose( g( a ), g( b ) ) ) );
> end;;
gap> checkAdjunction( seq, P );
gap> secondCone := CreateComplex( K, [ AsAdditiveClosureMorphism( A.b ) ], -1 );;
gap> line := CreateStrongExceptionalSequence( [ P[1], P[3], secondCone ] );;
gap> IsFullStrongExceptionalSequenceOrFail( line );
true
gap> arrows := SetOfGeneratingMorphisms( AbstractionAlgebroid( line ) );;
gap> Length( arrows ) = 2 and IsZeroForMorphisms( PreCompose( arrows[1], arrows[2] ) );
true
gap> into := IsomorphismIntoAbstractionAlgebroid( line );;
gap> from := IsomorphismFromAbstractionAlgebroid( line );;
gap> ForAll( arrows, a -> ApplyFunctor( into, ApplyFunctor( from, a ) ) = a );
true

# The counit of a proper sequence need not be invertible.
gap> pair := CreateStrongExceptionalSequence( P{[1,2]} );;
gap> IsFullStrongExceptionalSequenceOrFail( pair );
false
gap> c := ApplyNaturalTransformation( CounitOfConvolutionReplacementAdjunction( pair ), P[3] );;
gap> not IsIsomorphism( c ) and not IsZeroForMorphisms( c );
true
gap> STOP_TEST( "TiltingA3", 1 );
