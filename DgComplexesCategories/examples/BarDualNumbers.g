# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The dual numbers through degree two
#! Each normalized length contributes two coordinates. The odd
#! coboundary sends the constant output to twice the loop.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
C := PresentedDgCategory( [ "V" ], [ [ "x", [ 1, 1 ], 0 ] ],
    [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] );;
K := DgHochschildCochains( C, 3 );;
IsWellDefinedForObjects( K );
#! true
DgHochschildCohomologyAtOrFail( C, 2, 2 ) = fail;
#! true
List( [0..2], n -> Length( DgHochschildRepresentativesOrFail( C, 3, n ) ) );
#! [ 2, 1, 1 ]
r := DgHochschildRepresentativesOrFail( C, 3, 2 )[1];;
IsZeroForMorphisms( PreCompose( r, K^2 ) ) and DgHochschildPrimitiveOrFail( K, 2, r ) = fail;
#! true
v := DgGenerator( C, "V" );;
x := DgGenerator( C, "x" );;
labels := DgHochschildBasisLabels( C, 3, 1 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
u := BasisOfExternalHom( U, K[1] )[Position( labels, [ v, [ x ], IdentityMorphism( v ) ] )];;
b := PreCompose( u, K^1 );;
CoefficientsOfMorphism( b );
#! [ 0, 2 ]
PreCompose( DgHochschildPrimitiveOrFail( K, 2, b ), K^1 ) = b;
#! true
t := DgHochschildBimoduleMap( C, 3, 1, u );;
DifferentialOfMorphism( t ) = DgHochschildBimoduleMap( C, 3, 2, b );
#! true
IsClosedDgMorphism( DgHochschildBimoduleMap( C, 3, 2, r ) );
#! true
#! @EndExample
