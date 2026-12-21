# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Acyclic endomorphisms and negative products
#! The three-term split exact complex has a contractible identity. Its truncation still has a nonzero product of two maps of degree -1.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
U := Source( u );;
j := InjectionOfCofactorOfDirectSum( [ U, U ], 1 );;
r := ProjectionInFactorOfDirectSum( [ U, U ], 2 );;
contractible := DgCochainComplex( dg, [ j, r ], -1 );;
alg := DgEndomorphismAlgebra( contractible );;
zig := DgFormalityZigzagOrFail( alg );;
zig <> fail and ForAll( zig, IsQuasiIsomorphism );
#! true
inc := zig[1];;
pi := zig[2];;
C := Range( inc );;
trunc := Source( inc );;
CohomologySupport( C ) = [ ] and IsZeroForObjects( Range( pi )[0] );
#! true
LowerBound( trunc ) = -2 and UpperBound( trunc ) = 0;
#! true
trunc^(-2) = C^(-2) and inc[-2] = IdentityMorphism( C[-2] );
#! true
not IsZeroForMorphisms( DgTruncationMultiplication( alg, -1, -1 ) );
#! true
IsZeroForMorphisms( DgH0Unit( alg ) ) and IsZeroForMorphisms( DgH0Multiplication( alg ) );
#! true
#! @EndExample
