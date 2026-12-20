# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedStalks" );
gap> LoadPackage( "DerivedCategories", false );;
gap> LoadPackage( "LinearAlgebraForCAP", false );;
gap> A := MatrixCategory( HomalgFieldOfRationals() );;
gap> D := DerivedCategoryByCochains( A );;
gap> a := 2 / A;;
gap> f := 2 * IdentityMorphism( a );;
gap> S := StalkFunctor( D, 1 );;
gap> H := CohomologyFunctor( D, 1 );;
gap> IsCongruentForMorphisms( H( S( f ) ), f );
true
gap> m := StalkFunctor( UnderlyingCategory( D ), 1 )( f );;
gap> roof := MorphismConstructor( S( a ), [ m, 3 * m ], S( a ) );;
gap> G := ExtendExactFunctorToDerivedCategoriesByCochains( IdentityFunctor( A ) );;
gap> IsWellDefined( G( roof ) ) and IsCongruentForMorphisms( H( G( roof ) ), 3 * IdentityMorphism( a ) );
true
gap> for derive in [ LeftDerivedFunctorByCochains, RightDerivedFunctorByCochains ] do
>     G := derive( IdentityFunctor( A ) );
>     Assert( 0, IsWellDefined( G( roof ) ) );
>     Assert( 0, IsCongruentForMorphisms( H( G( roof ) ), 3 * IdentityMorphism( a ) ) );
> od;
gap> STOP_TEST( "DerivedStalks", 1 );
