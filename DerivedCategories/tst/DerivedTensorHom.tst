# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedTensorHom" );
gap> LoadPackage( "DerivedCategories", false );;
gap> LoadPackage( "Bicomplexes", false );;
gap> LoadPackage( "FreydCategoriesForCAP", false );;
gap> rows := CategoryOfRows( HomalgRingOfIntegers() );;
gap> A := FreydCategory( rows );;
gap> M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
gap> D := DerivedCategoryByCochains( A );;
gap> K := UnderlyingCategory( D );;
gap> x := StalkFunctor( D, 0 )( M );;
gap> R := DerivedInternalHomFunctor( A );;
gap> hx := ApplyFunctor( R, x, x );;
gap> IsWellDefined( hx );
true
gap> List( [ -1 .. 2 ], i -> IsZero( CohomologyFunctor( D, i )( hx ) ) );
[ true, false, false, true ]
gap> for i in [ 0, 1 ] do
>     r := RelationMorphism( CohomologyFunctor( D, i )( hx ) );
>     Assert( 0, IsEqualForMorphisms( r, UniversalMorphismFromDirectSum(
>         [ RelationMorphism( M ), RelationMorphism( M ) ] ) ) );
> od;
gap> a := StalkFunctor( K, 0 )( IdentityMorphism( M ) );;
gap> roof := MorphismConstructor( x, [ 2 * a, a ], x );;
gap> for f in [ ApplyFunctor( R, roof, IdentityMorphism( x ) ), ApplyFunctor( R, IdentityMorphism( x ), roof ) ] do
>     Assert( 0, IsWellDefined( f ) );
>     for i in [ 0, 1 ] do
>         h := CohomologyFunctor( D, i )( f );
>         Assert( 0, IsCongruentForMorphisms( h, -IdentityMorphism( Source( h ) ) ) );
>     od;
> od;
gap> T := DerivedTensorProductFunctor( x );;
gap> H := DerivedInternalHomFunctor( x );;
gap> eta := UnitOfDerivedTensorHomAdjunction( x );;
gap> eps := CounitOfDerivedTensorHomAdjunction( x );;
gap> IsWellDefined( eta( x ) ) and IsWellDefined( eps( x ) );
true
gap> u := DerivedInternalHomToTensorProductLeftAdjunctMorphism( x, T( x ), eta( x ) );;
gap> IsWellDefined( u ) and IsCongruentForMorphisms( u, IdentityMorphism( T( x ) ) );
true
gap> v := DerivedTensorProductToInternalHomLeftAdjunctMorphism( H( x ), x, eps( x ) );;
gap> IsWellDefined( v ) and IsCongruentForMorphisms( v, IdentityMorphism( H( x ) ) );
true
gap> U := UniversalFunctorFromDerivedCategory( LocalizationFunctorByProjectiveObjects( K ) );;
gap> u := PreCompose( U( T( eta( x ) ) ), U( eps( T( x ) ) ) );;
gap> IsCongruentForMorphisms( u, IdentityMorphism( U( T( x ) ) ) );
true
gap> v := PreCompose( U( eta( H( x ) ) ), U( H( eps( x ) ) ) );;
gap> IsCongruentForMorphisms( v, IdentityMorphism( U( H( x ) ) ) );
true
gap> y := StalkFunctor( D, 1 )( M );;
gap> hy := ApplyFunctor( R, y, x );;
gap> List( [ -2 .. 1 ], i -> IsZero( CohomologyFunctor( D, i )( hy ) ) );
[ true, false, false, true ]
gap> p := StalkFunctor( D, 0 )( CokernelProjection( 3 * IdentityMorphism( TensorUnit( A ) ) ) );;
gap> f := ApplyFunctor( R, p, IdentityMorphism( y ) );;
gap> IsWellDefined( f ) and IsEqualForObjects( Source( f ), ApplyFunctor( R, Range( p ), y ) )
>     and IsEqualForObjects( Range( f ), ApplyFunctor( R, Source( p ), y ) );
true
gap> STOP_TEST( "DerivedTensorHom", 1 );
