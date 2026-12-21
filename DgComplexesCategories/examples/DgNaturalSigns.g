# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Two odd degrees in the naturality square
#! The functor sends the degree-one arrow to the loop. Opposite component signs make the family natural.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
v := DgGenerator( S, "V" );;
x := DgGenerator( S, "x" );;
P := FaithfulDgRealizationFromGeneratorsAndRelations( [ "P", "Q" ],
    [ [ "a", [ 1, 2 ], 1 ] ], [] );;
F := DgFunctorObject( DgFunctorByImages( P, S, [ v, v ], [ x ] ) );;
IsIdenticalObj( CapCategory( F ), DgFunctorCategory( P, S ) );
#! true
DgNaturalTransformationOrFail( F, F, 1, [ x, x ] ) = fail;
#! true
t := DgNaturalTransformation( F, F, 1, [ x, -1*x ] );;
2*t - t = t;
#! true
IsWellDefinedForMorphisms( Differential( t ) );
#! true
tt := PreCompose( t, t );;
tt[1] = PreCompose( x, x ) and tt[2] = tt[1];
#! true
Differential( tt ) = PreCompose( Differential( t ), t ) - PreCompose( t, Differential( t ) );
#! true
Length( BasisOfHomogeneousDgMorphisms( F, F, 1 ) ) = 1;
#! true
HomStructure( F, F, HomStructure( t ) ) = t;
#! true
#! @EndExample
