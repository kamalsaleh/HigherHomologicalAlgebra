# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Adjoining a contraction
#! The identity of a disk becomes exact after adjoining a contraction. A redundant scalar multiple leaves the dimensions unchanged.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
IsIdenticalObj( RangeCategoryOfHomomorphismStructure( dg ), dg );
#! true
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
S := GeneratedDgSubcategory( [ disk ], [] );;
s := SetOfObjects( S )[1];;
e := IdentityMorphism( s );;
IsWellDefinedForMorphisms( e );
#! true
not IsExactDgComplexMorphism( e );
#! true
IsExactDgComplexMorphism( UnderlyingCell( e ) );
#! true
u1 := WitnessForExactnessOfDgComplexMorphism( UnderlyingCell( e ) );;
T := GeneratedDgSubcategory( [ disk ], [ u1, 2 * u1 ] );;
x := SetOfObjects( T )[1];;
w := GeneratingDgMorphisms( T )[1];;
Differential( w ) = IdentityMorphism( x );
#! true
2 * w - w = w;
#! true
List( [ -1 .. 1 ], n -> Length( BasisOfHomogeneousDgMorphisms( x, x, n ) ) ) = [ 1, 1, 0 ];
#! true
IsExactDgComplexMorphism( IdentityMorphism( x ) );
#! true
#! @EndExample
