# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A full embedding that misses a component
#! A second connected component contributes an independent central identity.
#! The two restrictions therefore cannot give a comparison in degree zero.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
A := PresentedDgCategory( [ "X", "Y" ], [ [ "a", [1,2], 0 ] ], [ [ "d", "a", [] ] ] );;
C := PresentedDgCategory( [ "X", "Y", "Z" ], [ [ "a", [1,2], 0 ] ], [ [ "d", "a", [] ] ] );;
F := DgFullEmbeddingByBasisOrFail( A, C, SetOfObjectsOfCategory( C ){[1,2]} );;
IsDgFunctor( F ) and not IsIsomorphism( DgHochschildRestrictionAtOrFail( F, 1, 0 ) );
#! true
DgMoritaComparisonAtOrFail( F, IdentityFunctor( C ), 1, 0 ) = fail;
#! true
DgHochschildSliceInverseOrFail( F, IdentityFunctor( A ), 1 ) = fail;
#! true
K := DgHochschildCochains( A, 1 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
DgHochschildCocycleLiftOrFail( F, 1, 0, BasisOfExternalHom( U, K[0] )[1] ) = fail;
#! true
#! @EndExample
