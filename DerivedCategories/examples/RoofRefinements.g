# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Refining a square after localization
#! The nonsplit extension of the cyclic group of order three by itself
#! gives a quasi-isomorphism q from a two-term complex to its cokernel.
#! The inclusion into the cone of q vanishes only after localization.
#! @Example
LoadPackage("DerivedCategories",false);;
LoadPackage("Bicomplexes",false);;
LoadPackage("FreydCategoriesForCAP",false);;
rows := CategoryOfRows( HomalgRingOfIntegers() );;
A := FreydCategory( rows );;
D := DerivedCategoryByCochains( A );;
K := UnderlyingCategory( D );;
L := LocalizationFunctor( K );;
N := FreydCategoryObject( 9 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
d := KernelEmbedding( 3 * IdentityMorphism( N ) );;
p := CokernelProjection( d );;
c := CreateComplex( K, [ d ], -1 );;
b := StalkFunctor( K, 0 )( Range( p ) );;
q := CreateComplexMorphism( K, c, [ p ], 0, b );;
a := MorphismIntoStandardConeObject( q );;
z := ZeroMorphism( b, Range( a ) );;
IsIsomorphism( L( q ) ) and not IsZero( a ) and IsZero( PreCompose( q, a ) );
#! true
m := MorphismBetweenStandardConeObjects( L( a ), IdentityMorphism( L( b ) ),
    IdentityMorphism( L( Range( a ) ) ), L( z ) );;
IsWellDefined( m ) and IsIsomorphism( m );
#! true
#! @EndExample
#! The quotient followed by the inclusion is multiplication by three.
#! Construct the octahedron with both representatives of that composite.
#! @Example
x := StalkFunctor( K, 0 )( p );;
t := PreCompose( q, StalkFunctor( K, 0 )( CokernelColift( d, 3 * IdentityMorphism( N ) ) ) );;
f := L( x );;
g := MorphismConstructor( L( b ), [ q, t ], L( Range( t ) ) );;
for h in [ PreCompose( f, g ), L( 3 * IdentityMorphism( Source( x ) ) ) ] do
    u := DomainMorphismByOctahedralAxiom( f, g, h );
    v := MorphismIntoConeObjectByOctahedralAxiom( f, g, h );
    w := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( f, g, h );
    Assert( 0, ForAll( [ u, v, w ], IsWellDefined ) and IsIsomorphism( w ) );
od;
#! @EndExample
#! Adding a non-acyclic summand to the target rules out the shortcut
#! for maps into acyclic complexes. Check the returned certificate in K.
#! @Example
delta := PreCompose( a, InjectionOfCofactorOfDirectSum( [ Range( a ), b ], 1 ) );;
e := QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail( delta );;
IsWellDefined( e ) and IsIsomorphism( L( e ) ) and IsZero( PreCompose( e, delta ) );
#! true
QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail( IdentityMorphism( b ) ) = fail;
#! true
#! @EndExample
#! The same test over the integers modulo four involves a simple module
#! of infinite projective dimension. Its resolution repeats multiplication
#! by two. Completing the square only needs a finite initial segment.
#! @Example
rows := CategoryOfRows( HomalgRingOfIntegers( 4 ) );;
A := FreydCategory( rows );;
K := HomotopyCategoryByCochains( A );;
L := LocalizationFunctor( K );;
N := FreydCategoryObject( 4 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
d := KernelEmbedding( 2 * IdentityMorphism( N ) );;
p := CokernelProjection( d );;
c := CreateComplex( K, [ d ], -1 );;
b := StalkFunctor( K, 0 )( Range( p ) );;
q := CreateComplexMorphism( K, c, [ p ], 0, b );;
a := MorphismIntoStandardConeObject( q );;
delta := PreCompose( a, InjectionOfCofactorOfDirectSum( [ Range( a ), b ], 1 ) );;
not IsZero( delta ) and not IsExact( UnderlyingCell( Range( delta ) ) );
#! true
m := MorphismBetweenStandardConeObjects( L( delta ), IdentityMorphism( L( b ) ),
    IdentityMorphism( L( Range( delta ) ) ), L( ZeroMorphism( b, Range( delta ) ) ) );;
IsWellDefined( m ) and IsIsomorphism( m );
#! true
#! @EndExample
#! The numerator delta is nonzero in the homotopy category but zero
#! after localization. In contrast the nonsplit short exact sequence
#! defines a nonzero extension although it induces zero on cohomology.
#! @Example
IsZeroForMorphisms( L( delta ) );
#! true
I := IdentityMorphism( L( b ) );;
J := MorphismConstructor( L( b ), [ q, q ], L( b ) );;
IsCongruentForMorphisms( I, J ) and IsZeroForMorphisms( I + J );
#! true
target := StalkFunctor( K, -1 )( Source( d ) );;
alpha := CreateComplexMorphism( K, c, [ IdentityMorphism( Source( d ) ) ], -1, target );;
eta := MorphismConstructor( L( b ), [ q, alpha ], L( target ) );;
eta2 := MorphismConstructor( L( b ), [ -q, -alpha ], L( target ) );;
IsWellDefined( eta ) and not IsZeroForMorphisms( eta );
#! true
not IsCongruentForMorphisms( eta, ZeroMorphism( L( b ), L( target ) ) );
#! true
IsCongruentForMorphisms( eta, eta2 );
#! true
IsWellDefined( eta + eta2 ) and IsZeroForMorphisms( eta + eta2 );
#! true
IsZeroForMorphisms( eta + eta );
#! true
#! @EndExample
