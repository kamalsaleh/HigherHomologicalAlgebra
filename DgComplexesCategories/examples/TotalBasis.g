# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The external Hom basis remembers all degrees
#! On a disk, the four matrix units span the full endomorphism space.
#! The two diagonal projections are not cycles individually.
#! Their sum is the identity, which is itself a boundary.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
T := TotalDgCategory( DgCochainComplexCategory( V ) );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( UnderlyingCategory( T ), [ u ], 0 );;
a := ObjectConstructor( T, disk );;
B := BasisOfExternalHom( a, a );;
List( B, DegreeOfHomogeneousMorphismOrFail );
#! [ -1, 0, 0, 1 ]
List( B, IsClosedDgMorphism );
#! [ false, false, false, true ]
e := IdentityMorphism( a );;
DifferentialOfMorphism( B[2] ) = -B[4] and DifferentialOfMorphism( B[3] ) = B[4];
#! true
B[2] + B[3] = e and DifferentialOfMorphism( B[1] ) = e;
#! true
IsExactDgMorphism( e ) and IsExactDgMorphism( B[4] );
#! true
ForAll( DegreeHullOfDgHom( a, a ), n -> IsZeroForObjects( DgHomCohomologyAt( a, a, n ) ) );
#! true
CoefficientsOfMorphism( e );
#! [ 0, 1, 1, 0 ]
CoefficientsOfMorphism( ZeroMorphism( a, a ) );
#! [ 0, 0, 0, 0 ]
List( B, CoefficientsOfMorphism ) = IdentityMat( 4 );
#! true
f := 2 * B[1] - B[3] + 3 * B[4];;
CoefficientsOfMorphism( f );
#! [ 2, 0, -1, 3 ]
ForAll( Concatenation( B, [ f, e, ZeroMorphism( a, a ) ] ), g ->
    LinearCombinationOfMorphisms( T, a, CoefficientsOfMorphism( g ), B, a ) = g );
#! true
ForAll( B, p -> ForAll( B, q ->
    Differential( PreCompose( p, q ) ) = PreCompose( Differential( p ), q ) +
        PreCompose( GradingInvolution( p ), Differential( q ) ) ) );
#! true
#! @EndExample
