# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableGeneratorComparison" );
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
gap> F := RightSerreFunctor( S );; G := LeftSerreFunctor( S );;
gap> eq := IsCongruentForMorphisms;; f := BasisOfExternalHom( XX, YY )[1];;
gap> check := function( a, b )
> return eq( PreCompose( a, b ), IdentityMorphism( Source( a ) ) ) and
>        eq( PreCompose( b, a ), IdentityMorphism( Source( b ) ) );
> end;;
gap> A0 := DirectSum( [ XX, YY ] );; G := ShiftFunctor( S );;
gap> iso := NaturalIsomorphismOnAdditiveGeneratorOrFail( F, G, A0 );;
gap> ForAll( [ A0, XX, YY, P / S ], x -> check( iso[1](x), iso[2](x) ) );
true
gap> eq( PreCompose( ApplyFunctor( F, f ), iso[1](YY) ), PreCompose( iso[1](XX), ApplyFunctor( G, f ) ) );
true
gap> NaturalIsomorphismOnAdditiveGeneratorOrFail( F, IdentityFunctor( S ), A0 );
fail
gap> STOP_TEST( "StableGeneratorComparison", 1 );
