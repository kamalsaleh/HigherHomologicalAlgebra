# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A linear dependence between arrows
#! The local name <C>Length</C> leaves the GAP function available. The relation identifies $x$ with $2y$.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "Length", [ 0, 0 ] ], [ "B", [ 0, 0 ] ] ];;
arrows := [ [ "x", [ 1, 2 ], 0, fail ], [ "y", [ 1, 2 ], 0, fail ] ];;
rels := [ [ "zero", [ [ 1, [ "x" ] ], [ -2, [ "y" ] ] ] ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, rels );;
x := DgGenerator( S, "x" );;
y := DgGenerator( S, "y" );;
x = 2 * y and not IsZeroForMorphisms( y[0] );
#! true
Length( BasisOfHomogeneousDgMorphisms( Source( y ), Range( y ), 0 ) ) = 1;
#! true
#! @EndExample
