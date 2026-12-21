# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Scaling a chosen primitive
#! Check the signed differential, composition, identities and the induced map in degree zero. Invalid assignments return <C>fail</C>.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
names := [ "X", "Y", "Z" ];;
arrows := [ [ "a", [ "X", "Y" ], 0 ], [ "b", [ "Y", "Z" ], 0 ],
            [ "h", [ "X", "Z" ], -1 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ],
          [ "d", "h", [ [ 1, [ "a", "b" ] ] ] ] ];;
S := FaithfulDgRealizationFromGeneratorsAndRelations( names, arrows, rels );;
a := DgGenerator( S, "a" );;
b := DgGenerator( S, "b" );;
h := DgGenerator( S, "h" );;
objs := SetOfObjects( S );;
F := DgFunctorByImages( S, S, objs, [ 2*a, 3*b, 6*h ] );;
ApplyFunctor( F, h ) = 6*h;
#! true
ApplyFunctor( F, Differential( h ) ) = Differential( ApplyFunctor( F, h ) );
#! true
ApplyFunctor( F, PreCompose( a, b ) ) = PreCompose( ApplyFunctor( F, a ), ApplyFunctor( F, b ) );
#! true
ApplyFunctor( F, IdentityMorphism( objs[1] ) ) = IdentityMorphism( objs[1] );
#! true
f := DgFunctorOnHom( F, objs[1], objs[3] );;
IsWellDefinedForMorphisms( f ) and IsIsomorphism( f[-1] );
#! true
DgFunctorOnCohomology( F, objs[1], objs[2], 0 ) =
    2 * IdentityMorphism( CohomologyAt( Source( DgFunctorOnHom( F, objs[1], objs[2] ) ), 0 ) );
#! true
DgFunctorByImagesOrFail( S, S, objs, [ 2*a, 3*b, h ] ) = fail;
#! true
DgFunctorByImagesOrFail( S, S, objs, [ a, b, PreCompose( a, b ) ] ) = fail;
#! true
DgFunctorByImagesOrFail( S, S, objs, [ b, a, h ] ) = fail;
#! true
DgFunctorByImagesOrFail( S, S, objs, [ a, b ] ) = fail;
#! true
#! @EndExample
