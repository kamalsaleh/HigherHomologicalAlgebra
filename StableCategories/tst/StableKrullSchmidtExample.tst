# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "StableCategories", false );;
gap> START_TEST( "StableKrullSchmidtExample.tst" );
gap> ReadPackage( "StableCategories", "examples/StableKrullSchmidt.g" );
true
gap> ForAll( Concatenation( dec.embeddings, dec.projections ), IsWellDefined );
true
gap> ForAll( ids, i -> IsCongruentForMorphisms( S, dec.idempotents[i],
>     PreCompose( S, dec.projections[i], dec.embeddings[i] ) ) );
true
gap> STOP_TEST( "StableKrullSchmidtExample.tst", 1 );
