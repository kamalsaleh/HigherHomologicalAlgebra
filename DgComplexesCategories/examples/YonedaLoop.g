# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Full faithfulness on an odd loop
#! Compute the entire module Hom by signed naturality independently of Yoneda.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
x := DgGenerator( P, "x" );;
Yd := DgYonedaEmbedding( P );;
M := ApplyFunctor( Yd, v );;
IsWellDefinedForObjects( M ) and IsDgFunctor( ObjectDatum( M ) );
#! true
B := BasisOfExternalHom( M, M );;
Length( B ) = 3 and ForAll( B, IsWellDefinedForMorphisms );
#! true
ForAll( B, b -> ApplyFunctor( Yd, DgYonedaPreimage( b ) ) = b );
#! true
f := IdentityMorphism( v ) + x - 2 * PreCompose( x, x );;
t := ApplyFunctor( Yd, f );;
RespectsDgStructureOnMorphism( Yd, f ) and DgYonedaPreimage( t ) = f;
#! true
DgYonedaExtension( v, M, DgYonedaEvaluation( t ) ) = t;
#! true
LinearCombinationOfMorphisms( CapCategory( M ), M, CoefficientsOfMorphism( t ), B, M ) = t;
#! true
DgModuleAt( M, PreCompose( x, x ) ) = -PreCompose( DgModuleAt( M, x ), DgModuleAt( M, x ) );
#! true
IsExactDgMorphism( IdentityMorphism( M ) );
#! false
wrong := MorphismConstructor( M, [ DgModuleAt( M, x ) ], M );;
IsWellDefinedForMorphisms( wrong );
#! false
#! @EndExample
