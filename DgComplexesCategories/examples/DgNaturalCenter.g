# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section An exact component without a natural primitive
#! The graded center excludes the odd generator of the cubic DG algebra.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
v := DgGenerator( S, "V" );;
x := DgGenerator( S, "x" );;
F := DgFunctorObject( DgFunctorByImages( S, S, [ v ], [ x ] ) );;
IsWellDefinedForObjects( F );
#! true
DgNaturalTransformationOrFail( F, F, 1, [ x ] ) = fail;
#! true
z := DgNaturalTransformation( F, F, 2, [ Differential( x ) ] );;
IsClosedDgComplexMorphism( z );
#! true
IsExactDgComplexMorphism( z[1] ) and not IsExactDgComplexMorphism( z );
#! true
IsWellDefinedForMorphisms( EmbeddingOfDgNaturalTransformations( F, F ) );
#! true
HomStructure( F, F, HomStructure( z ) ) = z;
#! true
IsEmpty( BasisOfHomogeneousDgMorphisms( F, F, 1 ) );
#! true
not IsZeroForObjects( CohomologyAt( AsCochainComplex( HomStructure( F, F ) ), 2 ) );
#! true
#! @EndExample
