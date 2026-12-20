# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "MinimalComplex" );
gap> LoadPackage( "HomotopyCategories", false );;
gap> k := HomalgFieldOfRationals();;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,x)[a:u->v,b:v->w,c:w->x]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ), PreCompose( B.b, B.c ) ] );;
gap> D := AdditiveClosure( A );;
gap> a := AsAdditiveClosureMorphism( A.a );;
gap> b := AsAdditiveClosureMorphism( A.b );;
gap> c := AsAdditiveClosureMorphism( A.c );;
gap> v := Source( b );;
gap> w := Range( b );;
gap> id := IdentityMorphism( v );;
gap> d0 := UniversalMorphismIntoDirectSum( [ a, -2*a ] );;
gap> d1 := MorphismBetweenDirectSums( D, [ v, v ], [ [ 2*id, b ], [ id, b ] ], [ v, w ] );;
gap> d2 := UniversalMorphismFromDirectSum( [ ZeroMorphism( v, Range( c ) ), c ] );;
gap> K := HomotopyCategoryByCochains( D );;
gap> Y := CreateComplex( K, [ d0, d1, d2 ], 0 );;
gap> C := UnderlyingCell( Y );;
gap> [ IsWellDefined( C ), IsMinimalComplex( C ) ];
[ true, false ]
gap> M := MinimalComplex( C );;
gap> disk := ContractibleSummand( C );;
gap> [ IsMinimalComplex( M ), ObjectsSupport( disk ) ];
[ true, [ 1, 2 ] ]
gap> IsCongruentForMorphisms( M^1, (1/2)*b );
true
gap> dec := MinimalComplexDecompositionOrFail( C );;
gap> iM := dec[1][1];; iD := dec[1][2];;
gap> pM := dec[2][1];; pD := dec[2][2];;
gap> h := dec[3];;
gap> IsCongruentForMorphisms( PreCompose( pM, iM ) + PreCompose( pD, iD ), IdentityMorphism( C ) );
true
gap> ForAll( [ 0 .. 3 ], n -> IsCongruentForMorphisms(
>     PreCompose( h[n], C^(n-1) ) + PreCompose( C^n, h[n+1] ), PreCompose( pD[n], iD[n] ) ) );
true
gap> p := SimplifyObject_IsoFromInputObject( Y, infinity );;
gap> i := SimplifyObject_IsoToInputObject( Y, infinity );;
gap> IsEqualForObjects( SimplifyObject( Y, infinity ), MinimalComplex( Y ) );
true
gap> IsCongruentForMorphisms( PreCompose( p, i ), IdentityMorphism( Y ) );
true
gap> IsCongruentForMorphisms( PreCompose( i, p ), IdentityMorphism( MinimalComplex( Y ) ) );
true
gap> L := HomotopyCategoryByChains( D );;
gap> W := CreateComplex( L, [ d2, d1, d0 ], -1 );;
gap> IsMinimalComplex( UnderlyingCell( SimplifyObject( W, 1 ) ) );
true
gap> p := SimplifyObject_IsoFromInputObject( W, 1 );;
gap> i := SimplifyObject_IsoToInputObject( W, 1 );;
gap> IsWellDefined( p ) and IsWellDefined( i ) and IsOne( PreCompose( p, i ) ) and IsOne( PreCompose( i, p ) );
true
gap> STOP_TEST( "MinimalComplex", 1 );
