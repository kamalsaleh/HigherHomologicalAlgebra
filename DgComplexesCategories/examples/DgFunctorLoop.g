# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Endofunctors of the dual numbers
#! Scaling a square-zero generator acts linearly. Sending it to the identity violates the relation.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ 1, 1 ], 0 ] ];;
rels := [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ], loops, rels );;
v := DgGenerator( S, "V" );;
x := DgGenerator( S, "x" );;
e := IdentityMorphism( v );;
F := DgFunctorByImages( S, S, [ v ], [ 2*x ] );;
ApplyFunctor( F, e + 3*x ) = e + 6*x;
#! true
DgFunctorByImagesOrFail( S, S, [ v ], [ e ] ) = fail;
#! true
G := DgFunctorByImages( S, S, [ v ], [ 0*x ] );;
ApplyFunctor( G, e + 3*x ) = e;
#! true
not IsIsomorphism( DgFunctorOnCohomology( G, v, v, 0 ) );
#! true
#! @EndExample
