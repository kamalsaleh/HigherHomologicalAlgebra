# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableARTranslation" );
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
gap> iso := { x, y } -> ForAny( BasisOfExternalHom( x, y ), IsIsomorphism );;
gap> tau := AuslanderReitenTranslateOrFail;;
gap> inv := InverseAuslanderReitenTranslateOrFail;;
gap> ForAll( [ XX, YY ], x -> iso( tau( x ), x ) and iso( inv( tau( x ) ), x ) );
true
gap> tau( Opposite( XX ) ) = Opposite( inv( XX ) );
true
gap> [ tau( P / S ), inv( P / S ), tau( DirectSum( [ XX, YY ] ) ) ];
[ fail, fail, fail ]
gap> CanCompute( StableCategoryByClassOfLiftingObjects( C, EpimorphismFromProjectiveCoverObject ), "AuslanderReitenTriangleEndingInOrFail" );
false
gap> STOP_TEST( "StableARTranslation", 1 );
