# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Equal dimensions do not suffice
#! The zero action on the odd generator preserves the relations but
#! loses the degree-one class. The generator is closed and nonexact.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
C := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "V" ],
    [ [ "x", [1,1], 1 ] ], [ [ "d", "x", [] ], [ "zero", [ [ 1, [ "x", "x" ] ] ] ] ] ) );;
v := DgGenerator( C, "V" );;
F := DgFunctorByImages( C, C, [ v ], [ ZeroMorphism( v, v ) ] );;
IsDgFunctor( F ) and not IsDgQuasiEquivalenceWithWitnesses( F, [] );
#! true
DgH0ProjectionFunctorOrFail( C ) = fail;
#! true
DgHochschildTransportAtOrFail( F, 2, 0 ) = fail;
#! true
IsDgQuasiEquivalenceWithWitnesses( IdentityFunctor( C ), [] );
#! true
DgHochschildTransportAtOrFail( IdentityFunctor( C ), 2, 0 ) = fail;
#! true
#! @EndExample
