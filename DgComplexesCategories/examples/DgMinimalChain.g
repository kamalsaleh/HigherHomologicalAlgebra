# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A composite lost in degree two
#! Start directly from a presentation. Compare the minimum with a short model and check the returned obstruction.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ 1, 2 ], 1 ], [ "b", [ 2, 3 ], 1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ] ];;
T := MinimalFaithfulDgRealizationFromGeneratorsAndRelations( names, arrows, rels );;
DgRealizationBounds( T ) = [ [ 0, 0 ], [ 1, 1 ], [ 2, 2 ] ];
#! true
ab := PreCompose( DgGenerator( T, "a" ), DgGenerator( T, "b" ) );;
not IsZeroForMorphisms( ab[0] );
#! true
S := DgRealizationWithBounds( T, [ [ 0, 1 ], [ 0, 1 ], [ 0, 1 ] ] );;
not IsFaithfulDgRealization( S );
#! true
DgPresentationSupport( S )[1][3] = [ 2 ];
#! true
bounds := SufficientBoundsForDgRealization( S );;
bounds = [ [ 0, 0 ], [ 0, 1 ], [ 0, 2 ] ];
#! true
IsFaithfulDgRealization( DgRealizationWithBounds( S, bounds ) );
#! true
w := ObstructionToFaithfulDgRealization( S );;
DegreeOfDgComplexMorphism( w.morphism ) = 2;
#! true
not IsZeroForMorphisms( HomStructure( w.morphism )[0] );
#! true
IsZeroForMorphisms( HomStructure( ApplyFunctor( w.evaluation, w.morphism ) )[0] );
#! true
ObstructionToFaithfulDgRealization( T ) = fail;
#! true
#! @EndExample
