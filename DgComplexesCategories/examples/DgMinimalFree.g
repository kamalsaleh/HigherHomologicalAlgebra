# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Two arrows with unrestricted differential
#! With no closedness equations, the formal differentials also consume degrees. The minimum uses five terms.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ 0, 1 ] ], [ "Z", [ 1, 1 ] ] ];;
arrows := [ [ "a", [ "X", "Y" ], 0, fail ],
            [ "b", [ "Y", "Z" ], 0, fail ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, [] );;
T := MinimalFaithfulDgRealization( S );;
Sum( DgRealizationBounds( T ), b -> b[2]-b[1]+1 ) = 5;
#! true
IsFaithfulDgRealization( T );
#! true
#! @EndExample
