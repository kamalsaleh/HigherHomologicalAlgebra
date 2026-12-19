# SPDX-License-Identifier: GPL-2.0-or-later
#@local C, B, D, a, S, q, s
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
gap> [ CanCompute( S, "IdempotentSplitting" ), CanSplitIdempotents( D, UnderlyingCell( Source( q ) ) ) ];
[ false, true ]
gap> s := SplittingOfIdempotent( q );;
gap> IsOne( PreCompose( s.inclusion, s.projection ) ) and
>     IsCongruentForMorphisms( S, PreCompose( s.projection, s.inclusion ), q );
true
gap> STOP_TEST( "PartialSplitting.tst", 1 );
