# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section A tensor product in a nonhomogeneous basis
#! Use the basis $1+x,x,x^2$ on the left and the standard basis on
#! the right. Signs are determined by the projections of a map.
#! @BeginExample
LoadPackage( "DgCategories", false );
#! true
A := CubicGradedCategory( true, [ [ 1, 1, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ] );;
B := CubicGradedCategory( true, IdentityMat( 3 ) );;
v := ObjectConstructor( A, 1 );;
w := ObjectConstructor( B, 1 );;
x := MorphismConstructor( A, v, [ 0, 1, 0 ], v );;
y := MorphismConstructor( B, w, [ 0, 1, 0 ], w );;
T := DgTensorProduct( A, B );;
a := DgTensorProduct( v, w );;
l := DgTensorProduct( x, IdentityMorphism( w ) );;
r := DgTensorProduct( IdentityMorphism( v ), y );;
c := DgTensorProduct( x, y );;
IsIdenticalObj( CapCategory( c ), T ) and IsWellDefinedForMorphisms( c );
#! true
PreCompose( l, r ) = c and PreCompose( r, l ) = -c and not IsZeroForMorphisms( c );
#! true
D := DifferentialOfMorphism;;
D( c ) = DgTensorProduct( D( x ), y ) - DgTensorProduct( x, D( y ) );
#! true
basis := BasisOfExternalHom( a, a );;
Length( basis ) = 9 and NonZeroDegreesOfMorphism( basis[1] ) = [ 0, 1 ];
#! true
CoefficientsOfMorphism( r );
#! [ 0, 1, 0, 0, -1, 0, 0, 0, 0 ]
f := IdentityMorphism( a ) + 2*l - r + c;;
LinearCombinationOfMorphisms( T, a, CoefficientsOfMorphism( f ), basis, a ) = f;
#! true
HomogeneousComponentOfMorphism( f, 1 ) = 2*l - r and IsZeroForMorphisms( D( D( f ) ) );
#! true
swap := DgTensorSwap( T );;
ApplyFunctor( swap, c ) = -DgTensorProduct( y, x ) and RespectsDgStructureOnMorphism( swap, f );
#! true
ApplyFunctor( DgTensorSwap( RangeOfFunctor( swap ) ), ApplyFunctor( swap, f ) ) = f;
#! true
maps := [ l, r, c, f, ZeroMorphism( a, a ) ];;
ForAll( maps, p -> ForAll( maps, q -> D( PreCompose( p, q ) ) =
    PreCompose( D( p ), q ) + PreCompose( GradingInvolution( p ), D( q ) ) ) );
#! true
ForAll( maps, p -> ForAll( maps, q -> ApplyFunctor( swap, PreCompose( p, q ) ) =
    PreCompose( ApplyFunctor( swap, p ), ApplyFunctor( swap, q ) ) ) );
#! true
PreCompose( PreCompose( f, r ), l ) = PreCompose( f, PreCompose( r, l ) );
#! true
#! @EndExample
