# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Composing DG functors with CAP
#! The first functor identifies two vertices. The second scales the odd
#! loop. The induced Hom and cohomology maps use the intermediate images.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
S := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "X", "Y" ],
    [ [ "a", [ 1, 2 ], 1 ] ], [ [ "d", "a", [] ] ] ) );;
T := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ],
    [ [ "x", [ 1, 1 ], 1 ] ],
    [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] ) );;
a := DgGenerator( S, "a" );;
v := DgGenerator( T, "V" );;
x := DgGenerator( T, "x" );;
e := IdentityMorphism( v );;
F := DgFunctorByImages( S, T, [ v, v ], [ 3*x ] );;
G := DgFunctorByImages( T, T, [ v ], [ 2*x ] );;
FG := PreCompose( F, G );;
IsDgFunctor( FG ) and IsCapFunctor( FG ) and ApplyFunctor( FG, a ) = 6*x;
#! true
RespectsDgStructureOnMorphism( G, e + x ) and ApplyFunctor( G, e + x ) = e + 2*x;
#! true
DgFunctorOnHom( FG, Source( a ), Range( a ) ) =
    PreCompose( DgFunctorOnHom( F, Source( a ), Range( a ) ), DgFunctorOnHom( G, v, v ) );
#! true
DgFunctorOnCohomology( FG, Source( a ), Range( a ), 1 ) =
    PreCompose( DgFunctorOnCohomology( F, Source( a ), Range( a ), 1 ), DgFunctorOnCohomology( G, v, v, 1 ) );
#! true
IsIdenticalObj( CapCategory( DgFunctorObject( FG ) ), DgFunctorCategory( S, T ) );
#! true
IsWellDefinedForObjects( DgFunctorObject( PreCompose( IdentityFunctor( S ), FG ) ) );
#! true
DgFunctorByImagesOrFail( T, T, [ v ], [ x + e ] ) = fail;
#! true
K := DgFunctorByImages( T, T, [ v ], [ ZeroMorphism( v, v ) ] );;
ApplyFunctor( K, e + x ) = e;
#! true
L := PreCompose( UnderlyingHomogeneousDgFunctor( F ), UnderlyingHomogeneousDgFunctor( G ) );;
HasDgFunctorHomMaps( L ) and IsWellDefinedForObjects( DgFunctorObject( L ) );
#! true
#! @EndExample
