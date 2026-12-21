# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A natural primitive over a point
#! Use the presentation with D(h) = ab. The composite of the two
#! degree-zero transformations has a degree minus one primitive.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
P := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "P" ], [], [] ) );;
T := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y", "Z" ],
    [ [ "a", [ 1, 2 ], 0 ], [ "b", [ 2, 3 ], 0 ], [ "h", [ 1, 3 ], -1 ] ],
    [ [ "d", "a", [] ], [ "d", "b", [] ], [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ] ) );;
p := DgGenerator( P, "P" );;
functors := List( SetOfObjectsOfCategory( T ), v -> DgFunctorByImages( P, T, [ v ], [] ) );;
component := { i, j, name } -> TotalDgNaturalTransformationOrFail( functors[i], functors[j], [ DgGenerator( T, name ) ] );;
a := component( 1, 2, "a" );;
b := component( 2, 3, "b" );;
h := component( 1, 3, "h" );;
ab := PreCompose( a, b );;
DifferentialOfMorphism( h ) = ab and IsExactDgMorphism( ab );
#! true
w := WitnessForExactnessOfDgMorphismOrFail( ab );;
w <> fail and Differential( w ) = ab and DegreeOfHomogeneousMorphismOrFail( w ) = -1;
#! true
DgComponentAt( Differential( h ), p ) = Differential( DgComponentAt( h, p ) );
#! true
N := VerticalPreCompose( AsCapNaturalTransformation( a ), AsCapNaturalTransformation( b ) );;
ApplyNaturalTransformation( N, p ) = DgComponentAt( ab, p );
#! true
IsDgNaturalOnMorphism( functors[1], functors[3], IdentityMorphism( p ), DgComponentAt( w, p ), DgComponentAt( w, p ) );
#! true
#! @EndExample
