# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildMorita" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( Q );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> cmp := HochschildComparisonForLeftTiltingMutationOrFail( A, 3 );;
gap> tri := HochschildTriangularComparisonOrFail( cmp.embeddings[1], cmp.embeddings[2] );;
gap> List( [ cmp.ambient, tri.triangular ], T -> Length( SetOfObjects( T ) ) );
[ 5, 8 ]
gap> List( [ 0 .. 4 ], i -> RankOfObject( Source( tri.left )[i] ) );
[ 8, 208, 600, 588, 192 ]
gap> IsQuasiIsomorphism( tri.pullback );
true
gap> IsCongruentForMorphisms( PreCompose( tri.pullback, tri.left ), cmp.left );
true
gap> IsCongruentForMorphisms( PreCompose( tri.pullback, tri.right ), cmp.right );
true
gap> List( [ 1 .. Length( cmp.maps ) ], i -> IsCongruentForMorphisms( cmp.maps[i], tri.maps[i] ) );
[ true, true, true, true ]
gap> IsZero( Source( Last( tri.maps ) ) ) and IsZero( Range( Last( tri.maps ) ) );
true
gap> STOP_TEST( "HochschildMorita", 1 );
