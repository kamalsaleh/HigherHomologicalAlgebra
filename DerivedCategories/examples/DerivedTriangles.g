# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Triangles of roofs
#! For a roof <M>X \xleftarrow{s} Z \xrightarrow{a} Y</M> the standard
#! triangle has third vertex <M>\mathrm{Cone}(a)</M> and boundary
#! <M>\mathrm{Cone}(a) \to Z[1] \xrightarrow{s[1]} X[1]</M>.
#! For a composite of roofs the homotopy fibre used in composition
#! gives a pair of composable arrows in the homotopy category. We
#! transport their octahedron along the comparison of cones.
#! An independently supplied composite or a commutative square may
#! require a further quasi-isomorphism to make two maps homotopic.
#! For bounded inputs with enough computable projectives only a finite
#! part of a projective resolution is needed for this refinement.
#!
#! A projective resolution of the cyclic group of order three gives a
#! quasi-isomorphism which is not a homotopy equivalence. Localization
#! sends its cone to zero.
#! @Example
LoadPackage( "DerivedCategories", false );;
LoadPackage( "Bicomplexes", false );;
LoadPackage( "FreydCategoriesForCAP", false );;
rows := CategoryOfRows( HomalgRingOfIntegers() );;
A := FreydCategory( rows );;
M := FreydCategoryObject( 3 * IdentityMorphism( CategoryOfRowsObject( 1, rows ) ) );;
D := DerivedCategoryByCochains( A );;
obj := StalkFunctor( D, 0 )( M );;
K := UnderlyingCategory( D );;
q := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( obj ), true );;
L := LocalizationFunctor( K );;
T := ExtendFunctorToCategoryOfTriangles( L )( StandardExactTriangle( q ) );;
IsZero( T^2 ) and IsIsomorphism( T^0 );
#! true
#! @EndExample
#! The roof with denominator q and zero numerator represents zero.
#! Its cone is computed from the numerator, so the boundary has to
#! be followed by the shift of q. Compare it with the usual split
#! triangle using identities at the first two vertices.
#! @Example
f := MorphismConstructor( obj, [ q, ZeroMorphism( Source( q ), Range( q ) ) ], obj );;
z := ZeroMorphism( obj, obj );;
IsWellDefined( f ) and IsCongruentForMorphisms( f, z );
#! true
e := IdentityMorphism( obj );;
m := MorphismBetweenStandardConeObjects( f, e, e, z );;
IsWellDefined( m ) and IsIsomorphism( m );
#! true
j := MorphismIntoStandardConeObject;;
p := MorphismFromStandardConeObject;;
IsCongruentForMorphisms( PreCompose( j( f ), m ), j( z ) );
#! true
IsCongruentForMorphisms( PreCompose( m, p( z ) ), p( f ) );
#! true
#! @EndExample
#! Two complementary projections on a two-dimensional vector space give
#! an octahedron with nonzero first two arrows and zero composite.
#! Use different denominators to test composition and the rotation signs.
#! @Example
LoadPackage( "LinearAlgebraForCAP", false );;
A := MatrixCategory( HomalgFieldOfRationals() );;
D := DerivedCategoryByCochains( A );;
S := StalkFunctor( D, 0 );;
B := StalkFunctor( UnderlyingCategory( D ), 0 );;
summands := [ 1 / A, 1 / A ];;
a := DirectSum( summands );;
b := PreCompose( ProjectionInFactorOfDirectSum( summands, 1 ), InjectionOfCofactorOfDirectSum( summands, 1 ) );;
e := IdentityMorphism( a );;
f := MorphismConstructor( S( a ), [ B( 2 * e ), B( 2 * b ) ], S( a ) );;
g := MorphismConstructor( S( a ), [ B( 3 * e ), B( 3 * ( e - b ) ) ], S( a ) );;
h := PreCompose( f, g );;
eq := IsCongruentForMorphisms;;
eq( f, S( b ) ) and eq( g, S( e - b ) ) and IsWellDefined( h ) and IsZero( h );
#! true
eq( InverseShiftOfMorphism( ShiftOfMorphism( f ) ), f );
#! true
IsEqualForObjects( Shift( S( a ), -2 ), ShiftOfObjectByInteger( S( a ), -2 ) );
#! true
G := ExtendExactFunctorToDerivedCategoriesByCochains( IdentityFunctor( A ) );;
U := ExtendFunctorToCategoryOfTriangles( G )( StandardExactTriangle( f ) );;
IsExactTriangle( U^0, U^1, U^2 );
#! true
IsExactTriangle( f, j( f ), p( f ) );
#! true
r := WitnessIsomorphismIntoStandardConeObjectByRotationAxiom( f );;
IsIsomorphism( r ) and eq( PreCompose( p( f ), r ), j( j( f ) ) )
    and eq( PreCompose( r, p( j( f ) ) ), -ShiftOfMorphism( f ) );
#! true
t := DomainMorphismByInverseRotationAxiom( f );;
r := WitnessIsomorphismIntoStandardConeObjectByInverseRotationAxiom( f );;
IsIsomorphism( r ) and eq( PreCompose( f, r ), j( t ) ) and eq( PreCompose( r, p( t ) ), j( f ) );
#! true
u := DomainMorphismByOctahedralAxiom( f, g, h );;
v := MorphismIntoConeObjectByOctahedralAxiom( f, g, h );;
w := MorphismFromConeObjectByOctahedralAxiom( f, g, h );;
l := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( f, g, h );;
ForAll( [ u, v, w, l ], IsWellDefined ) and IsIsomorphism( l );
#! true
eq( PreCompose( j( f ), u ), PreCompose( g, j( h ) ) ) and eq( PreCompose( u, p( h ) ), p( f ) );
#! true
eq( PreCompose( j( h ), v ), j( g ) ) and eq( PreCompose( v, p( g ) ), PreCompose( p( h ), ShiftOfMorphism( f ) ) );
#! true
eq( PreCompose( v, l ), j( u ) ) and eq( PreCompose( l, p( u ) ), w );
#! true
eq( PreCompose( p( g ), ShiftOfMorphism( j( f ) ) ), w );
#! true
ForAll( [ WitnessIsomorphismFromStandardConeObjectByRotationAxiom( f ),
    WitnessIsomorphismFromStandardConeObjectByInverseRotationAxiom( f ),
    WitnessIsomorphismFromStandardConeObjectByOctahedralAxiom( f, g, h ) ], IsIsomorphism );
#! true
#! @EndExample
