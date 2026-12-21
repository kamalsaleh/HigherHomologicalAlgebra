# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section Functor and naturality equations
#! The identity is a strict DG functor. The grading involution is an
#! ordinary functor that fails the differential test over the rationals.
#! @BeginExample
LoadPackage( "DgCategories", false );
#! true
A := CubicGradedCategory( true );;
v := ObjectConstructor( A, 1 );;
e := IdentityMorphism( v );;
x := MorphismConstructor( A, v, [ 0, 1, 0 ], v );;
F := IdentityFunctor( A );;
IsDgFunctor( F ) and IsDgFunctor( PreCompose( F, F ) );
#! true
RespectsDgStructureOnMorphism( F, e + x );
#! true
G := CapFunctor( "Parity", A, A );;
AddObjectFunction( G, IdFunc );;
AddMorphismFunction( G, { u, f, w } -> GradingInvolution( f ) );;
not RespectsDgStructureOnMorphism( G, e + x ) and not HasIsDgFunctor( G );
#! true
IsDgNaturalOnMorphism( F, F, e + x, e, e );
#! true
IsDgNaturalOnMorphism( F, F, e + x, e + x, e + x );
#! false
#! @EndExample
