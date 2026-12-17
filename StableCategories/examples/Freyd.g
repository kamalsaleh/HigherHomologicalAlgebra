# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk FreydPresentation
#! @BeginExample
LoadPackage( "FunctorCategories" );;
LoadPackage( "StableCategories" );;
LoadPackage( "FreydCategoriesForCAP" );;
V := MatrixCategory( HomalgFieldOfRationals( ) );;
U := 1 / V;;
id := IdentityMorphism( U );;
z := ZeroMorphism( U, U );;
a := MorphismBetweenDirectSums( [ [ id, z ], [ z, z ] ] );;
D := FreydCategory( V );;
A := FreydCategoryObject( a );;
B := FreydCategoryObject( z );;
[ IsIdenticalObj( CapCategory( A ), D ), IsZeroForObjects( A ) ];
#! [ true, false ]
#! @EndExample
#! @EndChunk

#! @BeginChunk FreydClassicalMaps
#! @BeginExample
pi2 := ProjectionInFactorOfDirectSum( [ U, U ], 2 );;
in2 := InjectionOfCofactorOfDirectSum( [ U, U ], 2 );;
alpha := FreydCategoryMorphism( A, pi2, B );;
beta := FreydCategoryMorphism( B, in2, A );;
[ IsWellDefined( alpha ), IsWellDefined( beta ), IsZeroForMorphisms( alpha ) ];
#! [ true, true, false ]
eq := IsCongruentForMorphisms;;
[ eq( PreCompose( alpha, beta ), IdentityMorphism( A ) ),
  eq( PreCompose( beta, alpha ), IdentityMorphism( B ) ) ];
#! [ true, true ]
#! @EndExample
#! @EndChunk
