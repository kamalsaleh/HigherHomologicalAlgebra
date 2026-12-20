# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "KrullSchmidtExample.tst" );
gap> ReadPackage( "HomotopyCategories", "examples/KrullSchmidt.g" );
true
gap> IsList( dec ) and List( dec, Length ) = [ 3, 3 ];
true
gap> ForAll( Concatenation( dec ), IsWellDefined );
true
gap> ForAll( projectors, f -> IsPrimitiveIdempotentMorphismOrFail( f ) = true );
true
gap> IsCongruentForMorphisms( K, Sum( projectors ), IdentityMorphism( K, M ) );
true
gap> ForAll( summands, x -> IsIndecomposableObjectOrFail( x ) = true );
true
gap> STOP_TEST( "KrullSchmidtExample.tst", 1 );
