# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Mixed degrees and cancellation on a disk
#! The degree-one map squares to zero. The two cross terms cancel
#! in the product of the identity plus and minus this map.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
disk := DgCochainComplex( dg, [ u ], 0 );;
T := TotalDgCategory( dg );;
x := ObjectConstructor( T, disk );;
e := IdentityMorphism( x );;
a := DgCochainComplexMorphism( disk, disk, 1, [ u ], 0 );;
b := TotalDgMorphism( x, [ a ], x );;
f := e + b;;
g := e - b;;
NonZeroDegreesOfMorphism( f );
#! [ 0, 1 ]
f = b + e and f = TotalDgMorphism( x, [ a, IdentityMorphism( disk ) ], x );
#! true
IsWellDefinedForMorphisms( f ) and not IsHomogeneousMorphism( f );
#! true
fg := PreCompose( f, g );;
DegreeHullOfMorphism( fg );
#! [ 0, 1, 2 ]
NonZeroDegreesOfMorphism( fg );
#! [ 0 ]
fg = e and IsCongruentForMorphisms( fg, e );
#! true
HomogeneousComponentOfMorphism( f, 1 ) = b and HomogeneousComponentsOfMorphism( f )[1] = a;
#! true
DegreeOfHomogeneousMorphismOrFail( b );
#! 1
DegreeOfHomogeneousMorphismOrFail( f ) = fail;
#! true
z := TotalDgMorphism( x, [ a, -a ], x );;
z = ZeroMorphism( x, x ) and IsZeroForMorphisms( z ) and IsHomogeneousMorphism( z );
#! true
DegreeOfHomogeneousMorphismOrFail( z ) = fail and NonZeroDegreesOfMorphism( z ) = [ ];
#! true
PreCompose( z, f ) = z and PreCompose( f, z ) = z;
#! true
HomogeneousComponentOfMorphism( f, -10000 ) = z;
#! true
MorphismConstructor( T, x, MorphismDatum( f ), x ) = f;
#! true
IsLinearCategoryOverCommutativeRing( T ) and 2 * f = f + f;
#! true
sparse := MorphismConstructor( T, x, Pair( [ -10000, 0, 10000 ], HomogeneousComponentsOfMorphism( e ) ), x );;
NonZeroDegreesOfMorphism( sparse ) = [ 0 ] and sparse = e;
#! true
DegreeHullOfMorphism( PreCompose( sparse, sparse ) );
#! [ -20000, -10000, 0, 10000, 20000 ]
PreCompose( sparse, sparse ) = e and IsWellDefinedForMorphisms( sparse );
#! true
#! @EndExample
