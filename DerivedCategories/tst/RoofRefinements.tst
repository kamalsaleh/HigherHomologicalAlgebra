# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "RoofRefinements" );
gap> LoadPackage("DerivedCategories",false);;
gap> LoadPackage("Bicomplexes",false);;
gap> LoadPackage("FreydCategoriesForCAP",false);;
gap> rows := CategoryOfRows( HomalgRingOfIntegers() );;
gap> A := FreydCategory( rows );;
gap> D := DerivedCategoryByCochains( A );;
gap> K := UnderlyingCategory( D );;
gap> L := LocalizationFunctor( K );;
gap> N := FreydCategoryObject( 9 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
gap> d := KernelEmbedding( 3 * IdentityMorphism( N ) );;
gap> p := CokernelProjection( d );;
gap> c := CreateComplex( K, [ d ], -1 );;
gap> b := StalkFunctor( K, 0 )( Range( p ) );;
gap> q := CreateComplexMorphism( K, c, [ p ], 0, b );;
gap> a := MorphismIntoStandardConeObject( q );;
gap> z := ZeroMorphism( b, Range( a ) );;
gap> IsIsomorphism( L( q ) ) and not IsZero( a ) and IsZero( PreCompose( q, a ) );
true
gap> m := MorphismBetweenStandardConeObjects( L( a ), IdentityMorphism( L( b ) ),
>     IdentityMorphism( L( Range( a ) ) ), L( z ) );;
gap> IsWellDefined( m ) and IsIsomorphism( m );
true
gap> x := StalkFunctor( K, 0 )( p );;
gap> t := PreCompose( q, StalkFunctor( K, 0 )( CokernelColift( d, 3 * IdentityMorphism( N ) ) ) );;
gap> f := L( x );;
gap> g := MorphismConstructor( L( b ), [ q, t ], L( Range( t ) ) );;
gap> for h in [ PreCompose( f, g ), L( 3 * IdentityMorphism( Source( x ) ) ) ] do
>     u := DomainMorphismByOctahedralAxiom( f, g, h );
>     v := MorphismIntoConeObjectByOctahedralAxiom( f, g, h );
>     w := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( f, g, h );
>     Assert( 0, ForAll( [ u, v, w ], IsWellDefined ) and IsIsomorphism( w ) );
> od;
gap> delta := PreCompose( a, InjectionOfCofactorOfDirectSum( [ Range( a ), b ], 1 ) );;
gap> e := QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail( delta );;
gap> IsWellDefined( e ) and IsIsomorphism( L( e ) ) and IsZero( PreCompose( e, delta ) );
true
gap> QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail( IdentityMorphism( b ) ) = fail;
true
gap> rows := CategoryOfRows( HomalgRingOfIntegers( 4 ) );;
gap> A := FreydCategory( rows );;
gap> K := HomotopyCategoryByCochains( A );;
gap> L := LocalizationFunctor( K );;
gap> N := FreydCategoryObject( 4 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
gap> d := KernelEmbedding( 2 * IdentityMorphism( N ) );;
gap> p := CokernelProjection( d );;
gap> c := CreateComplex( K, [ d ], -1 );;
gap> b := StalkFunctor( K, 0 )( Range( p ) );;
gap> q := CreateComplexMorphism( K, c, [ p ], 0, b );;
gap> a := MorphismIntoStandardConeObject( q );;
gap> delta := PreCompose( a, InjectionOfCofactorOfDirectSum( [ Range( a ), b ], 1 ) );;
gap> not IsZero( delta ) and not IsExact( UnderlyingCell( Range( delta ) ) );
true
gap> m := MorphismBetweenStandardConeObjects( L( delta ), IdentityMorphism( L( b ) ),
>     IdentityMorphism( L( Range( delta ) ) ), L( ZeroMorphism( b, Range( delta ) ) ) );;
gap> IsWellDefined( m ) and IsIsomorphism( m );
true
gap> IsZeroForMorphisms( L( delta ) );
true
gap> I := IdentityMorphism( L( b ) );;
gap> J := MorphismConstructor( L( b ), [ q, q ], L( b ) );;
gap> IsCongruentForMorphisms( I, J ) and IsZeroForMorphisms( I + J );
true
gap> target := StalkFunctor( K, -1 )( Source( d ) );;
gap> alpha := CreateComplexMorphism( K, c, [ IdentityMorphism( Source( d ) ) ], -1, target );;
gap> eta := MorphismConstructor( L( b ), [ q, alpha ], L( target ) );;
gap> eta2 := MorphismConstructor( L( b ), [ -q, -alpha ], L( target ) );;
gap> IsWellDefined( eta ) and not IsZeroForMorphisms( eta );
true
gap> not IsCongruentForMorphisms( eta, ZeroMorphism( L( b ), L( target ) ) );
true
gap> IsCongruentForMorphisms( eta, eta2 );
true
gap> IsWellDefined( eta + eta2 ) and IsZeroForMorphisms( eta + eta2 );
true
gap> IsZeroForMorphisms( eta + eta );
true
gap> STOP_TEST( "RoofRefinements", 1 );
