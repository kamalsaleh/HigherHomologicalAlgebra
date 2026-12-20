# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedTensorProduct" );
gap> LoadPackage( "DerivedCategories", false );;
gap> LoadPackage( "Bicomplexes", false );;
gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> rows := CategoryOfRows( HomalgRingOfIntegers() );;
gap> A := FreydCategory( rows );;
gap> M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
gap> D := DerivedCategoryByCochains( A );;
gap> S := StalkFunctor( D, 0 );;
gap> L := DerivedTensorProductFunctor( A );;
gap> square := ApplyFunctor( L, S( M ), S( M ) );;
gap> IsCyclicOfOrderThree := function( N )
>     local r;
>     r := RelationMorphism( N );
>     return IsEqualForMorphisms( r, RelationMorphism( M ) )
>         or IsEqualForMorphisms( -r, RelationMorphism( M ) );
> end;;
gap> List( [ -1, 0 ], i -> IsCyclicOfOrderThree( CohomologyFunctor( D, i )( square ) ) );
[ true, true ]
gap> List( [ -2, 1 ], i -> IsZero( CohomologyFunctor( D, i )( square ) ) );
[ true, true ]
gap> K := UnderlyingCategory( D );;
gap> a := StalkFunctor( K, 0 )( IdentityMorphism( M ) );;
gap> roof := MorphismConstructor( S( M ), [ 2 * a, a ], S( M ) );;
gap> f := ApplyFunctor( L, roof, S( IdentityMorphism( M ) ) );;
gap> IsWellDefined( f );
true
gap> for i in [ -1, 0 ] do
>     h := CohomologyFunctor( D, i );
>     Assert( 0, IsCongruentForMorphisms( h( f ), -IdentityMorphism( h( square ) ) ) );
> od;
gap> z := TensorUnit( A );;
gap> d := 3 * IdentityMorphism( z );;
gap> p := CokernelProjection( d );;
gap> c := CreateComplex( K, [ d ], -1 );;
gap> b := StalkFunctor( K, 0 )( Range( p ) );;
gap> q := CreateComplexMorphism( K, c, [ p ], 0, b );;
gap> v := MorphismConstructor( S( Range( p ) ), [ q, IdentityMorphism( c ) ], LocalizationFunctor( K )( c ) );;
gap> w := ApplyFunctor( L, S( IdentityMorphism( M ) ), v );;
gap> IsWellDefined( v ) and IsWellDefined( w );
true
gap> List( [ -1, 0 ], i -> IsIsomorphism( CohomologyFunctor( D, i )( w ) ) );
[ true, true ]
gap> STOP_TEST( "DerivedTensorProduct", 1 );
