# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableSerreShift" );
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
gap> c := RightSerreShiftComparison( S );; d := InverseOfRightSerreShiftComparison( S );;
gap> l := LeftSerreInverseShiftComparison( S );; m := InverseOfLeftSerreInverseShiftComparison( S );;
gap> ForAll( [ XX, YY, P / S ], x -> check( c(x), d(x) ) and check( l(x), m(x) ) );
true
gap> eq( PreCompose( ApplyFunctor( F, ShiftOfMorphism(f) ), c(YY) ),
>        PreCompose( c(XX), ShiftOfMorphism( ApplyFunctor( F, f ) ) ) );
true
gap> eq( PreCompose( InverseShiftOfMorphism( ApplyFunctor( G, f ) ), l(YY) ),
>        PreCompose( l(XX), ApplyFunctor( G, InverseShiftOfMorphism(f) ) ) );
true
gap> tr := AuslanderReitenTriangleEndingInOrFail( XX );;
gap> im := List( tr, a -> ApplyFunctor( F, a ) );;
gap> delta := PreCompose( im[3], c( Source( tr[1] ) ) );;
gap> [ IsExactTriangle( im[1], im[2], delta ), IsExactTriangle( im[1], im[2], -delta ) ];
[ true, false ]
gap> STOP_TEST( "StableSerreShift", 1 );
