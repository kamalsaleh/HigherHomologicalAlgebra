# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Keeping a nonzero boundary
#! The degrees minus one and zero in the Hom from X to Z require at least four terms across the three vertices.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ 0, 0 ] ], [ "Z", [ -1, 0 ] ] ];;
arrows := [ [ "a", [ "X", "Y" ], 0, fail ],
            [ "b", [ "Y", "Z" ], 0, fail ],
            [ "h", [ "X", "Z" ], -1, fail ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, rels );;
T := MinimalFaithfulDgRealization( S );;
IsFaithfulDgRealization( T );
#! true
Sum( DgRealizationBounds( T ), b -> b[2]-b[1]+1 ) = 4;
#! true
h := DgGenerator( T, "h" );;
Differential( h ) = PreCompose( DgGenerator( T, "a" ), DgGenerator( T, "b" ) );
#! true
not IsZeroForMorphisms( HomStructure( Differential( h ) )[0] );
#! true
#! @EndExample
