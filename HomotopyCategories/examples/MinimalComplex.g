# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Cancelling a hidden contractible summand
#! Over the quiver u to v to w to x, impose ab = bc = 0.
#! Work in the additive closure, with rows indexing source summands.
#! @Example
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals();;
B := k[PathCategory( FinQuiver( "q(u,v,w,x)[a:u->v,b:v->w,c:w->x]" ) )];;
A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
D := AdditiveClosure( A );;
a := AsAdditiveClosureMorphism( A.a );;
b := AsAdditiveClosureMorphism( A.b );;
c := AsAdditiveClosureMorphism( A.c );;
v := Source( b );;
w := Range( b );;
id := IdentityMorphism( v );;
d0 := UniversalMorphismIntoDirectSum( [ a, -2*a ] );;
d1 := MorphismBetweenDirectSums( D, [ v, v ], [ [ 2*id, b ], [ id, b ] ], [ v, w ] );;
d2 := UniversalMorphismFromDirectSum( [ ZeroMorphism( v, Range( c ) ), c ] );;
K := HomotopyCategoryByCochains( D );;
Y := CreateComplex( K, [ d0, d1, d2 ], 0 );;
C := UnderlyingCell( Y );;
[ IsWellDefined( C ), IsMinimalComplex( C ) ];
#! [ true, false ]
#! @EndExample
#! The invertible entry 2 id splits off a disk on v in degrees 1 and 2.
#! The surviving entry is the Schur complement b - b/2.
#! @Example
M := MinimalComplex( C );;
disk := ContractibleSummand( C );;
[ IsMinimalComplex( M ), ObjectsSupport( disk ) ];
#! [ true, [ 1, 2 ] ]
IsCongruentForMorphisms( M^1, (1/2)*b );
#! true
dec := MinimalComplexDecompositionOrFail( C );;
iM := dec[1][1];; iD := dec[1][2];;
pM := dec[2][1];; pD := dec[2][2];;
h := dec[3];;
IsCongruentForMorphisms( PreCompose( pM, iM ) + PreCompose( pD, iD ), IdentityMorphism( C ) );
#! true
ForAll( [ 0 .. 3 ], n -> IsCongruentForMorphisms(
    PreCompose( h[n], C^(n-1) ) + PreCompose( C^n, h[n+1] ), PreCompose( pD[n], iD[n] ) ) );
#! true
#! @EndExample
#! In the homotopy category the minimal summand alone represents Y.
#! @Example
p := SimplifyObject_IsoFromInputObject( Y, infinity );;
i := SimplifyObject_IsoToInputObject( Y, infinity );;
IsEqualForObjects( SimplifyObject( Y, infinity ), MinimalComplex( Y ) );
#! true
IsCongruentForMorphisms( PreCompose( p, i ), IdentityMorphism( Y ) );
#! true
IsCongruentForMorphisms( PreCompose( i, p ), IdentityMorphism( MinimalComplex( Y ) ) );
#! true
#! @EndExample
#! The same cancellation works in homological grading.
#! @Example
L := HomotopyCategoryByChains( D );;
W := CreateComplex( L, [ d2, d1, d0 ], -1 );;
IsMinimalComplex( UnderlyingCell( SimplifyObject( W, 1 ) ) );
#! true
p := SimplifyObject_IsoFromInputObject( W, 1 );;
i := SimplifyObject_IsoToInputObject( W, 1 );;
IsWellDefined( p ) and IsWellDefined( i ) and IsOne( PreCompose( p, i ) ) and IsOne( PreCompose( i, p ) );
#! true
#! @EndExample
