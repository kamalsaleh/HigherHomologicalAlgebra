# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Derived tensor-Hom adjunction over the integers
#! In the Happel example the fixed input is a strong exceptional sequence.
#! Here we fix an ordinary complex and use the closed monoidal structure
#! on finitely presented abelian groups. A projective resolution of the
#! first argument suffices for internal Hom. In particular we need no
#! injective resolution in this category.
#! @Example
LoadPackage( "DerivedCategories", false );;
LoadPackage( "Bicomplexes", false );;
LoadPackage( "FreydCategoriesForCAP", false );;
rows := CategoryOfRows( HomalgRingOfIntegers() );;
A := FreydCategory( rows );;
M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
D := DerivedCategoryByCochains( A );;
K := UnderlyingCategory( D );;
x := StalkFunctor( D, 0 )( M );;
R := DerivedInternalHomFunctor( A );;
hx := ApplyFunctor( R, x, x );;
IsWellDefined( hx );
#! true
List( [ -1 .. 2 ], i -> IsZero( CohomologyFunctor( D, i )( hx ) ) );
#! [ true, false, false, true ]
#! @EndExample
#! Both Hom and the first Ext have the presentation with two identical
#! relations 3 on one generator, hence are cyclic of order three.
#! @Example
for i in [ 0, 1 ] do
    r := RelationMorphism( CohomologyFunctor( D, i )( hx ) );
    Assert( 0, IsEqualForMorphisms( r, UniversalMorphismFromDirectSum(
        [ RelationMorphism( M ), RelationMorphism( M ) ] ) ) );
od;
#! @EndExample
#! Inverting multiplication by two acts by minus one, in either variable.
#! @Example
a := StalkFunctor( K, 0 )( IdentityMorphism( M ) );;
roof := MorphismConstructor( x, [ 2 * a, a ], x );;
for f in [ ApplyFunctor( R, roof, IdentityMorphism( x ) ), ApplyFunctor( R, IdentityMorphism( x ), roof ) ] do
    Assert( 0, IsWellDefined( f ) );
    for i in [ 0, 1 ] do
        h := CohomologyFunctor( D, i )( f );
        Assert( 0, IsCongruentForMorphisms( h, -IdentityMorphism( Source( h ) ) ) );
    od;
od;
#! @EndExample
#! Fixing x gives adjoint functors T and H. Transposing the identity of
#! T(x) gives the unit at x. The inverse transpose recovers the identity.
#! @Example
T := DerivedTensorProductFunctor( x );;
H := DerivedInternalHomFunctor( x );;
eta := UnitOfDerivedTensorHomAdjunction( x );;
eps := CounitOfDerivedTensorHomAdjunction( x );;
IsWellDefined( eta( x ) ) and IsWellDefined( eps( x ) );
#! true
u := DerivedInternalHomToTensorProductLeftAdjunctMorphism( x, T( x ), eta( x ) );;
IsWellDefined( u ) and IsCongruentForMorphisms( u, IdentityMorphism( T( x ) ) );
#! true
v := DerivedTensorProductToInternalHomLeftAdjunctMorphism( H( x ), x, eps( x ) );;
IsWellDefined( v ) and IsCongruentForMorphisms( v, IdentityMorphism( H( x ) ) );
#! true
#! @EndExample
#! Check both triangle identities in the homotopy category of projectives.
#! This is the same comparison used for congruence of roofs, and allows
#! us to compose the resolved maps directly.
#! @Example
U := UniversalFunctorFromDerivedCategory( LocalizationFunctorByProjectiveObjects( K ) );;
u := PreCompose( U( T( eta( x ) ) ), U( eps( T( x ) ) ) );;
IsCongruentForMorphisms( u, IdentityMorphism( U( T( x ) ) ) );
#! true
v := PreCompose( U( eta( H( x ) ) ), U( H( eps( x ) ) ) );;
IsCongruentForMorphisms( v, IdentityMorphism( U( H( x ) ) ) );
#! true
#! @EndExample
#! Moving the first argument to degree one moves both cohomology groups
#! down by one. The quotient from the integers to M reverses direction.
#! @Example
y := StalkFunctor( D, 1 )( M );;
hy := ApplyFunctor( R, y, x );;
List( [ -2 .. 1 ], i -> IsZero( CohomologyFunctor( D, i )( hy ) ) );
#! [ true, false, false, true ]
p := StalkFunctor( D, 0 )( CokernelProjection( 3 * IdentityMorphism( TensorUnit( A ) ) ) );;
f := ApplyFunctor( R, p, IdentityMorphism( y ) );;
IsWellDefined( f ) and IsEqualForObjects( Source( f ), ApplyFunctor( R, Range( p ), y ) )
    and IsEqualForObjects( Range( f ), ApplyFunctor( R, Source( p ), y ) );
#! true
#! @EndExample
