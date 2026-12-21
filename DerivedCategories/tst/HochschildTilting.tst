# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildTilting" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( Q );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> cmp := HochschildComparisonForLeftTiltingMutationOrFail( A, 3 );;
gap> B := cmp.target;;
gap> cmp.mutation.is_tilting and Length( cmp.mutation.components ) = 2;
true
gap> sizes := T -> List( [ 0 .. 3 ], i -> RankOfObject( HochschildCochainComplexOrFail( T )[i] ) );;
gap> List( [ A, cmp.ambient, B ], sizes );
[ [ 4, 32, 32, 0 ], [ 5, 97, 192, 96 ], [ 4, 80, 128, 48 ] ]
gap> ForAll( [ cmp.left, cmp.right ], f -> IsWellDefined( f ) and IsQuasiIsomorphism( f ) );
true
gap> mapsHH := cmp.maps;;
gap> List( mapsHH, f -> RankOfObject( Source( f ) ) );
[ 1, 6, 9, 0 ]
gap> ForAll( mapsHH, IsIsomorphism );
true
gap> ForAll( [ 0 .. 3 ], i -> IsCongruentForMorphisms(
>     PreCompose( CohomologyFunctorialAt( cmp.left, i ), mapsHH[i+1] ),
>     CohomologyFunctorialAt( cmp.right, i ) ) );
true
gap> compatibleHH := function( operation, p, q, n )
>     local a, b;
>     a := operation( A, p, q );
>     b := operation( B, p, q );
>     return IsCongruentForMorphisms( PreCompose( a, mapsHH[n+1] ),
>         PreCompose( TensorProductOnMorphisms( mapsHH[p+1], mapsHH[q+1] ), b ) );
> end;;
gap> compatibleHH( HochschildCupProductOrFail, 1, 1, 2 );
true
gap> compatibleHH( GerstenhaberBracketOrFail, 1, 1, 1 );
true
gap> compatibleHH( GerstenhaberBracketOrFail, 1, 2, 2 );
true
gap> HH2 := HochschildCohomologyOrFail( A, 2 );;
gap> direction := BasisOfExternalHom( TensorUnit( CapCategory( HH2 ) ), HH2 )[1];;
gap> onUnion := Lift( direction, CohomologyFunctorialAt( cmp.left, 2 ) );;
gap> cocycleHH := HochschildCocycleRepresentativeOrFail( cmp.ambient, 2, onUnion );;
gap> classA := HochschildCohomologyClassOrFail( A, 2, PreCompose( cocycleHH, cmp.left[2] ) );;
gap> classB := HochschildCohomologyClassOrFail( B, 2, PreCompose( cocycleHH, cmp.right[2] ) );;
gap> IsCongruentForMorphisms( classA, direction ) and
>     IsCongruentForMorphisms( classB, PreCompose( direction, mapsHH[3] ) );
true
gap> IsZero( SecondOrderDeformationObstructionOrFail( B, classB ) );
true
gap> compatibleHH( HochschildCupProductOrFail, 0, 2, 2 );
true
gap> STOP_TEST( "HochschildTilting", 1 );
