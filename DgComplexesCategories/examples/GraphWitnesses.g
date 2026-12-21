# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Covering a missing vertex by a homotopy equivalence
#! A second copy of the stalk gives a different vertex with the same
#! isomorphism class. The inclusion needs an essential surjectivity witness.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := CategoryOfRowsObject( V, 1 );;
s := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( u ) ], 0 );;
C := DgTiltingCategoryOrFail( [ u ], [ s, s ] );;
pair := DgTiltingEmbeddings( C );;
A := SourceOfFunctor( pair[1] );; B := SourceOfFunctor( pair[2] );;
objs := SetOfObjectsOfCategory( B );; x := objs[1];; y := objs[2];;
F := DgFullEmbeddingByBasisOrFail( A, B, [ x ] );;
DgHochschildTransportAtOrFail( F, 1, 0 ) = fail;
#! true
a := BasisOfExternalHom( x, y )[1];; b := BasisOfExternalHom( y, x )[1];;
w := [ a, b, ZeroMorphism( x, x ), ZeroMorphism( y, y ) ];;
IsDgQuasiEquivalenceWithWitnesses( F, [ w ] );
#! true
IsDgQuasiEquivalenceWithWitnesses( F, [ [ a, 2*b, w[3], w[4] ] ] );
#! false
phi := DgHochschildTransportAtOrFail( F, 1, 0, [ w ] );;
PreCompose( phi, DgHochschildRestrictionAtOrFail( F, 1, 0 ) ) = IdentityMorphism( Source( phi ) );
#! true
z := DgHochschildRepresentativesOrFail( A, 1, 0 )[1];;
image := DgHochschildTransportCocycleOrFail( F, 1, 0, z, [ w ] );;
DgHochschildClassOrFail( B, 1, 0, image[1] ) = PreCompose( DgHochschildClassOrFail( A, 1, 0, z ), phi );
#! true
#! @EndExample
