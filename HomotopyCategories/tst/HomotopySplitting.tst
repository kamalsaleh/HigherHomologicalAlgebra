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
>     s := SplittingOfIdempotent( w );
>     Assert( 0, IsWellDefined( s.inclusion ) and IsWellDefined( s.projection ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s.inclusion, s.projection ),
>         IdentityMorphism( s.summand ) ) );
>     Assert( 0, IsCongruentForMorphisms( K, PreCompose( s.projection, s.inclusion ), w ) );
> end;;
gap> check( HomotopyCategoryByCochains( D ) );
gap> check( HomotopyCategoryByChains( D ) );
gap> STOP_TEST( "HomotopySplitting.tst", 1 );
