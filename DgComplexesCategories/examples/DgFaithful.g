# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Realizing a primitive from the presentation
#! The constructor chooses supports. Evaluation preserves the nonzero boundary $ab=D(h)$ and has an inverse in degree $-1$.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( names, arrows, rels );;
f := DgRealizationOnHom( DgGenerator( S, "X" ), DgGenerator( S, "Z" ) );;
IsWellDefinedForMorphisms( f );
#! true
IsIsomorphism( f[-1] ) and IsIsomorphism( f[0] );
#! true
IsFaithfulDgRealization( S );
#! true
IsIdenticalObj( FaithfulDgRealization( S ), S );
#! true
ab := PreCompose( DgGenerator( S, "a" ), DgGenerator( S, "b" ) );;
Differential( DgGenerator( S, "h" ) ) = ab;
#! true
IsExactDgComplexMorphism( ab ) and not IsZeroForMorphisms( ab[0] );
#! true
PreCompose( f[-1], InverseForMorphisms( f[-1] ) ) = IdentityMorphism( Source( f )[-1] );
#! true
#! @EndExample
