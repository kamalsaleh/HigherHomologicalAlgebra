# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "StableCategories", false );;
gap> START_TEST( "StableKrullSchmidtExample.tst" );
gap> ReadPackage( "StableCategories", "examples/StableKrullSchmidt.g" );
true
gap> IsList( dec ) and List( dec, Length ) = [ 3, 3 ];
true
gap> ForAll( Concatenation( dec ), IsWellDefined );
true
gap> ForAll( projectors, IsPrimitiveIdempotentMorphism );
true
gap> IsCongruentForMorphisms( S, Sum( projectors ), IdentityMorphism( S, V ) );
true
gap> ForAll( summands, IsIndecomposableObject );
true
gap> STOP_TEST( "StableKrullSchmidtExample.tst", 1 );
