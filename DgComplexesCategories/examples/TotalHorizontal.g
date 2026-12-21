# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The sign in horizontal composition
#! An odd transformation from a point selects the arrow a. The second
#! transformation has opposite odd components at the two ends of a.
#! The two orders of whiskering give opposite nonzero squares.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
P := FaithfulDgRealizationFromGeneratorsAndRelations( [ "P" ], [], [] );;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y" ], [ [ "a", [ 1, 2 ], 1 ] ], [] );;
T := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], [ [ "x", [ 1, 1 ], 1 ] ],
    [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ], [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ] );;
a := DgGenerator( S, "a" );;
x := DgGenerator( T, "x" );;
v := Source( x );;
point := y -> TotalDgFunctor( DgFunctorByImages( P, S, [ y ], [] ) );;
F := point( Source( a ) );;
G := point( Range( a ) );;
H := TotalDgFunctor( DgFunctorByImages( S, T, [ v, v ], [ x ] ) );;
p := ObjectConstructor( TotalDgCategory( P ), DgGenerator( P, "P" ) );;
u := ApplyFunctor( F, p );;
w := ApplyFunctor( G, p );;
b := TotalDgMorphism( u, [ a ], w );;
y := ApplyFunctor( H, b );;
eta := TotalDgNaturalTransformationOrFail( F, G, [ b ] );;
TotalDgNaturalTransformationOrFail( H, H, [ y, y ] ) = fail;
#! true
theta := TotalDgNaturalTransformationOrFail( H, H, [ y, -y ] );;
IsDgNaturalOnMorphism( H, H, b, y, -y ) and not IsDgNaturalOnMorphism( H, H, b, y, y );
#! true
c := HorizontalPreCompose( eta, theta );;
r := DgComponentAt( c, p );;
r = -PreCompose( y, y ) and not IsZeroForMorphisms( r );
#! true
r = -PreCompose( DgComponentAt( theta, u ), ApplyFunctor( H, DgComponentAt( eta, p ) ) );
#! true
Differential( c ) = HorizontalPreCompose( Differential( eta ), theta ) - HorizontalPreCompose( eta, Differential( theta ) );
#! true
#! @EndExample
