# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "TiltingMutation" );
gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
gap> stalks := CreateStrongExceptionalSequence( P );;
gap> left := List( [1..3], i -> LeftTiltingMutation( stalks, i ) );;
gap> right := List( [1..3], i -> RightTiltingMutation( stalks, i ) );;
gap> List( Concatenation( left, right ), m -> m.is_tilting );
[ true, true, false, false, true, true ]
gap> exact := m -> IsExactTriangle( m.triangle^0, m.triangle^1, m.triangle^2 );;
gap> ForAll( Concatenation( left, right ), exact );
true
gap> ForAll( left, m -> m.triangle^0 = m.approximation ) and ForAll( right, m -> m.triangle^1 = m.approximation );
true

# The composite is redundant in both approximations.
gap> path := BasisOfExternalHom( P[1], P[3] )[1];;
gap> Length( left[1].components ) = 1 and IsColiftable( left[1].approximation, path );
true
gap> Length( right[3].components ) = 1 and IsLiftable( path, right[3].approximation );
true
gap> reverse := m -> RightTiltingMutation( m.sequence, m.replacement_index );;
gap> recovered := reverse( left[1] );;
gap> recovered.is_tilting and IsIsomorphism( BasisOfExternalHom( P[1], recovered.replacement )[1] );
true
gap> back := LeftTiltingMutation( right[3].sequence, right[3].replacement_index );;
gap> back.is_tilting and IsIsomorphism( BasisOfExternalHom( P[3], back.replacement )[1] );
true

# Zero approximations at the boundary, and a nonzero approximation
# obstructed by the quadratic relation in the tilted line.
gap> blocked := LeftTiltingMutation( left[2].sequence, 2 );;
gap> List( [ left[3], right[1], blocked ], m -> Length( m.components ) );
[ 0, 0, 1 ]
gap> witness := function( m )
>     local w;
>     w := m.obstruction;
>     return m.is_tilting = false and m.sequence = fail and w.shift = -1 and
>         IsEqualForObjects( Source( w.morphism ), m.summands[w.source] ) and
>         IsEqualForObjects( Range( w.morphism ), Shift( m.summands[w.target], w.shift ) ) and
>         not IsZeroForMorphisms( w.morphism );
> end;;
gap> ForAll( [ left[3], right[1], blocked ], witness );
true

# A rigid mutation of a proper sequence still misses a generator.
gap> partial := LeftTiltingMutation( P{[1,2]}, 1 );;
gap> partial.obstruction = fail and partial.is_tilting = false and not IsFullStrongExceptionalSequenceOrFail( partial.sequence );
true

# Parallel arrows contribute separate copies over the finite field.
gap> k := HomalgRingOfIntegers( 2 );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )] );;
gap> D := AdditiveClosure( A );;
gap> K := HomotopyCategoryByCochains( D );;
gap> P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
gap> stalks := CreateStrongExceptionalSequence( P );;
gap> mutations := [ LeftTiltingMutation( stalks, 1 ), RightTiltingMutation( stalks, 2 ) ];;
gap> ForAll( mutations, m -> m.is_tilting and exact( m ) and Length( m.components ) = 2 and
>     HomomorphismStructureOnObjectsRanks( AbstractionAlgebroid( m.sequence ) ) = [ [1,2], [0,1] ] );
true
gap> STOP_TEST( "TiltingMutation", 1 );
