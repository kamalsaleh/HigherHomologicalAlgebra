# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Auslander-Reiten triangles without finite global dimension
#! An ending triangle needs a bounded projective representative.
#! A starting triangle needs a bounded injective representative.
#! If the given terms do not suffice, the constructor option
#! <C>ARResolutionBound</C> controls how many degrees to extend beyond
#! the input before taking a good truncation. It defaults to the number
#! of vertices. Failure to find a certificate returns <C>fail</C> and
#! does not establish that no triangle exists.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
C := PreSheaves( AlgebroidFromDataTables( B / [ B.x^2 ] ) : check_admissibility := true );;
D := DerivedCategoryByCochains( C : ARResolutionBound := 1 );;
K := UnderlyingCategory( D );;
S := StalkFunctor( D, 0 );;
M := SimpleObjects( C )[1];;
P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
AuslanderReitenTriangleEndingInOrFail( S( M ) ) = fail;
#! true
AuslanderReitenTriangleStartingInOrFail( S( M ) ) = fail;
#! true
not ( HasIsCategoryWithRightSerreDuality( D ) and IsCategoryWithRightSerreDuality( D ) );
#! true
#! @EndExample
#! The dual numbers are symmetric. The projective stalk and the
#! two-term complex with differential multiplication by x have both
#! triangles. Both cohomology objects of the latter have infinite
#! projective dimension, so testing cohomology would miss this case.
#! @Example
a := BasisOfJacobsonRadicalOfEndomorphismAlgebra( P )[1];;
y := ObjectConstructor( D, CreateComplex( K, [ a ], -1 ) );;
ForAll( [ -1, 0 ], n -> not IsZero( CohomologyFunctor( D, n )( y ) ) );
#! true
for x in [ S( P ), y ] do
    r := AuslanderReitenTriangleEndingInOrFail( x );
    l := AuslanderReitenTriangleStartingInOrFail( x );
    Assert( 0, IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] ) );
    Assert( 0, IsEqualForObjects( Range( l[1] ), x ) and not IsZero( l[1] ) );
    Assert( 0, ForAll( [ r, l ], t -> ForAll( t, IsWellDefined ) and CallFuncList( IsExactTriangle, t ) ) );
od;
#! @EndExample
#! Add a contractible disk of simple modules. The representative now
#! contains nonprojective terms, but a finite truncation recovers a
#! projective model. The resulting triangle still ends at the original object.
#! @Example
disk := CreateComplex( K, [ IdentityMorphism( M ) ], -1 );;
x := ObjectConstructor( D, DirectSum( [ UnderlyingCell( S( P ) ), disk ] ) );;
r := AuslanderReitenTriangleEndingInOrFail( x );;
ForAll( r, IsWellDefined ) and IsEqualForObjects( Source( r[3] ), x ) and not IsZero( r[3] );
#! true
#! @EndExample
#! The two orientations can differ. Here the simple at v is injective
#! and its first syzygy is the periodic simple at u.
#! @Example
B := k[PathCategory( FinQuiver( "q(u,v)[x:u->u,a:u->v]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2, PreCompose( B.x, B.a ) ] );;
C := PreSheaves( A : check_admissibility := true );;
D := DerivedCategoryByCochains( C );;
M := SimpleObjects( C )[2];;
IsInjective( M ) and not IsProjective( M );
#! true
x := StalkFunctor( D, 0 )( M );;
AuslanderReitenTriangleEndingInOrFail( x ) = fail;
#! true
l := AuslanderReitenTriangleStartingInOrFail( x );;
ForAll( l, IsWellDefined ) and CallFuncList( IsExactTriangle, l );
#! true
#! @EndExample
