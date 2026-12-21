# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A module with trivial loop action
#! The loop acts by zero on a two-term disk. Its identity is an exact module map.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
T := DgModuleValueCategory( RightDgModules( P ) );;
V := UnderlyingCategory( UnderlyingCategory( T ) );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
L := ObjectConstructor( T, DgCochainComplex( UnderlyingCategory( T ), [ u ], -1 ) );;
action := b -> CoefficientsOfMorphism( b )[1] * IdentityMorphism( L );;
M := RightDgModuleOrFail( P, [ L ], action );;
IsWellDefinedForObjects( M ) and IsZeroForMorphisms( DgModuleAt( M, DgGenerator( P, "x" ) ) );
#! true
RightDgModuleOrFail( P, [ L ], b -> IdentityMorphism( L ) ) = fail;
#! true
H := ApplyFunctor( DgYonedaEmbedding( P ), v );;
U := DistinguishedObjectOfHomomorphismStructure( T );;
B := BasisOfExternalHom( U, L );;
List( B, DegreeOfHomogeneousMorphismOrFail );
#! [ -1, 0 ]
s := DgYonedaExtension( v, M, B[1] );;
IsWellDefinedForMorphisms( s ) and DgYonedaEvaluation( s ) = B[1];
#! true
DgYonedaEvaluation( DifferentialOfMorphism( s ) ) = DifferentialOfMorphism( B[1] );
#! true
Length( BasisOfExternalHom( H, M ) ) = 2;
#! true
e := IdentityMorphism( M );;
DifferentialOfMorphism( WitnessForExactnessOfDgMorphismOrFail( e ) ) = e;
#! true
#! @EndExample
