# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Restriction under a change of basis
#! A shear mixes two arrows. Restriction must transform both inputs
#! and outputs of each cochain. A rank-deficient substitution fails.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
A := TotalDgCategory( FaithfulDgRealizationFromGeneratorsAndRelations( [ "P", "Q" ],
    [ [ "a", [1,2], 0 ], [ "b", [1,2], 0 ] ], [ [ "d", "a", [] ], [ "d", "b", [] ] ] ) );;
a := DgGenerator( A, "a" );; b := DgGenerator( A, "b" );;
objects := [ Source( a ), Range( a ) ];;
F := DgFunctorByImages( A, A, objects, [ a+b, b ] );;
G := DgFunctorByImages( A, A, objects, [ a-b, b ] );;
bad := DgFunctorByImages( A, A, objects, [ b, b ] );;
DgHochschildRestrictionOrFail( bad, 1 ) = fail;
#! true
r := DgHochschildRestrictionOrFail( F, 1 );;
s := DgHochschildRestrictionOrFail( G, 1 );;
IsWellDefinedForMorphisms( r ) and PreCompose( r, s ) = IdentityMorphism( Source( r ) );
#! true
m := DgHochschildRestrictionAtOrFail( F, 1, 1 );;
IsIsomorphism( m ) and m <> IdentityMorphism( Source( m ) );
#! true
PreCompose( m, DgHochschildRestrictionAtOrFail( G, 1, 1 ) ) = IdentityMorphism( Source( m ) );
#! true
#! @EndExample
