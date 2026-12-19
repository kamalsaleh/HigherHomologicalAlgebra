# SPDX-License-Identifier: GPL-2.0-or-later
gap> LoadPackage( "HomotopyCategories", false );;
gap> START_TEST( "HomotopySplitting.tst" );
gap> D := CategoryOfRows( HomalgFieldOfRationals( ) );;
gap> check := function( K )
>     local u, l, block, w, defect, s;
>     u := 1 / D;
>     l := [ CreateComplex( K, u, -1 ), CreateComplex( K, [ IdentityMorphism( u ) ], 0 ),
>            CreateComplex( K, u, 2 ) ];
>     block := j -> PreCompose( ProjectionInFactorOfDirectSum( K, l, j ),
>         InjectionOfCofactorOfDirectSum( K, l, j ) );
>     w := block( 1 ) + 2 * block( 2 );
>     defect := PreCompose( w, w ) - w;
>     Assert( 0, not IsZeroForMorphisms( UnderlyingCell( defect ) ) );
>     Assert( 0, IsZeroForMorphisms( K, defect ) );
>     Assert( 0, not IsOne( w ) and not IsZeroForMorphisms( K, w ) );
>     s := IdempotentSplitting( w );
>     Assert( 0, IsWellDefined( s[1] ) and IsWellDefined( s[2] ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s[1], s[2] ),
>         IdentityMorphism( Source( s[1] ) ) ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s[2], s[1] ), w ) );
> end;;
gap> check( HomotopyCategoryByCochains( D ) );
gap> check( HomotopyCategoryByChains( D ) );
gap> STOP_TEST( "HomotopySplitting.tst", 1 );
