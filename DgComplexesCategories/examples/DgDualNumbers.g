# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Dual numbers and the free loop
#! A closed loop with square zero gives the dual numbers. Removing the square relation makes the path basis infinite.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ 1, 1 ], 0 ] ];;
rels := [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
IsFaithfulDgRealization( S );
#! true
v := DgGenerator( S, "V" );;
Length( BasisOfHomogeneousDgMorphisms( v, v, 0 ) ) = 2;
#! true
x := DgGenerator( S, "x" );;
IsZeroForMorphisms( PreCompose( x, x )[0] );
#! true
FaithfulDgRealizationFromGeneratorsAndRelationsOrFail(
    [ "V" ], loops, [ [ "d", "x", [] ] ] ) = fail;
#! true
#! @EndExample
