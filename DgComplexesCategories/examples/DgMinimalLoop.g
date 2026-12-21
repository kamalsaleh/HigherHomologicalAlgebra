# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Minimal width for a loop
#! The nonzero square of a degree-one endomorphism forces three consecutive terms.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
DgPresentationSupport( S ) = [ [ [ 0, 1, 2 ] ] ];
#! true
T := MinimalFaithfulDgRealization( S );;
DgRealizationBounds( T ) = [ [ 0, 2 ] ];
#! true
IsFaithfulDgRealization( T );
#! true
#! @EndExample
