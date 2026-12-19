# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableARFunctors" );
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
gap> F := AuslanderReitenTranslationFunctor( S );; G := InverseAuslanderReitenTranslationFunctor( S );;
gap> iso := { x, y } -> ForAny( BasisOfExternalHom( x, y ), IsIsomorphism );;
gap> ForAll( [ XX, YY ], x -> iso( ApplyFunctor( F, x ), AuslanderReitenTranslateOrFail( x ) )
> and iso( ApplyFunctor( G, x ), InverseAuslanderReitenTranslateOrFail( x ) ) );
true
gap> W := DirectSum( [ XX, YY ] );; f := BasisOfExternalHom( XX, YY )[1];;
gap> ForAll( [ F, G ], H -> IsZeroForObjects( ApplyFunctor( H, P / S ) )
> and not IsZeroForMorphisms( ApplyFunctor( H, f ) )
> and IsCongruentForMorphisms( ApplyFunctor( H, IdentityMorphism( W ) ), IdentityMorphism( ApplyFunctor( H, W ) ) ) );
true
gap> STOP_TEST( "StableARFunctors", 1 );
