# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Two odd actions on the diagonal
#! The two odd operators anticommute. Their product takes the identity to the nonzero square.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
x := DgGenerator( P, "x" );;
H := DgHomBifunctor( P );;
delta := DiagonalDgBimodule( P );;
e := IdentityMorphism( v );;
l := DgBimoduleAt( delta, x, e );;
r := DgBimoduleAt( delta, e, x );;
s := DgBimoduleAt( delta, x, x );;
PreCompose( l, r ) = s and PreCompose( r, l ) = -s and not IsZeroForMorphisms( s );
#! true
Yd := DgYonedaEmbedding( P );;
l = DgModuleAt( ApplyFunctor( Yd, v ), x ) and r = DgComponentAt( ApplyFunctor( Yd, x ), v );
#! true
a := DgTensorProduct( DgOpposite( x ), e );;
b := DgTensorProduct( DgOpposite( e ), x );;
f := a + 2*b + PreCompose( a, b );;
ApplyFunctor( H, f ) = l + 2*r + s and RespectsDgStructureOnMorphism( H, f );
#! true
DifferentialOfMorphism( l ) = -PreCompose( l, l ) and DifferentialOfMorphism( r ) = PreCompose( r, r );
#! true
B := BasisOfExternalHom( delta, delta );;
Set( B, DegreeOfHomogeneousMorphismOrFail );
#! [ 0, 2 ]
Length( B ) = 2 and ForAll( B, IsWellDefinedForMorphisms );
#! true
copy := DgBimoduleOrFail( P, P, { X, Y } -> DgBimoduleAt( delta, X, Y ),
    { a, b } -> DgBimoduleAt( delta, a, b ) );;
copy = delta;
#! true
#! @EndExample
