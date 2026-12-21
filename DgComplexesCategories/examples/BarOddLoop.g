# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The length cutoff on a positive loop
#! Repeated copies of x contribute to the same total degree at every length.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
x := DgGenerator( P, "x" );;
K := DgHochschildCochains( P, 2 );;
IsWellDefinedForObjects( K );
#! true
DgHochschildCohomologyAtOrFail( P, 2, 0 ) = fail;
#! true
B := DgBarResolution( P, 1 );;
IsWellDefinedForObjects( DgBimoduleAt( B, v, v ) ) and IsClosedDgMorphism( DgBarAugmentation( P, 1 ) );
#! true
RespectsDgStructureOnMorphism( ObjectDatum( B ), DgTensorProduct( DgOpposite( x ), IdentityMorphism( v ) ) );
#! true
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
labels := DgHochschildBasisLabels( P, 2, 0 );;
g := BasisOfExternalHom( U, K[0] )[Position( labels, [ v, [ x ], IdentityMorphism( v ) ] )];;
DifferentialOfMorphism( DgHochschildBimoduleMap( P, 2, 0, g ) ) =
    DgHochschildBimoduleMap( P, 2, 1, PreCompose( g, K^0 ) );
#! true
#! @EndExample
