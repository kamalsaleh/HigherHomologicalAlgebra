# SPDX-License-Identifier: GPL-2.0-or-later
#! @BeginChunk HomotopyKrullSchmidt
#! Over the rational path algebroid $u\to v$, put the row $(0,a,2a)$
#! in degrees zero and one. Splitting its primitive endomorphisms
#! recovers the two stalks in degree one and the complex $u\to v$.
#! We verify the splitting maps modulo homotopy.
#! @Example
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
D := AdditiveClosure( A );;
K := HomotopyCategoryByCochains( D );;
a := AsAdditiveClosureMorphism( A.a );;
u := Source( a );;
v := Range( a );;
r := UniversalMorphismIntoDirectSum( D, [ u, v, v ], u,
    [ ZeroMorphism( D, u, u ), a, 2*a ] );;
M := CreateComplex( K, [ r ], 0 );;
DimensionOfExternalHom( K, M, M );
#! 5
dec := KrullSchmidtDecompositionOfObjectOrFail( K, M );;
Assert( 0, dec <> fail );;
summands := List( dec[1], Source );;
projectors := ListN( dec[2], dec[1], { p, i } -> PreCompose( K, p, i ) );;
[ Length( summands ), IsCompleteFamilyOfPrimitiveOrthogonalIdempotentsOrFail( M, projectors ) ];
#! [ 3, true ]
ids := [ 1 .. 3 ];;
entry := { i, j } -> PreCompose( K, dec[1][i], dec[2][j] );;
ForAll( ids, i -> ForAll( ids, j ->
    ( i = j and IsCongruentForMorphisms( K, entry( i, j ),
        IdentityMorphism( K, summands[i] ) ) ) or
    ( i <> j and IsZeroForMorphisms( K, entry( i, j ) ) ) ) );
#! true
IsCongruentForMorphisms( K,
    Sum( ids, i -> PreCompose( K, dec[2][i], dec[1][i] ) ),
    IdentityMorphism( K, M ) );
#! true
models := [ CreateComplex( K, u, 1 ), CreateComplex( K, v, 1 ),
    CreateComplex( K, [ a ], 0 ) ];;
# Each model has scalar endomorphisms. A nonzero composite detects a retract.
retract := { x, y } -> ForAny( BasisOfExternalHom( K, x, y ), f ->
    ForAny( BasisOfExternalHom( K, y, x ), g ->
        not IsZeroForMorphisms( K, PreCompose( K, f, g ) ) ) );;
SortedList( List( models, x -> PositionProperty( summands, y -> retract( x, y ) ) ) );
#! [ 1, 2, 3 ]
# A contractible disk contributes no indecomposable summand.
disk := CreateComplex( K, [ IdentityMorphism( D, u ) ], 0 );;
KrullSchmidtDecompositionOfObjectOrFail( disk )[1];
#! [ ]
Length( KrullSchmidtDecompositionOfObjectOrFail( DirectSum( K, [ models[3], disk, models[3] ] ) )[1] );
#! 2
#! @EndExample
#! @EndChunk
