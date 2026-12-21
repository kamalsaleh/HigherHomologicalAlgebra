# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section A cubic algebra with and without differential
#! The one object has endomorphism algebra $A=\mathbb Q[x]/(x^3)$.
#! A triple lists coefficients in the basis $1,x,x^2$.
#! Build the graded category first. The DG version adds $D(x)=x^2$.
#! Neither construction uses complexes or vector space categories.
#! @BeginExample
LoadPackage( "DgCategories", false );
#! true
B := CubicGradedCategory( false );;
IsAbCategory( B ) and CanCompute( B, "GradingInvolution" ) and not CanCompute( B, "DifferentialOfMorphism" );
#! true
A := CubicGradedCategory( true );;
IsDgCategory( A ) and IsZGradedCategory( A ) and IsAbCategory( A );
#! true
MissingOperationsForConstructivenessOfCategory( A, "IsDgCategory" );
#! [  ]
v := ObjectConstructor( A, 1 );;
e := IdentityMorphism( v );;
x := MorphismConstructor( A, v, [ 0, 1, 0 ], v );;
xx := PreCompose( x, x );;
z := PreCompose( x, xx );;
IsZeroForMorphisms( z ) and IsHomogeneousMorphism( z ) and DegreeOfHomogeneousMorphismOrFail( z ) = fail;
#! true
NonZeroDegreesOfMorphism( A, e + x );
#! [ 0, 1 ]
IsClosedDgMorphism( e ) and not IsClosedDgMorphism( x ) and IsClosedDgMorphism( xx );
#! true
DifferentialOfMorphism( A, x ) = xx and not IsZeroForMorphisms( xx );
#! true
GradingInvolution( e + x + xx ) = e - x + xx;
#! true
HomogeneousComponentOfMorphism( A, e + x, -1 ) = z;
#! true
maps := [ z, e, x, xx, e + x, x - xx ];;
ForAll( maps, f -> GradingInvolution( GradingInvolution( f ) ) = f and IsClosedDgMorphism( DifferentialOfMorphism( f ) ) );
#! true
ForAll( maps, f -> ForAll( maps, g ->
    DifferentialOfMorphism( PreCompose( f, g ) ) =
    PreCompose( DifferentialOfMorphism( f ), g ) + PreCompose( GradingInvolution( f ), DifferentialOfMorphism( g ) ) ) );
#! true
ForAll( maps, f -> SumOfMorphisms( A, v, List( DegreeHullOfMorphism( f ),
    n -> HomogeneousComponentOfMorphism( f, n ) ), v ) = f );
#! true
ForAll( maps, f -> ForAll( [ -1 .. 3 ], n ->
    DifferentialOfMorphism( HomogeneousComponentOfMorphism( f, n ) ) =
    HomogeneousComponentOfMorphism( DifferentialOfMorphism( f ), n + 1 ) ) );
#! true
ForAll( maps, f -> GradingInvolution( DifferentialOfMorphism( f ) ) = -DifferentialOfMorphism( GradingInvolution( f ) ) );
#! true
Ao := Opposite( A );;
HasIsDgCategory( Ao ) and IsDgCategory( Ao );
#! false
IsZGradedCategory( Ao ) and not CanCompute( Ao, "DifferentialOfMorphism" );
#! true
HomogeneousComponentOfMorphism( Opposite( e + x ), 1 ) = Opposite( x );
#! true
#! @EndExample
