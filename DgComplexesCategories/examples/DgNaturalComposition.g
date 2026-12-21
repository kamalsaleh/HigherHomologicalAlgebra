# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Vertical composition and a natural homotopy
#! Evaluation at the single vertex recovers $D(h)=ab$. Compare vertical composition with CAP natural transformations.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
P := FaithfulDgRealizationFromGeneratorsAndRelations( [ "P" ], [], [] );;
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( names, arrows, rels );;
point := X -> DgFunctorObject( DgFunctorByImages( P, S, [ X ], [] ) );;
objs := List( SetOfObjects( S ), point );;
A := objs[1];; B := objs[2];; C := objs[3];;
a := DgNaturalTransformation( A, B, 0, [ DgGenerator( S, "a" ) ] );;
b := DgNaturalTransformation( B, C, 0, [ DgGenerator( S, "b" ) ] );;
h := DgNaturalTransformation( A, C, -1, [ DgGenerator( S, "h" ) ] );;
ab := PreCompose( a, b );;
Differential( h ) = ab;
#! true
IsExactDgComplexMorphism( ab );
#! true
Differential( WitnessForExactnessOfDgComplexMorphism( ab ) ) = ab;
#! true
PreCompose( IdentityMorphism( A ), h ) = h;
#! true
ApplyNaturalTransformation( AsCapNaturalTransformation( a ), DgGenerator( P, "P" ) ) = a[1];
#! true
IsWellDefinedForMorphisms( HomStructure( a, b ) );
#! true
N := VerticalPreCompose( AsCapNaturalTransformation( a ), AsCapNaturalTransformation( b ) );;
ApplyNaturalTransformation( N, DgGenerator( P, "P" ) ) = ab[1];
#! true
DgNaturalTransformationOrFail( A, B, 0, [ b[1] ] ) = fail;
#! true
DgNaturalTransformationOrFail( A, B, 1, [ a[1] ] ) = fail;
#! true
DgNaturalTransformationOrFail( A, B, 0, [] ) = fail;
#! true
#! @EndExample
