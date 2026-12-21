# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section CAP operations on a total DG category
#! A contracting homotopy detects the sign even when the degree is negative.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
T := TotalDgCategory( dg );;
IsDgCategory( T ) and IsZGradedCategory( T ) and IsAbCategory( T );
#! true
MissingOperationsForConstructivenessOfCategory( T, "IsDgCategory" );
#! [  ]
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
a := ObjectConstructor( T, disk );;
e := IdentityMorphism( a );;
h := TotalDgMorphism( a, [ DgCochainComplexMorphism( disk, disk, -1, [ u ], 1 ) ], a );;
f := e + h;;
NonZeroDegreesOfMorphism( T, f );
#! [ -1, 0 ]
DegreeOfHomogeneousMorphismOrFail( h ) = -1 and not IsHomogeneousMorphism( f );
#! true
HomogeneousComponentOfMorphism( T, f, -1 ) = h and HomogeneousComponentOfMorphism( f, 0 ) = e;
#! true
DifferentialOfMorphism( T, h ) = e and DifferentialOfMorphism( f ) = Differential( f );
#! true
NonZeroDegreesOfMorphism( DifferentialOfMorphism( f ) ) = [ 0 ] and GradingInvolution( h ) = -h;
#! true
IsClosedDgMorphism( T, e ) and not IsClosedDgMorphism( f );
#! true
GradingInvolution( T, f ) = e - h and DifferentialOfMorphism( GradingInvolution( f ) ) = -e;
#! true
DifferentialOfMorphism( PreCompose( f, f ) ) = PreCompose( Differential( f ), f ) + PreCompose( GradingInvolution( f ), Differential( f ) );
#! true
IsZeroForMorphisms( DifferentialOfMorphism( PreCompose( h, h ) ) ) and PreCompose( h, Differential( h ) ) = h;
#! true
#! @EndExample
