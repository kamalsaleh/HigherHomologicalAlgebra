# SPDX-License-Identifier: GPL-2.0-or-later

gap> START_TEST( "test_ext_tor.tst" );

gap> LoadPackage( "DerivedCategories", false );;

gap> rows := CategoryOfRows( HomalgRingOfIntegers( ) );;

gap> A := FreydCategory( rows );;

gap> M := FreydCategoryObject( 3 * IdentityMorphism( 1 / rows ) );;

gap> N := FreydCategoryObject( 2 * IdentityMorphism( 1 / rows ) );;

gap> Tor1 := TorFunctor( A, 1 );;

gap> IsZeroForObjects( ApplyFunctor( Tor1, M, M ) );
false

gap> IsZeroForObjects( ApplyFunctor( Tor1, M, N ) );
true

gap> double := 2 * IdentityMorphism( M );;

gap> Assert( 0, IsZeroForObjects( ApplyFunctor( TorFunctor( A, 2 ), M, M ) )
>     and IsCongruentForMorphisms( ApplyFunctor( Tor1, double, double ), IdentityMorphism( ApplyFunctor( Tor1, M, M ) ) ) );;

gap> STOP_TEST( "test_ext_tor.tst", 1 );
