# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The derived tensor square of a cyclic group
#! Present the cyclic group of order three by a single relation over the integers.
#! @Example
LoadPackage( "DerivedCategories", false );;
LoadPackage( "Bicomplexes", false );;
LoadPackage( "FreydCategoriesForCAP", false );;
rows := CategoryOfRows( HomalgRingOfIntegers() );;
A := FreydCategory( rows );;
M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
D := DerivedCategoryByCochains( A );;
S := StalkFunctor( D, 0 );;
L := DerivedTensorProductFunctor( A );;
square := ApplyFunctor( L, S( M ), S( M ) );;
#! @EndExample
#! The tensor product in degree zero and the first Tor in degree -1
#! both have a one-by-one presentation with entry 3 up to sign.
#! @Example
IsCyclicOfOrderThree := function( N )
    local r;
    r := RelationMorphism( N );
    return IsEqualForMorphisms( r, RelationMorphism( M ) )
        or IsEqualForMorphisms( -r, RelationMorphism( M ) );
end;;
List( [ -1, 0 ], i -> IsCyclicOfOrderThree( CohomologyFunctor( D, i )( square ) ) );
#! [ true, true ]
List( [ -2, 1 ], i -> IsZero( CohomologyFunctor( D, i )( square ) ) );
#! [ true, true ]
#! @EndExample
#! The roof with denominator 2 and numerator 1 acts by -1 on both groups.
#! @Example
K := UnderlyingCategory( D );;
a := StalkFunctor( K, 0 )( IdentityMorphism( M ) );;
roof := MorphismConstructor( S( M ), [ 2 * a, a ], S( M ) );;
f := ApplyFunctor( L, roof, S( IdentityMorphism( M ) ) );;
IsWellDefined( f );
#! true
for i in [ -1, 0 ] do
    h := CohomologyFunctor( D, i );
    Assert( 0, IsCongruentForMorphisms( h( f ), -IdentityMorphism( h( square ) ) ) );
od;
#! @EndExample
#! The augmentation from the free resolution to its cokernel is a
#! quasi-isomorphism. Use it as the denominator in the second variable.
#! @Example
z := TensorUnit( A );;
d := 3 * IdentityMorphism( z );;
p := CokernelProjection( d );;
c := CreateComplex( K, [ d ], -1 );;
b := StalkFunctor( K, 0 )( Range( p ) );;
q := CreateComplexMorphism( K, c, [ p ], 0, b );;
v := MorphismConstructor( S( Range( p ) ), [ q, IdentityMorphism( c ) ], LocalizationFunctor( K )( c ) );;
w := ApplyFunctor( L, S( IdentityMorphism( M ) ), v );;
IsWellDefined( v ) and IsWellDefined( w );
#! true
List( [ -1, 0 ], i -> IsIsomorphism( CohomologyFunctor( D, i )( w ) ) );
#! [ true, true ]
#! @EndExample
#! For ordinary objects and morphisms we can take Tor directly.
#! The first Tor vanishes if one argument is free.
#! @Example
tor := TorFunctor( A, 1 );;
IsCyclicOfOrderThree( ApplyFunctor( tor, M, M ) );
#! true
IsZero( ApplyFunctor( tor, M, z ) );
#! true
id := IdentityMorphism( M );;
u := ApplyFunctor( tor, 2 * id, id );;
IsCongruentForMorphisms( u, -IdentityMorphism( Source( u ) ) );
#! true
IsCongruentForMorphisms( PreCompose( u, u ), ApplyFunctor( tor, 2 * id, 2 * id ) );
#! true
IsZero( ApplyFunctor( TorFunctor( A, 2 ), M, M ) );
#! true
#! @EndExample
#! Alternatively, fix the first argument before deriving. Tensoring with
#! M is not exact. The nonzero map in degree -1 detects the first Tor.
#! @Example
F := CapFunctor( "Tensor with a cyclic group", A, A );;
AddObjectFunction( F, N -> TensorProductOnObjects( A, M, N ) );
AddMorphismFunction( F, { s, f, t } -> TensorProductOnMorphismsWithGivenTensorProducts(
    A, s, IdentityMorphism( M ), f, t ) );
G := LeftDerivedFunctorByCochains( F );;
h := CohomologyFunctor( D, -1 );;
u := h( G( S( 2 * id ) ) );;
IsZeroForMorphisms( u );
#! false
IsCongruentForMorphisms( u, -IdentityMorphism( Source( u ) ) );
#! true
#! @EndExample
