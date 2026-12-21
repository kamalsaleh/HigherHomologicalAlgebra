# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A cycle with nonmonomial relations
#! The relations $aba=2a$ and $bab=2b$ shorten every alternating path of length at least three.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
arrows := [ [ "a", [ 1, 2 ], 0 ], [ "b", [ 2, 1 ], 0 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "zero", [ [ 1, [ "a", "b", "a" ] ], [ -2, [ "a" ] ] ] ],
          [ "zero", [ [ 1, [ "b", "a", "b" ] ], [ -2, [ "b" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y" ], arrows, rels );;
a := DgGenerator( S, "a" );;
b := DgGenerator( S, "b" );;
PreCompose( PreCompose( a, b ), a ) = 2 * a;
#! true
IsFaithfulDgRealization( S );
#! true
objs := SetOfObjects( S );;
dims := List( objs, u -> List( objs, v ->
    Length( BasisOfHomogeneousDgMorphisms( u, v, 0 ) ) ) );;
dims = [ [ 2, 1 ], [ 1, 2 ] ];
#! true
#! @EndExample
