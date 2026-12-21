# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Identifying vertices and acting on first cohomology
#! Map both vertices to the same object and the arrow to three times a degree-one loop. Postcompose by scaling the loop.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y" ],
    [ [ "a", [ 1, 2 ], 1 ] ], [ [ "d", "a", [] ] ] );;
T := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ],
    [ [ "x", [ 1, 1 ], 1 ] ],
    [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] );;
v := DgGenerator( T, "V" );;
x := DgGenerator( T, "x" );;
a := DgGenerator( S, "a" );;
F := DgFunctorByImages( S, T, [ v, v ], [ 3*x ] );;
ApplyFunctor( F, Source( a ) ) = v and ApplyFunctor( F, Range( a ) ) = v;
#! true
ApplyFunctor( F, a ) = 3*x;
#! true
alpha := DgFunctorOnCohomology( F, Source( a ), Range( a ), 1 );;
IsIsomorphism( alpha ) and not IsZeroForMorphisms( alpha );
#! true
G := DgFunctorByImages( T, T, [ v ], [ 2*x ] );;
ApplyFunctor( PreCompose( F, G ), a ) = 6*x;
#! true
beta := DgFunctorOnCohomology( G, v, v, 1 );;
PreCompose( alpha, beta ) = 2 * alpha;
#! true
#! @EndExample
