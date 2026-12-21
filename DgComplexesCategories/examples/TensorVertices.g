# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Four objects in an enveloping category
#! A single odd arrow yields two paths around a square of object pairs.
#! They have opposite signs. The reverse Hom space vanishes.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
T := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y" ],
    [ [ "a", [ 1, 2 ], 1 ] ], [ [ "d", "a", [] ] ] ) );;
a := DgGenerator( T, "a" );;
x := Source( a );; y := Range( a );;
b := DgOpposite( a );;
Source( b ) = DgOpposite( y ) and Range( b ) = DgOpposite( x );
#! true
env := DgEnvelopingCategory( T );;
Length( SetOfObjectsOfCategory( env ) );
#! 4
p := DgTensorProduct( b, IdentityMorphism( x ) );;
q := DgTensorProduct( IdentityMorphism( DgOpposite( x ) ), a );;
r := DgTensorProduct( IdentityMorphism( DgOpposite( y ) ), a );;
s := DgTensorProduct( b, IdentityMorphism( y ) );;
f := DgTensorProduct( b, a );;
PreCompose( p, q ) = f and PreCompose( r, s ) = -f and not IsZeroForMorphisms( f );
#! true
IsClosedDgMorphism( f ) and DegreeOfHomogeneousMorphismOrFail( f ) = 2;
#! true
IsEmpty( BasisOfExternalHom( Range( f ), Source( f ) ) );
#! true
z := ZeroMorphism( Range( f ), Source( f ) );;
IsZeroForMorphisms( PreCompose( f, z ) ) and IsZeroForMorphisms( DifferentialOfMorphism( z ) );
#! true
F := DgOpposite( DgFunctorByImages( T, T, [ x, y ], [ 2*a ] ) );;
ApplyFunctor( F, b ) = 2*b and IsDgFunctor( F );
#! true
#! @EndExample
