# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A componentwise boundary without a natural primitive
#! In the graded center of the cubic algebra the square of x is natural.
#! Its only possible degree-one primitive is excluded by odd naturality.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
T := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ],
    [ [ "x", [ 1, 1 ], 1 ] ], [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
    [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ] ) );;
v := DgGenerator( T, "V" );;
x := DgGenerator( T, "x" );;
e := IdentityMorphism( v );;
I := IdentityFunctor( T );;
A := DgFunctorObject( I );;
z := Differential( x );;
TotalDgNaturalTransformationOrFail( I, I, [ x ] ) = fail;
#! true
TotalDgNaturalTransformationOrFail( I, I, [ ] ) = fail;
#! true
t := TotalDgNaturalTransformationOrFail( I, I, [ e + z ] );;
NonZeroDegreesOfMorphism( t );
#! [ 0, 2 ]
DgComponentAt( t, v ) = e + z and IsWellDefinedForMorphisms( t );
#! true
b := HomogeneousComponentOfMorphism( t, 2 );;
IsExactDgMorphism( DgComponentAt( b, v ) ) and not IsExactDgMorphism( b );
#! true
WitnessForExactnessOfDgMorphismOrFail( b ) = fail and not IsZeroForMorphisms( DgHomCohomologyClassAtOrFail( b, 2 ) );
#! true
B := BasisOfExternalHom( A, A );;
List( B, DegreeOfHomogeneousMorphismOrFail );
#! [ 0, 2 ]
LinearCombinationOfMorphisms( CapCategory( A ), A, CoefficientsOfMorphism( t ), B, A ) = t;
#! true
VerticalPreCompose( t, t ) = PreCompose( t, t ) and DgComponentAt( PreCompose( t, t ), v ) = e + 2*z;
#! true
i := IdentityMorphism( A );;
n := AsCapNaturalTransformation( i );;
ApplyNaturalTransformation( VerticalPreCompose( n, n ), v ) = DgComponentAt( PreCompose( i, i ), v );
#! true
ApplyNaturalTransformation( AsCapNaturalTransformation( ZeroMorphism( A, A ) ), v ) = ZeroMorphism( v, v );
#! true
#! @EndExample
