# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The differential ideal of an odd path
#! Leaving both differentials unspecified introduces formal arrows.
#! Since $a$ is odd, differentiating $ab=0$ gives $(Da)b=a(Db)$.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
arrows := [ [ "a", [ 1, 2 ], 1 ], [ "b", [ 2, 3 ], 0 ] ];;
rels := [ [ "zero", [ [ 1, [ "a", "b" ] ] ] ] ];;
P := PresentedDgCategory( [ "U", "V", "W" ], arrows, rels );;
a := DgGenerator( P, "a" );;
b := DgGenerator( P, "b" );;
IsZeroForMorphisms( PreCompose( a, b ) );
#! true
c := PreCompose( DifferentialOfMorphism( a ), b );;
c = PreCompose( a, DifferentialOfMorphism( b ) ) and not IsZeroForMorphisms( c );
#! true
IsZeroForMorphisms( DifferentialOfMorphism( c ) );
#! false
F := DgRealizationFunctor( P );;
G := InverseDgRealizationFunctor( P );;
RespectsDgStructureOnMorphism( F, c ) and ApplyFunctor( G, ApplyFunctor( F, c ) ) = c;
#! true
#! @EndExample
