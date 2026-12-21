# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A tilting complex with nonzero boundaries
#! Add the contractible disk on A to the shifted simples. Check both quasi-isomorphisms, the two algebra maps and the products in the homotopy category.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
k := HomalgFieldOfRationals( );;
F := k[ PathCategory( FinQuiver( "q(a,b)[x:a->b]" ) ) ];;
P := AdditiveClosure( F );;
dg := DgCochainComplexCategory( P );;
A := F.a / P;;
B := F.b / P;;
x := F.x / P;;
a := DgCochainComplex( dg, [ x ], -1 );;
b := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( A ) ], -1 );;
disk := DgCochainComplex( dg, [ IdentityMorphism( A ) ], -1 );;
T := AsDgCochainComplex( DirectSum( List( [ a, b, disk ], AsCochainComplex ) ) );;
alg := DgEndomorphismAlgebra( T );;
zig := DgFormalityZigzagOrFail( alg );;
zig <> fail;
#! true
inc := zig[1];;
pi := zig[2];;
C := Range( inc );;
trunc := Source( inc );;
Source( pi ) = trunc and CohomologySupport( C ) = [ 0 ];
#! true
ForAll( zig, IsWellDefinedForMorphisms );
#! true
ForAll( zig, IsQuasiIsomorphism );
#! true
U := Source( DgAlgebraUnit( alg ) );;
dim := V -> Length( BasisOfExternalHom( U, V ) );;
List( [ -1 .. 1 ], n -> dim( C[n] ) ) = [ 3, 12, 6 ];
#! true
dim( trunc[0] ) = 6 and dim( CoboundariesAt( C, 0 ) ) = 3;
#! true
dim( Range( pi )[0] ) = 3 and not IsIsomorphism( pi[0] );
#! true
PreCompose( trunc^(-1), inc[0] ) = C^(-1);
#! true
IsZeroForMorphisms( PreCompose( trunc^(-1), pi[0] ) );
#! true
unit := DgTruncationUnit( alg );;
PreCompose( unit, inc[0] ) = DgAlgebraUnit( alg );
#! true
PreCompose( unit, pi[0] ) = DgH0Unit( alg );
#! true
tensor := TensorProductOnMorphisms;;
mul := { p, q } -> DgTruncationMultiplication( alg, p, q );;
degrees := [ -1 .. 1 ];;
ForAll( degrees, p -> ForAll( degrees, q ->
    PreCompose( mul( p, q ), inc[p+q] ) =
    PreCompose( tensor( inc[p], inc[q] ), DgAlgebraMultiplication( alg, p, q ) ) ) );
#! true
mu := DgH0Multiplication( alg );;
PreCompose( mul( 0, 0 ), pi[0] ) = PreCompose( tensor( pi[0], pi[0] ), mu );
#! true
mu = DgCohomologyCompositionMorphism( T, T, T, 0, 0 );
#! true
DgH0Unit( alg ) = DgHomCohomologyClass( IdentityMorphism( T ) );
#! true
ForAll( degrees, p -> ForAll( degrees, q ->
    ( p = 0 and q = 0 ) or IsZeroForMorphisms( PreCompose( mul( p, q ), pi[p+q] ) ) ) );
#! true
Q := ProjectionOntoDgHomotopyCategory( dg );;
KT := ApplyFunctor( Q, AsCochainComplex( T ) );;
alpha := DgHomCohomologyIsomorphism( T, T, 0 );;
basis := BasisOfExternalHom( KT, KT );;
coords := f -> PreCompose( HomStructure( f ), InverseForMorphisms( alpha ) );;
ForAll( basis, f -> ForAll( basis, g ->
    PreCompose( tensor( coords( f ), coords( g ) ), mu ) = coords( PreCompose( f, g ) ) ) );
#! true
#! @EndExample
