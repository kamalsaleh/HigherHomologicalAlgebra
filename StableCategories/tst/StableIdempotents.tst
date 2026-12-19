# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, U, M, P, S, l, block, w, defect, split, d, T
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> START_TEST( "StableIdempotents.tst" );
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> U := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
gap> S := StableCategoryOfFrobeniusCategory( C,
>     MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;

# The defect 2 id_P is nonzero upstairs and zero in the quotient.
gap> l := [ M, P, M ];;
gap> block := j -> PreCompose( ProjectionInFactorOfDirectSum( C, l, j ),
>     InjectionOfCofactorOfDirectSum( C, l, j ) );;
gap> w := ( block( 1 ) + 2 * block( 2 ) ) / S;;
gap> defect := PreCompose( w, w ) - w;;
gap> [ IsZeroForMorphisms( UnderlyingCell( defect ) ), IsZeroForMorphisms( defect ),
>       IsPrimitiveIdempotentMorphism( w ) ];
[ false, true, true ]
gap> split := IdempotentSplitting( w );;
gap> IsCongruentForMorphisms( S, PreCompose( split[2], split[1] ), w )
>     and IsCongruentForMorphisms( S, PreCompose( split[1], split[2] ),
>         IdentityMorphism( Source( split[1] ) ) );
true
gap> d := KrullSchmidtDecompositionOfObject( S, Source( w ) );;
gap> HasKrullSchmidtDecompositionOfObject( UnderlyingCell( Source( w ) ) );
false
gap> [ Length( d[1] ), IsCompleteFamilyOfPrimitiveOrthogonalIdempotentsOrFail( Source( w ), ListN( d[2], d[1], { p, i } -> PreCompose( S, p, i ) ) ) ];
[ 2, true ]

# Request the ambient route explicitly even though stable coordinates exist.
gap> T := DirectSum( C, [ P, M, M ] ) / S;;
gap> d := KrullSchmidtDecompositionOfObject( T : UseAmbientDecomposition := true );;
gap> HasKrullSchmidtDecompositionOfObject( UnderlyingCell( T ) );
true
gap> [ Length( d[1] ), IsCompleteFamilyOfPrimitiveOrthogonalIdempotentsOrFail( T, ListN( d[2], d[1], { p, i } -> PreCompose( S, p, i ) ) ) ];
[ 2, true ]
gap> IndecomposableSummandsOfObject( P / S );
[ ]
gap> STOP_TEST( "StableIdempotents.tst", 1 );
