# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, U, M, P, S, Q, T, d, ids, entry
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> START_TEST( "StableDecomposition.tst" );
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> U := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
gap> S := StableCategoryOfFrobeniusCategory( C,
>     MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;

# Give the quotient only a membership test for the ideal of maps
# factoring through projectives. No basis of stable Hom is provided.
gap> Q := StableCategory( C, f -> IsZeroForMorphisms( S, f / S ) );;
gap> T := DirectSum( C, [ M, P, M ] ) / Q;;
gap> d := KrullSchmidtDecompositionOfObject( Q, T );;
gap> HasKrullSchmidtDecompositionFromAmbientCategory( T );
true
gap> [ Length( d[1] ), Length( PrimitiveIdempotentsOfIdentity( T ) ) ];
[ 2, 2 ]
gap> IndecomposableSummandsOfObject( P / Q );
[ ]
gap> IsIndecomposableObject( M / Q ) and not IsIndecomposableObject( P / Q );
true
gap> ids := [ 1 .. 2 ];;
gap> entry := { i, j } -> PreCompose( Q, d[1][i], d[2][j] );;
gap> ForAll( ids, i -> ForAll( ids, j ->
>     ( i = j and IsCongruentForMorphisms( Q, entry( i, j ), IdentityMorphism( Source( d[1][i] ) ) ) )
>     or ( i <> j and IsZeroForMorphisms( Q, entry( i, j ) ) ) ) );
true
gap> IsCongruentForMorphisms( Q, Sum( PrimitiveIdempotentsOfIdentity( T ) ), IdentityMorphism( T ) )
>     and ForAll( ids, i -> IsCongruentForMorphisms( Q, PrimitiveIdempotentsOfIdentity( T )[i],
>         PreCompose( Q, d[2][i], d[1][i] ) ) );
true
gap> STOP_TEST( "StableDecomposition.tst", 1 );
