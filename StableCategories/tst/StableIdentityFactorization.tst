# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableIdentityFactorization" );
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
gap> A0 := DirectSum( [ XX, YY ] );; W := DirectSum( [ XX, YY, XX ] );;
gap> fac := IdentityFactorizationThroughObjectOrFail;;
gap> verify := { x, a } -> IsCongruentForMorphisms( IdentityMorphism( x ),
> Sum( List( fac( x, a ), pair -> PreCompose( pair[1], pair[2] ) ) ) );;
gap> verify( W, A0 ) and verify( Opposite( W ), Opposite( A0 ) );
true
gap> [ fac( XX, YY ), fac( P / S, A0 ) ];
[ fail, [ ] ]
gap> STOP_TEST( "StableIdentityFactorization", 1 );
