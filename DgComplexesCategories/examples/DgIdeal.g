# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Differentiating a relation after an odd prefix
#! The ideal contains both $x(a-2b)$ and its differential. The closed prefix of degree $-1$ contributes a minus sign.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ -1, -1 ] ], [ "Z", [ -1, 0 ] ] ];;
arrows := [ [ "x", [ 1, 2 ], -1, fail ], [ "a", [ 2, 3 ], 0, fail ],
            [ "b", [ 2, 3 ], 0, fail ] ];;
rels := [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "a" ] ], [ -2, [ "b" ] ] ] ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, rels );;
x := DgGenerator( S, "x" );;
b := DgGenerator( S, "b" );;
f := DgRealizationOnHom( Source( x ), Range( b ) );;
IsWellDefinedForMorphisms( f );
#! true
IsFaithfulDgRealization( S );
#! true
IsIsomorphism( Source( f )^(-1) ) and not IsZeroForObjects( Source( f )[-1] );
#! true
Differential( PreCompose( x, b ) ) = AdditiveInverse( PreCompose( x, Differential( b ) ) );
#! true
#! @EndExample
