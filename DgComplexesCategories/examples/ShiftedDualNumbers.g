# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A positive mixed degree with arbitrarily long strings
#! Shifting the regular module places all mixed maps in degree three.
#! A vertex weight cancels this shift in the Hochschild degree.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
k := HomalgFieldOfRationals( );;
F := k[ PathCategory( FinQuiver( "q(p)[x:p->p]" ) ) ];;
A := F / [ PreCompose( F.x, F.x ) ];;
P := AdditiveClosure( A );;
p := A.p / P;;
dg := DgCochainComplexCategory( P );;
T := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( p ) ], 3 );;
C := DgTiltingCategoryOrFail( [ p ], [ AsCochainComplex( T ) ] );;
V := SetOfObjectsOfCategory( C );;
List( BasisOfExternalHom( V[1], V[2] ), DegreeOfHomogeneousMorphismOrFail );
#! [ 3, 3 ]
DgTiltingComparisonAtOrFail( C, 1, 1 ) = fail;
#! true
phi := DgTiltingComparisonAtOrFail( C, 2, 1 );;
IsIsomorphism( phi ) and Length( BasisOfExternalHom( CategoryOfRowsObject( CapCategory( phi ), 1 ), Source( phi ) ) ) = 1;
#! true
#! @EndExample
