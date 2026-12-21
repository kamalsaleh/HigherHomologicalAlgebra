# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Projecting a tilted block with boundaries
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := CategoryOfRowsObject( V, 1 );;
disk := DgCochainComplex( dg, [ IdentityMorphism( u ) ], -1 );;
s := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( u ) ], 0 );;
T := AsDgCochainComplex( DirectSum( List( [ s, disk ], AsCochainComplex ) ) );;
C := DgTiltingCategoryOrFail( T );;
D := SourceOfFunctor( DgTiltingEmbeddings( C )[2] );;
F := DgH0ProjectionFunctorOrFail( D );;
t := SetOfObjectsOfCategory( D )[1];;
v := ApplyFunctor( F, t );;
Length( BasisOfExternalHom( v, v ) ) = 1 and IsDgQuasiEquivalenceWithWitnesses( F, [] );
#! true
h := Last( BasisOfExternalHom( t, t ) );; b := DifferentialOfMorphism( h );;
not IsZeroForMorphisms( b ) and IsZeroForMorphisms( ApplyFunctor( F, b ) );
#! true
DgHochschildRestrictionOrFail( F, 2 ) = fail;
#! true
IsIsomorphism( DgHochschildTransportAtOrFail( F, 2, 0 ) );
#! true
IsIsomorphism( DgOrdinaryTiltingComparisonAtOrFail( C, 2, 0 ) );
#! true
#! @EndExample
