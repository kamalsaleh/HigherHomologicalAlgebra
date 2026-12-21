# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Why the ordinary opposite fails with the unchanged differential
#! On a disk take the backward homotopy h and the forward map a.
#! The unsigned reversed product has differential minus a, whereas
#! the Leibniz rule in the opposite requires plus a.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
T := TotalDgCategory( DgCochainComplexCategory( V ) );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( UnderlyingCategory( T ), [ u ], 0 );;
v := ObjectConstructor( T, disk );;
B := BasisOfExternalHom( v, v );;
h := B[1];; a := B[4];;
D := DifferentialOfMorphism;;
D( h ) = IdentityMorphism( v ) and IsClosedDgMorphism( a );
#! true
D( PreCompose( a, h ) ) = -a and -a <> a;
#! true
p := DgOpposite( h );; q := DgOpposite( a );;
PreCompose( p, q ) = -DgOpposite( PreCompose( a, h ) );
#! true
D( PreCompose( p, q ) ) = q and PreCompose( D( p ), q ) - PreCompose( p, D( q ) ) = q;
#! true
e := IdentityMorphism( DgOpposite( v ) );;
IsExactDgMorphism( e ) and D( WitnessForExactnessOfDgMorphismOrFail( e ) ) = e;
#! true
CoefficientsOfMorphism( p + q ) = CoefficientsOfMorphism( h + a );
#! true
env := DgEnvelopingCategory( T );;
w := DgTensorProduct( DgOpposite( v ), v );;
Length( BasisOfExternalHom( w, w ) );
#! 16
k := DgTensorProduct( p, IdentityMorphism( v ) );;
D( k ) = IdentityMorphism( w ) and DegreeOfHomogeneousMorphismOrFail( k ) = -1;
#! true
MissingOperationsForConstructivenessOfCategory( env, "IsDgCategory" );
#! [  ]
#! @EndExample
