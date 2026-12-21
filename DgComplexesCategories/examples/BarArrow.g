# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Direct comparison with the full bimodule Hom
#! The ordinary arrow has only lengths zero and one. Compute all
#! module maps independently from the signed naturality equations.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
C := PresentedDgCategory( [ "X", "Y" ], [ [ "a", [ 1, 2 ], 0 ] ], [ [ "d", "a", [] ] ] );;
eps := DgBarAugmentation( C, 1 );;
IsWellDefinedForMorphisms( eps ) and IsClosedDgMorphism( eps );
#! true
B := BasisOfExternalHom( Source( eps ), Range( eps ) );;
SortedList( List( B, DegreeOfHomogeneousMorphismOrFail ) );
#! [ 0, 0, 1 ]
K := DgHochschildCochains( C, 1 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
maps := Concatenation( List( [0,1], n -> List( BasisOfExternalHom( U, K[n] ),
    f -> DgHochschildBimoduleMap( C, 1, n, f ) ) ) );;
ForAll( maps, IsWellDefinedForMorphisms ) and RankMat( List( maps, CoefficientsOfMorphism ) ) = Length( B );
#! true
maps[1] + maps[2] = eps;
#! true
List( [0,1], n -> Length( DgHochschildRepresentativesOrFail( C, 1, n ) ) );
#! [ 1, 0 ]
#! @EndExample
