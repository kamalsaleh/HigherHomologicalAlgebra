# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Testing the differential of a generator
#! The relation $ab=0$ makes the first square commute. The square at $Du$ excludes the family with components zero and $b$.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "P", "Q" ],
    [ [ "u", [ 1, 2 ], 0 ] ], [] );;
T := FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y", "Z" ],
    [ [ "a", [ 1, 2 ], 0 ], [ "b", [ 2, 3 ], 0 ] ],
    [ [ "zero", [ [ 1, [ "a", "b" ] ] ] ] ] );;
a := DgGenerator( T, "a" );;
b := DgGenerator( T, "b" );;
F := DgFunctorObject( DgFunctorByImages( S, T, [ Source( a ), Range( a ) ], [ a ] ) );;
G := DgFunctorObject( DgFunctorByImages( S, T, [ Range( a ), Range( b ) ], [ b ] ) );;
IsZeroForMorphisms( HomStructure( PreCompose( a, b ) )[0] );
#! true
not IsZeroForMorphisms( HomStructure( PreCompose( Differential( a ), b ) )[0] );
#! true
DgNaturalTransformationOrFail( F, G, 0, [ 0*a, b ] ) = fail;
#! true
eta := DgNaturalTransformation( F, G, 0, [ -1*a, b ] );;
IsWellDefinedForMorphisms( Differential( eta ) );
#! true
not IsClosedDgComplexMorphism( eta );
#! true
IsClosedDgComplexMorphism( Differential( eta ) );
#! true
IsWellDefinedForMorphisms( EmbeddingOfDgNaturalTransformations( F, G ) );
#! true
deta := Differential( eta );;
IsExactDgComplexMorphism( deta );
#! true
p := WitnessForExactnessOfDgComplexMorphism( deta );;
IsWellDefinedForMorphisms( p ) and Differential( p ) = deta;
#! true
#! @EndExample
