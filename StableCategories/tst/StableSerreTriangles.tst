# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StableSerreTriangles" );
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
gap> F := RightSerreFunctor( S );;
gap> HasCommutativityNaturalTransformationWithShiftFunctor( F );
true
gap> IsIdenticalObj( RightSerreShiftComparison( S ), CommutativityNaturalTransformationWithShiftFunctor( F ) );
true
gap> TF := ExtendFunctorToCategoryOfTriangles( F );;
gap> tr := AuslanderReitenTriangleEndingInOrFail( XX );;
gap> T := ExactTriangle( CategoryOfExactTriangles( S ), tr[1], tr[2], tr[3] );;
gap> im := ApplyFunctor( TF, T );;
gap> IsWellDefined( im );
true
gap> IsWellDefined( ApplyFunctor( TF, IdentityMorphism( T ) ) );
true
gap> STOP_TEST( "StableSerreTriangles", 1 );
