# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "KrullSchmidtExample.tst" );
gap> ReadPackage( "HomotopyCategories", "examples/KrullSchmidt.g" );
true
gap> ForAll( Concatenation( dec.embeddings, dec.projections ), IsWellDefined );
true
gap> ForAll( ids, i -> IsCongruentForMorphisms( K, dec.idempotents[i],
>     PreCompose( K, dec.projections[i], dec.embeddings[i] ) ) );
true
gap> STOP_TEST( "KrullSchmidtExample.tst", 1 );
