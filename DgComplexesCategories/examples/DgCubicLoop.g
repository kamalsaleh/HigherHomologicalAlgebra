# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A loop with nonzero differential
#! The degree-one generator satisfies $D(x)=x^2$ and $x^3=0$. The differential from degree one to degree two is invertible.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
v := DgGenerator( S, "V" );;
x := DgGenerator( S, "x" );;
xx := PreCompose( x, x );;
Differential( x ) = xx and not IsZeroForMorphisms( xx[0] );
#! true
IsExactDgComplexMorphism( xx ) and IsClosedDgComplexMorphism( xx );
#! true
f := DgRealizationOnHom( v, v );;
IsWellDefinedForMorphisms( f ) and IsFaithfulDgRealization( S );
#! true
IsIsomorphism( Source( f )^1 );
#! true
List( [0..3], i -> Length( BasisOfHomogeneousDgMorphisms( v, v, i ) ) ) = [ 1, 1, 1, 0 ];
#! true
#! @EndExample
