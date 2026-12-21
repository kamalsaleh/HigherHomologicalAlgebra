# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A bimodule over two different categories
#! The first factor is an arrow and the second is the dual numbers.
#! Both vertices carry the unit. The arrow acts by the identity and the loop acts by zero.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
A := PresentedDgCategory( [ "X", "Y" ], [ [ "a", [ 1, 2 ], 0 ] ], [ [ "d", "a", [] ] ] );;
B := PresentedDgCategory( [ "V" ], [ [ "b", [ 1, 1 ], 0 ] ],
    [ [ "d", "b", [] ], [ "zero", [ [ 1, [ "b", "b" ] ] ] ] ] );;
a := DgGenerator( A, "a" );; b := DgGenerator( B, "b" );;
R := DgBimodules( A, B );;
T := DgModuleValueCategory( R );;
U := DistinguishedObjectOfHomomorphismStructure( T );;
e := IdentityMorphism( U );;
value := { X, Y } -> U;;
action := { f, g } -> CoefficientsOfMorphism( g )[1] * e;;
M := DgBimoduleOrFail( A, B, value, action );;
IsIdenticalObj( CapCategory( M ), R ) and IsWellDefinedForObjects( M );
#! true
DgBimoduleAt( M, a, IdentityMorphism( Source( b ) ) ) = e and IsZeroForMorphisms( DgBimoduleAt( M, a, b ) );
#! true
DgBimoduleOrFail( A, B, value, { f, g } -> e ) = fail;
#! true
t := IdentityMorphism( M );;
DgComponentAt( t, Source( a ), Source( b ) ) = e and Length( BasisOfExternalHom( M, M ) ) = 1;
#! true
LinearCombinationOfMorphisms( R, M, CoefficientsOfMorphism( 3*t ), BasisOfExternalHom( M, M ), M ) = 3*t;
#! true
#! @EndExample
