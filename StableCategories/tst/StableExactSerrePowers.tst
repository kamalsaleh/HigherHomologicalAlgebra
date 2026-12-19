# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableExactSerrePowers" );
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> Y := YonedaEmbedding( A );; z := ApplyFunctor( Y, A.x );;
gap> M := CokernelObject( C, z );; N := CokernelObject( C, PreCompose( z, z ) );;
gap> P := Source( z );;
gap> S := StableCategoryOfFrobeniusCategory( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
gap> XX := M / S;; YY := N / S;;
gap> weak := SerrePowerIsomorphismOrFail( XX, 1, 0 );;
gap> IsIsomorphism( weak[1](XX) );
true
gap> ExactSerrePowerIsomorphismOrFail( XX, 1, 0 );
fail
gap> iso := ExactSerrePowerIsomorphismOrFail( XX, 1, 1 );;
gap> IsCongruentForMorphisms( PreCompose( RightSerreShiftComparison( S )( XX ),
> ShiftOfMorphism( iso[1](XX) ) ), -iso[1]( ShiftOfObject( XX ) ) );
true
gap> ForAll( [ [ 2, 0 ], [ 1, -1 ] ], pq -> ExactSerrePowerIsomorphismOrFail( XX, pq[1], pq[2] ) <> fail );
true
gap> STOP_TEST( "StableExactSerrePowers", 1 );
