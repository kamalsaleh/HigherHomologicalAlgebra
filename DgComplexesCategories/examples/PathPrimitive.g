# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Evaluating paths and recovering a primitive
#! Recover the degree minus one arrow from the generated subcategory.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
P := PresentedDgCategory( names, arrows, rels );;
a := DgGenerator( P, "a" );;
b := DgGenerator( P, "b" );;
h := DgGenerator( P, "h" );;
ab := PreCompose( a, b );;
DifferentialOfMorphism( h ) = ab and not IsZeroForMorphisms( ab );
#! true
F := DgRealizationFunctor( P );;
G := InverseDgRealizationFunctor( P );;
ApplyFunctor( F, ab ) = PreCompose( ApplyFunctor( F, a ), ApplyFunctor( F, b ) );
#! true
ApplyFunctor( G, ApplyFunctor( F, h + ab ) ) = h + ab;
#! true
primitive := WitnessForExactnessOfDgMorphismOrFail( ApplyFunctor( F, ab ) );;
ApplyFunctor( G, primitive ) = h;
#! true
z := ZeroMorphism( Range( b ), Source( a ) );;
ApplyFunctor( G, ApplyFunctor( F, z ) ) = z;
#! true
#! @EndExample
