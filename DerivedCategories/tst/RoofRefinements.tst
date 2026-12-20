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
gap> STOP_TEST( "RoofRefinements", 1 );
