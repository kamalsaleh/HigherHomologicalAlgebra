# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk DgAlgebraDisk
#! Start with a two-term complex $T^0\stackrel{d}{\longrightarrow}T^1$.
#! Add a generator $h^1:T^1\to T^0$ of degree $-1$ and impose
#! $D(h)=1_T$. In degree zero this says $dh^1=1_{T^0}$ and in
#! degree one it says $h^1d=1_{T^1}$. Thus the differential is an
#! isomorphism and we have presented a disk.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "T", [ 0, 1 ] ] ];;
morphisms := [ [ "h", [ "T", "T" ], -1, [ 1, 1 ] ] ];;
relations := [ [ "Differential( h ) - IdentityMorphism( T )" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations(
        objects, morphisms, relations );;
Differential( h ) = IdentityMorphism( T );
#! true
#! @EndExample
#! The endomorphism complex has one generator in each of degrees
#! $-1$ and $1$, namely $h$ and $d$. In degree zero we can act
#! independently on the two terms of $T$.
#! @BeginExample
alg := DgEndomorphismAlgebra( T );;
H := DgAlgebraComplex( alg );;
degrees := [ -1 .. 1 ];;
List( degrees, n -> RankOfObject( H[n] ) );
#! [ 1, 2, 1 ]
#! @EndExample
#! Regard the differential itself as a degree-one endomorphism.
#! Multiplying $h$ and $d$ in opposite orders gives the two projections
#! onto the terms of $T$. Their sum is the unit. In contrast, two
#! degree-one maps always multiply to zero since $H[2]=0$.
#! @BeginExample
d := DgCochainComplexMorphism( T, T, 1, [ T^0 ], 0 );;
one := DgAlgebraUnit( alg );;
mult := { p, q } -> DgAlgebraMultiplication( alg, p, q );;
tensor := TensorProductOnMorphisms;;
u := HomStructure( h )[0];;
v := HomStructure( d )[0];;
hd := PreCompose( tensor( u, v ), mult( -1, 1 ) );;
dh := PreCompose( tensor( v, u ), mult( 1, -1 ) );;
hd = HomStructure( PreCompose( h, d ) )[0] and hd + dh = one;
#! true
not IsZeroForMorphisms( hd ) and IsZeroForMorphisms( mult( 1, 1 ) );
#! true
#! @EndExample
#! The unit and Leibniz identities can be checked as equalities of
#! tensor maps, not just on the two elements above. The Hom range
#! here has a strict tensor product, so the two parenthesizations
#! in the associativity check have the same source.
#! @BeginExample
id := n -> IdentityMorphism( H[n] );;
ForAll( degrees, n -> PreCompose( tensor( one, id(n) ), mult( 0, n ) ) = LeftUnitor( H[n] ) );
#! true
ForAll( degrees, n -> PreCompose( tensor( id(n), one ), mult( n, 0 ) ) = RightUnitor( H[n] ) );
#! true
ForAll( degrees, p -> ForAll( degrees, q ->
    PreCompose( mult( p, q ), H^(p+q) ) =
    PreCompose( tensor( H^p, id(q) ), mult( p+1, q ) ) +
    (-1)^p * PreCompose( tensor( id(p), H^q ), mult( p, q+1 ) ) ) );
#! true
ForAll( degrees, p -> ForAll( degrees, q -> ForAll( degrees, r ->
    PreCompose( tensor( mult(p,q), id(r) ), mult( p+q, r ) ) =
    PreCompose( tensor( id(p), mult(q,r) ), mult( p, q+r ) ) ) ) );
#! true
#! @EndExample
#! Finally, $D(h)=1_T$ makes the unit a boundary. For every closed
#! endomorphism $z$ the Leibniz rule gives $D(hz)=z$, so all three
#! cohomology objects vanish.
#! @BeginExample
PreCompose( u, H^(-1) ) = one;
#! true
List( degrees, n -> RankOfObject( CohomologyAt( AsCochainComplex( H ), n ) ) );
#! [ 0, 0, 0 ]
#! @EndExample
#! @EndChunk
