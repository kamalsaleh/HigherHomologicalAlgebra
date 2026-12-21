# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Mixed boundaries and a constructive primitive
#! In the disk the identity and the degree-one arrow are boundaries.
#! Their sum needs two different lifting problems in the ground category.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
T := TotalDgCategory( dg );;
MissingOperationsForConstructivenessOfCategory( T, "IsEquippedWithDgHomomorphismStructure" );
#! [  ]
IsEquippedWithDgHomomorphismStructure( T ) and IsIdenticalObj( GroundCategoryOfDgHomomorphismStructure( T ), V );
#! true
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
a := ObjectConstructor( T, disk );;
e := IdentityMorphism( a );;
b := TotalDgMorphism( a, [ DgCochainComplexMorphism( disk, disk, 1, [ u ], 0 ) ], a );;
f := e + b;;
eta := HomStructure( f );;
H := HomStructure( a, a );;
Range( eta ) = H and HomStructure( a, a, eta ) = f;
#! true
HomStructure( f, e - b ) = HomStructure( e, e ) + HomStructure( b, e ) - HomStructure( f, b );
#! true
HomStructure( a, a, PreCompose( HomStructure( e ), HomStructure( f, e - b ) ) ) = e;
#! true
IsExactDgMorphism( T, f ) and IsClosedDgMorphism( f );
#! true
h := WitnessForExactnessOfDgMorphismOrFail( T, f );;
NonZeroDegreesOfMorphism( h );
#! [ -1, 0 ]
Differential( h ) = f and IsWellDefinedForMorphisms( h );
#! true
ForAll( [ -1, 0 ], n -> PreCompose( DgHomCoordinateAt( HomStructure( h ), n ), DgHomDifferentialAt( H, n ) ) = DgHomCoordinateAt( eta, n+1 ) );
#! true
not IsExactDgMorphism( h ) and WitnessForExactnessOfDgMorphismOrFail( h ) = fail;
#! true
DgHomCohomologyClassAtOrFail( h, -1 ) = fail;
#! true
ForAll( [ 0, 1 ], n -> IsZeroForMorphisms( DgHomCohomologyClassAtOrFail( f, n ) ) );
#! true
z := ZeroMorphism( a, a );;
IsExactDgMorphism( z ) and WitnessForExactnessOfDgMorphismOrFail( z ) = z;
#! true
HomStructure( a, a, HomStructure( z ) ) = z and IsZeroForMorphisms( HomStructure( z, f ) );
#! true
#! @EndExample
