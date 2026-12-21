# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Closure of the ideal under the differential
#! From $D(x)=y$, $x^2=0$ and $xy=0$ we obtain $yx=0$ and $y^2=0$ by differentiation.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ 1, 1 ], 0 ], [ "y", [ 1, 1 ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "y" ] ] ] ], [ "d", "y", [] ],
          [ "zero", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "y" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
x := DgGenerator( S, "x" );;
y := DgGenerator( S, "y" );;
Differential( x ) = y and not IsZeroForMorphisms( y[0] );
#! true
IsZeroForMorphisms( PreCompose( y, x )[0] );
#! true
IsFaithfulDgRealization( S );
#! true
Length( AmbientBasisOfGeneratedDgSubcategory( S ) ) = 3;
#! true
#! @EndExample
