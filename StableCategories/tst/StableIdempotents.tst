# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, U, M, P, S, l, block, w, defect, split, d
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
>       IsPrimitiveIdempotent( w ) ];
[ false, true, true ]
gap> split := SplittingOfIdempotent( w );;
gap> IsCongruentForMorphisms( S, PreCompose( split.projection, split.inclusion ), w )
>     and IsCongruentForMorphisms( S, PreCompose( split.inclusion, split.projection ),
>         IdentityMorphism( split.summand ) );
true
gap> d := KrullSchmidtDecomposition( Source( w ) );;
gap> HasKrullSchmidtDecompositionFromAmbientCategory( Source( w ) );
false
gap> [ Length( d.summands ), VerifyPrimitiveIdempotents( Source( w ), d.idempotents ) ];
[ 2, true ]

# Request the ambient route explicitly even though stable coordinates exist.
gap> d := KrullSchmidtDecompositionFromAmbientCategory( Source( w ) );;
gap> [ Length( d.summands ), VerifyPrimitiveIdempotents( Source( w ), d.idempotents ) ];
[ 2, true ]
gap> IndecomposableSummands( P / S );
[ ]
gap> STOP_TEST( "StableIdempotents.tst", 1 );
