# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "StalkFunctors" );
gap> LoadPackage( "ComplexesCategories", false );;
gap> LoadPackage( "LinearAlgebraForCAP", false );;
gap> A := MatrixCategory( HomalgFieldOfRationals() );;
gap> a := 2 / A;;
gap> f := 2 * IdentityMorphism( a );;
gap> for pair in [ [ ComplexesCategoryByChains( A ), HomologyFunctor ],
>                  [ ComplexesCategoryByCochains( A ), CohomologyFunctor ] ] do
>     C := pair[1]; H := pair[2];
>     S := StalkFunctor( C, -2 );
>     Assert( 0, IsWellDefined( S( f ) ) );
>     Assert( 0, IsCongruentForMorphisms( H( C, -2 )( S( f ) ), f ) );
>     Assert( 0, IsZeroForObjects( H( C, 0 )( S( a ) ) ) );
> od;
gap> C := ComplexesCategoryByChains( A );;
gap> m := StalkFunctor( C, -2 )( f );;
gap> IsCongruentForMorphisms( ReinterpretationFunctor( C )( EquivalenceToCochainCategory( C )( m ) ), m );
true
gap> STOP_TEST( "StalkFunctors", 1 );
