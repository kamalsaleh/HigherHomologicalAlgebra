# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HomotopyStalks" );
gap> LoadPackage( "HomotopyCategories", false );;
gap> LoadPackage( "LinearAlgebraForCAP", false );;
gap> A := MatrixCategory( HomalgFieldOfRationals() );;
gap> a := 2 / A;;
gap> f := 2 * IdentityMorphism( a );;
gap> for triple in [ [ HomotopyCategoryByChains( A ), HomologyFunctor, ExtendFunctorToHomotopyCategoriesByChains ],
>                    [ HomotopyCategoryByCochains( A ), CohomologyFunctor, ExtendFunctorToHomotopyCategoriesByCochains ] ] do
>     K := triple[1]; H := triple[2]; G := triple[3]( IdentityFunctor( A ) );
>     S := StalkFunctor( K, -2 );
>     Assert( 0, IsCongruentForMorphisms( H( K, -2 )( S( f ) ), f ) );
>     Assert( 0, IsCongruentForMorphisms( InverseStalkEquivalence( K, -2 )( StalkEquivalence( K, -2 )( f ) ), f ) );
>     if IsHomotopyCategoryByChains( K ) then
>         Assert( 0, IsCongruentForMorphisms( ReinterpretationFunctor( K )(
>             EquivalenceToCochainCategory( K )( S( f ) ) ), S( f ) ) );
>     fi;
>     for i in [ -2 .. 2 ] do
>         Assert( 0, IsIsomorphism( ShiftPowerComparison( G, i )( S( a ) ) ) );
>     od;
>     U := ExtendFunctorToCategoryOfTriangles( G )( StandardExactTriangle( S( f ) ) );
>     Assert( 0, IsExactTriangle( U^0, U^1, U^2 ) );
>     for L in [ LocalizationFunctorByProjectiveObjects, LocalizationFunctorByInjectiveObjects ] do
>         Assert( 0, IsWellDefined( L( K )( S( f ) ) ) );
>     od;
> od;
gap> for R in [ ProjectiveResolutionFunctor, InjectiveResolutionFunctor ] do
>     Assert( 0, IsWellDefined( R( A )( f ) ) );
>     Assert( 0, IsCongruentForMorphisms( R( A )( PreCompose( f, f ) ), PreCompose( R( A )( f ), R( A )( f ) ) ) );
> od;

# A non-projective and a non-injective simple require two terms.
gap> LoadPackage( "FunctorCategories", false );;
gap> k := HomalgFieldOfRationals();;
gap> B := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> Assert( 0, IsAdmissibleAlgebroid( B ) );
gap> C := PreSheaves( B );;
gap> for R in [ ProjectiveResolutionFunctor( C ), InjectiveResolutionFunctor( C ) ] do
>     lengths := List( SimpleObjects( C ), x -> UpperBound( R( x ) ) - LowerBound( R( x ) ) );
>     Assert( 0, Set( lengths ) = [ 0, 1 ] );
>     for x in SimpleObjects( C ) do
>         Assert( 0, IsCongruentForMorphisms( R( IdentityMorphism( x ) ), IdentityMorphism( R( x ) ) ) );
>     od;
> od;
gap> STOP_TEST( "HomotopyStalks", 1 );
