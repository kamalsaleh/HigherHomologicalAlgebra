# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableSerrePowers" );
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
gap> A0 := DirectSum( [ XX, YY ] );;
gap> SerrePowerIsomorphismOrFail( XX, 1, 0 );
fail
gap> iso := SerrePowerIsomorphismOrFail( A0, 2, 0 );;
gap> f := BasisOfExternalHom( XX, YY )[1];;
gap> IsCongruentForMorphisms( PreCompose( iso[1](XX), f ),
> PreCompose( RightSerreMorphism( RightSerreMorphism( f ) ), iso[1](YY) ) );
true
gap> IsCongruentForMorphisms( PreCompose( iso[2](YY), iso[1](YY) ), IdentityMorphism( YY ) );
true
gap> neg := SerrePowerIsomorphismOrFail( A0, 1, -1 );;
gap> IsIsomorphism( neg[1](XX) ) and Range( neg[1](XX) ) = InverseShiftOfObject( XX );
true
gap> component := AuslanderReitenComponent( XX, 5 );;
gap> component.depths = [ 0, 1 ] and IsEmpty( component.unresolved );
true
gap> component.translationPeriods = [ 1, 1 ] and component.suspensionPeriods = [ 2, 2 ];
true
gap> Length( component.arrows ) = 2 and Length( component.meshes ) = 4;
true
gap> STOP_TEST( "StableSerrePowers", 1 );
