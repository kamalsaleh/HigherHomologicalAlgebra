# SPDX-License-Identifier: GPL-2.0-or-later
#@local C, B, D, a, S, q, s, b, d
gap> LoadPackage( "StableCategories", false );;
gap> LoadPackage( "FpLinearCategories", false );;
gap> START_TEST( "PartialSplitting.tst" );

# The second vertex has endomorphism ring M2(Q). Only a sum of copies
# of the first vertex is certified by the entry algorithm.
gap> C := CategoryOfRows( HomalgFieldOfRationals( ) );;
gap> B := AlgebroidFromDataTables( DataTablesOfLinearCategory( C, [ 1 / C, 2 / C ] ) );;
gap> D := AdditiveClosure( B );;
gap> a := AsAdditiveClosureObject( B.X1 );;
gap> S := StableCategory( D, IsZeroForMorphisms );;
gap> q := PreCompose( ProjectionInFactorOfDirectSum( D, [ a, a ], 1 ),
>     InjectionOfCofactorOfDirectSum( D, [ a, a ], 1 ) ) / S;;
gap> [ CanCompute( S, "IdempotentSplitting" ), CanCompute( S, "IdempotentSplittingOrFail" ) ];
[ false, true ]
gap> s := IdempotentSplittingOrFail( q );;
gap> IsOne( PreCompose( s[1], s[2] ) ) and
>     IsCongruentForMorphisms( S, PreCompose( s[2], s[1] ), q );
true
gap> d := KrullSchmidtDecompositionOfObjectOrFail( Source( q ) );;
gap> Length( d[1] ) = 2 and IsOne( Sum( ListN( d[2], d[1], { p, i } -> PreCompose( S, p, i ) ) ) );
true
gap> b := AsAdditiveClosureObject( B.X2 );;
gap> IdempotentSplittingOrFail( PrimitiveIdempotentsOfIdentity( b )[1] / S ) = fail;
true
gap> KrullSchmidtDecompositionOfObjectOrFail( b / S ) = fail;
true
gap> STOP_TEST( "PartialSplitting.tst", 1 );
