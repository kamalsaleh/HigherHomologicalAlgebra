# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableSerreDuality" );
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FunctorCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> Y := YonedaEmbedding( A );; z := ApplyFunctor( Y, A.x );;
gap> M := CokernelObject( C, z );; N := CokernelObject( C, PreCompose( z, z ) );;
gap> P := Source( z );;
gap> S := StableCategoryOfFrobeniusCategory( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
gap> XX := M / S;; YY := N / S;;
gap> IsCategoryWithRightSerreDuality( S ) and IsCategoryWithLeftSerreDuality( S );
true
gap> iso := { x, y } -> ForAny( BasisOfExternalHom( x, y ), IsIsomorphism );;
gap> iso( RightSerreObject( XX ), ShiftOfObject( AuslanderReitenTranslateOrFail( XX ) ) );
true
gap> iso( LeftSerreObject( RightSerreObject( XX ) ), XX );
true
gap> IsZeroForObjects( RightSerreObject( P / S ) );
true
gap> T := DirectSum( [ XX, YY ] );;
gap> Length( BasisOfExternalHom( T, T ) );
4
gap> RankMat( List( [ 0 .. 3 ], i -> RightSerrePairing( T, T ){4*i+[1..4]} ) );
4
gap> RankMat( List( [ 0 .. 3 ], i -> LeftSerrePairing( T, T ){4*i+[1..4]} ) );
4
gap> RightSerrePairing( Opposite( XX ), Opposite( YY ) ) = LeftSerrePairing( XX, YY );
true
gap> RightSerrePairing( XX, P / S );
[  ]
gap> STOP_TEST( "StableSerreDuality", 1 );
