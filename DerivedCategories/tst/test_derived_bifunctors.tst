# SPDX-License-Identifier: GPL-2.0-or-later

gap> START_TEST( "test_derived_bifunctors.tst" );

gap> LoadPackage( "DerivedCategories", false );;

gap> rows := CategoryOfRows( HomalgRingOfIntegers( ) );;

gap> A := FreydCategory( rows );;

gap> m := FreydCategoryObject( 3 * IdentityMorphism( 1 / rows ) );;

gap> D := DerivedCategoryByCochains( A );;

gap> S := StalkFunctor( D, 0 );;

gap> x := S( m );;

# Derived tensor product.
gap> L := DerivedTensorProductFunctor( A );;

gap> z := ApplyFunctor( L, x, x );;

gap> H0 := CohomologyFunctor( D, 0 );;

gap> H1 := CohomologyFunctor( D, -1 );;

# Both cohomology objects are Z/3, witnessed by explicit isomorphisms.
gap> i0 := FreydCategoryMorphism( H0( z ), IdentityMorphism( 1 / rows ), m );;

gap> i1 := FreydCategoryMorphism( H1( z ), IdentityMorphism( 1 / rows ), m );;

gap> Assert( 0, IsWellDefined( z )
>     and LowerBound( z ) = -2 and UpperBound( z ) = 0 and not IsZeroForObjects( m )
>     and IsWellDefined( i0 ) and IsIsomorphism( i0 ) and IsWellDefined( i1 ) and IsIsomorphism( i1 )
>     and IsZeroForObjects( CohomologyAt( z, -2 ) ) and IsZeroForObjects( CohomologyAt( z, 1 ) ) );;

gap> Assert( 0, IsEqualForObjects( ApplyFunctor( TorFunctor( A, 0 ), m, m ), H0( z ) )
>     and IsEqualForObjects( ApplyFunctor( TorFunctor( A, 1 ), m, m ), H1( z ) ) );;

# This denominator is a quasi-isomorphism without a homotopy inverse.
gap> epsilon := ApplyNaturalTransformation( ProjectiveResolutionAugmentation( A ), m );;

gap> q := 2 * epsilon;;

gap> f := MorphismConstructor( D, x, [ q, epsilon ], x );;

gap> f2 := MorphismConstructor( D, x, [ 2 * q, 2 * epsilon ], x );;

gap> u := ApplyFunctor( L, f, IdentityMorphism( x ) );;

gap> v := ApplyFunctor( L, IdentityMorphism( x ), f );;

gap> Assert( 0, IsQuasiIsomorphism( q ) and not IsIsomorphism( q ) and IsWellDefined( u ) and IsWellDefined( v )
>     and IsCongruentForMorphisms( H1( u ), 2 * IdentityMorphism( H1( z ) ) )
>     and IsCongruentForMorphisms( H1( v ), 2 * IdentityMorphism( H1( z ) ) ) );;

# Refining both roofs changes no value; composition works in both variables.
gap> w := ApplyFunctor( L, f, f );;

gap> Assert( 0, IsWellDefined( w ) and IsCongruentForMorphisms( H0( w ), IdentityMorphism( H0( z ) ) )
>     and IsCongruentForMorphisms( w, ApplyFunctor( L, f2, f2 ) )
>     and IsCongruentForMorphisms( ApplyFunctor( L, IdentityMorphism( x ), IdentityMorphism( x ) ), IdentityMorphism( z ) )
>     and IsCongruentForMorphisms( ApplyFunctor( L, PreCompose( f, f ), PreCompose( f, f ) ), PreCompose( w, w ) ) );;

gap> STOP_TEST( "test_derived_bifunctors.tst", 1 );
