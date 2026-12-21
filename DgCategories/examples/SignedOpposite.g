# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section An odd square in the signed opposite
#! The unsigned opposite preserves the square of x. The signed
#! opposite negates that square and keeps the original differential.
#! @BeginExample
LoadPackage( "DgCategories", false );
#! true
A := CubicGradedCategory( true );;
v := ObjectConstructor( A, 1 );;
x := MorphismConstructor( A, v, [ 0, 1, 0 ], v );;
e := IdentityMorphism( v );;
O := DgOpposite( A );;
y := DgOpposite( x );;
IsDgCategory( O ) and IsIdenticalObj( DgOpposite( O ), A ) and IsIdenticalObj( DgOpposite( y ), x );
#! true
PreCompose( y, y ) = -DifferentialOfMorphism( y ) and not IsZeroForMorphisms( DifferentialOfMorphism( y ) );
#! true
PreCompose( Opposite( x ), Opposite( x ) ) = Opposite( PreCompose( x, x ) );
#! true
f := DgOpposite( e + x );;
PreCompose( f, f ) = DgOpposite( e + x + x - PreCompose( x, x ) );
#! true
maps := [ y, f, DifferentialOfMorphism( y ), IdentityMorphism( DgOpposite( v ) ), y - y ];;
ForAll( maps, a -> ForAll( maps, b -> DifferentialOfMorphism( PreCompose( a, b ) ) =
    PreCompose( DifferentialOfMorphism( a ), b ) + PreCompose( GradingInvolution( a ), DifferentialOfMorphism( b ) ) ) );
#! true
F := DgOpposite( IdentityFunctor( A ) );;
IsDgFunctor( F ) and ApplyFunctor( F, f ) = f and RespectsDgStructureOnMorphism( F, f );
#! true
#! @EndExample
