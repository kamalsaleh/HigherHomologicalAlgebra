# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Auslander-Reiten triangles of derived presheaves
#! For admissible algebroids the constructor checks projective resolutions
#! of the simple presheaves. By default it checks up to the number of
#! vertices. The optional GlobalDimensionBound changes the search limit
#! on first construction. Reaching the limit without a certificate
#! leaves the triangle operations unavailable.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgRingOfIntegers( 5 );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
C := PreSheaves( A : check_admissibility := true );;
D := DerivedCategoryByCochains( C : GlobalDimensionBound := 2 );;
S := StalkFunctor( D, 0 );;
x := S( SimpleObjects( C )[1] );;
r := AuslanderReitenTriangleEndingInOrFail( x );;
l := AuslanderReitenTriangleStartingInOrFail( x );;
ForAll( [ r, l ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) );
#! true
#! @EndExample
#! The ending triangle has x at its third vertex. CAP returns the
#! starting triangle in backward rotation, with x at the second vertex.
#! @Example
IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] );
#! true
IsEqualForObjects( Range( l[1] ), x ) and not IsZero( l[1] );
#! true
IsEqualForObjects( Source( r[1] ), AuslanderReitenTranslateOrFail( x ) );
#! true
IsEqualForObjects( Range( l[3] ), InverseAuslanderReitenTranslateOrFail( x ) );
#! true
IsCongruentForMorphisms( r[2], MinimalRightAlmostSplitMorphism( x ) );
#! true
IsCongruentForMorphisms( l[2], MinimalLeftAlmostSplitMorphism( x ) );
#! true
AuslanderReitenTriangleEndingInOrFail( DirectSum( [ x, x ] ) ) = fail;
#! true
AuslanderReitenTriangleStartingInOrFail( ZeroObject( D ) ) = fail;
#! true
#! @EndExample
#! A two-term complex of projectives with nonzero cohomology in
#! both degrees cannot be a shift of a stalk. Its ending triangle
#! uses the derived Nakayama functor on the differential.
#! @Example
P := List( SimpleObjects( C ), a -> Source( EpimorphismFromProjectiveCoverObject( a ) ) );;
d := BasisOfExternalHom( P[2], P[3] )[1];;
K := UnderlyingCategory( D );;
y := ObjectConstructor( D, CreateComplex( K, [ d ], -1 ) );;
ForAll( [ -1, 0 ], n -> not IsZero( CohomologyFunctor( D, n )( y ) ) );
#! true
t := AuslanderReitenTriangleEndingInOrFail( y );;
ForAll( t, IsWellDefined ) and not IsZero( t[3] ) and CallFuncList( IsExactTriangle, t );
#! true
#! @EndExample
#! The regular Kronecker module with arrows the identity and a nilpotent
#! Jordan block has a one-dimensional endomorphism radical. The two
#! almost vanishing maps annihilate this radical on opposite sides.
#! @Example
k := HomalgFieldOfRationals( );;
A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )] );;
C := PreSheaves( A : check_admissibility := true );;
D := DerivedCategoryByCochains( C );;
u := 1 / Target( C );;
v := DirectSum( [ u, u ] );;
n := PreCompose( ProjectionInFactorOfDirectSum( [ u, u ], 1 ), InjectionOfCofactorOfDirectSum( [ u, u ], 2 ) );;
m := CreatePreSheafByValues( C, Pair( [ v, v ], [ IdentityMorphism( v ), n ] ) );;
x := StalkFunctor( D, 0 )( m );;
rad := BasisOfJacobsonRadicalOfEndomorphismAlgebra( x );;
Length( rad ) = 1;
#! true
r := AuslanderReitenTriangleEndingInOrFail( x );;
l := AuslanderReitenTriangleStartingInOrFail( x );;
not IsZero( r[3] ) and IsZero( PreCompose( rad[1], r[3] ) );
#! true
not IsZero( l[1] ) and IsZero( PreCompose( l[1], rad[1] ) );
#! true
#! @EndExample
#! The simple over the dual numbers has infinite projective dimension.
#! @Example
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
C := PreSheaves( AlgebroidFromDataTables( B / [ B.x^2 ] ) : check_admissibility := true );;
D := DerivedCategoryByCochains( C );;
not CanCompute( D, "AuslanderReitenTriangleEndingInOrFail" ) and not CanCompute( D, "AuslanderReitenTriangleStartingInOrFail" );
#! true
#! @EndExample
