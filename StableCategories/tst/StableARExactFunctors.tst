# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableARExactFunctors" );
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
gap> ForAll( [ F, G ], HasCommutativityNaturalTransformationWithShiftFunctor );
true
gap> tr := AuslanderReitenTriangleEndingInOrFail( XX );;
gap> T := ExactTriangle( CategoryOfExactTriangles( S ), tr[1], tr[2], tr[3] );;
gap> test := function( H )
> local TH, im, c, f;
> TH := ExtendFunctorToCategoryOfTriangles( H );
> im := ApplyFunctor( TH, T );
> c := CommutativityNaturalTransformationWithShiftFunctor( H );
> f := BasisOfExternalHom( XX, YY )[1];
> return IsExactTriangle( im ^ 0, im ^ 1, im ^ 2 ) and
>        IsWellDefined( ApplyFunctor( TH, IdentityMorphism( T ) ) ) and
>        IsCongruentForMorphisms( PreCompose( ApplyFunctor( H, ShiftOfMorphism( f ) ), c( YY ) ),
>            PreCompose( c( XX ), ShiftOfMorphism( ApplyFunctor( H, f ) ) ) );
> end;;
gap> List( [ F, G ], test );
[ true, true ]
gap> STOP_TEST( "StableARExactFunctors", 1 );
