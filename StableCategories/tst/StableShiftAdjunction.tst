# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableShiftAdjunction" );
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
gap> F := InverseShiftFunctor( S );; G := ShiftFunctor( S );;
gap> eq := IsCongruentForMorphisms;; f := BasisOfExternalHom( XX, YY )[1];;
gap> check := function( a, b )
> return eq( PreCompose( a, b ), IdentityMorphism( Source( a ) ) ) and
>        eq( PreCompose( b, a ), IdentityMorphism( Source( b ) ) );
> end;;
gap> eta := UnitOfShiftAdjunction( S );; eps := CounitOfShiftAdjunction( S );;
gap> u := InverseOfUnitOfShiftAdjunction( S );; v := InverseOfCounitOfShiftAdjunction( S );;
gap> IsIdenticalObj( Range( u ), IdentityFunctor( S ) ) and IsIdenticalObj( Range( eps ), IdentityFunctor( S ) );
true
gap> ForAll( [ XX, YY, P / S ], x -> check( eta(x), u(x) ) and check( eps(x), v(x) ) );
true
gap> eq( PreCompose( f, eta(YY) ), PreCompose( eta(XX), ApplyFunctor( G, ApplyFunctor( F, f ) ) ) );
true
gap> eq( PreCompose( eps(XX), f ), PreCompose( ApplyFunctor( F, ApplyFunctor( G, f ) ), eps(YY) ) );
true
gap> GX := ApplyFunctor( G, XX );; FX := ApplyFunctor( F, XX );;
gap> eq( PreCompose( ApplyFunctor( F, eta(XX) ), eps(FX) ), IdentityMorphism( FX ) );
true
gap> eq( PreCompose( eta(GX), ApplyFunctor( G, eps(XX) ) ), IdentityMorphism( GX ) );
true
gap> STOP_TEST( "StableShiftAdjunction", 1 );
