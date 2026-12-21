# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Negative degrees and disconnected support
#! The relation kills the second generator. The isolated vertex can start in degree zero independently.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ -2, -2 ] ], [ "Z", [ 5, 5 ] ] ];;
arrows := [ [ "a", [ 1, 2 ], -2, fail ], [ "b", [ 2, 3 ], 7, fail ] ];;
rels := [ [ "d", "a", [] ], [ "zero", [ [ 1, [ "b" ] ] ] ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, rels );;
T := MinimalFaithfulDgRealization( S );;
DgRealizationBounds( T ) = [ [ 0, 0 ], [ -2, -2 ], [ 0, 0 ] ];
#! true
IsFaithfulDgRealization( T );
#! true
IsZeroForMorphisms( HomStructure( DgGenerator( T, "b" ) )[0] );
#! true
#! @EndExample
