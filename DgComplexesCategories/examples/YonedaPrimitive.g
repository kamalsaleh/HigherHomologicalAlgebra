# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Yoneda on a generated category of complexes
#! A homotopy survives in the enriched Hom before passing to cohomology.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
P := PresentedDgCategory( names, arrows, rels );;
C := RangeOfFunctor( DgRealizationFunctor( P ) );;
Yd := DgYonedaEmbedding( C );;
a := DgGenerator( C, "a" );;
b := DgGenerator( C, "b" );;
h := DgGenerator( C, "h" );;
t := ApplyFunctor( Yd, h );;
ab := PreCompose( ApplyFunctor( Yd, a ), ApplyFunctor( Yd, b ) );;
DifferentialOfMorphism( t ) = ab and not IsZeroForMorphisms( ab );
#! true
DgYonedaPreimage( t + ab ) = h + PreCompose( a, b );
#! true
Length( BasisOfExternalHom( Source( t ), Range( t ) ) ) = 2;
#! true
IsEmpty( BasisOfExternalHom( Range( t ), Source( t ) ) );
#! true
IsExactDgMorphism( ab ) and WitnessForExactnessOfDgMorphismOrFail( ab ) = t;
#! true
#! @EndExample
