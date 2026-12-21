# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The triangular comparison for a tilting bimodule
#! Keep separate copies of the projectives and tilted summands.
#! The only mixed arrows go from projectives to tilted summands.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( Q );;
A := TensorProductOfAlgebroids( K, K );;
cmp := HochschildComparisonForLeftTiltingMutationOrFail( A, 3 );;
tri := HochschildTriangularComparisonOrFail( cmp.embeddings[1], cmp.embeddings[2] );;
List( [ cmp.ambient, tri.triangular ], T -> Length( SetOfObjects( T ) ) );
#! [ 5, 8 ]
List( [ 0 .. 4 ], i -> RankOfObject( Source( tri.left )[i] ) );
#! [ 8, 208, 600, 588, 192 ]
IsQuasiIsomorphism( tri.pullback );
#! true
IsCongruentForMorphisms( PreCompose( tri.pullback, tri.left ), cmp.left );
#! true
IsCongruentForMorphisms( PreCompose( tri.pullback, tri.right ), cmp.right );
#! true
List( [ 1 .. Length( cmp.maps ) ], i -> IsCongruentForMorphisms( cmp.maps[i], tri.maps[i] ) );
#! [ true, true, true, true ]
IsZero( Source( Last( tri.maps ) ) ) and IsZero( Range( Last( tri.maps ) ) );
#! true
#! @EndExample
