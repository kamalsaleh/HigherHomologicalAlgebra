# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Hochschild cohomology across a tilting mutation
#! Replace the third projective of the Kronecker square by the cone
#! of its approximation by two copies of the fourth projective.
#! The two collections embed into the full category on five objects.
#! Restriction goes from its cochains to the two smaller complexes.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
Q := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( Q );;
A := TensorProductOfAlgebroids( K, K );;
cmp := HochschildComparisonForLeftTiltingMutationOrFail( A, 3 );;
B := cmp.target;;
cmp.mutation.is_tilting and Length( cmp.mutation.components ) = 2;
#! true
sizes := T -> List( [ 0 .. 3 ], i -> RankOfObject( HochschildCochainComplexOrFail( T )[i] ) );;
List( [ A, cmp.ambient, B ], sizes );
#! [ [ 4, 32, 32, 0 ], [ 5, 97, 192, 96 ], [ 4, 80, 128, 48 ] ]
ForAll( [ cmp.left, cmp.right ], f -> IsWellDefined( f ) and IsQuasiIsomorphism( f ) );
#! true
mapsHH := cmp.maps;;
List( mapsHH, f -> RankOfObject( Source( f ) ) );
#! [ 1, 6, 9, 0 ]
ForAll( mapsHH, IsIsomorphism );
#! true
ForAll( [ 0 .. 3 ], i -> IsCongruentForMorphisms(
    PreCompose( CohomologyFunctorialAt( cmp.left, i ), mapsHH[i+1] ),
    CohomologyFunctorialAt( cmp.right, i ) ) );
#! true
#! @EndExample
#! Test equality of the bilinear morphisms on entire tensor products.
#! @Example
compatibleHH := function( operation, p, q, n )
    local a, b;
    a := operation( A, p, q );
    b := operation( B, p, q );
    return IsCongruentForMorphisms( PreCompose( a, mapsHH[n+1] ),
        PreCompose( TensorProductOnMorphisms( mapsHH[p+1], mapsHH[q+1] ), b ) );
end;;
compatibleHH( HochschildCupProductOrFail, 1, 1, 2 );
#! true
compatibleHH( GerstenhaberBracketOrFail, 1, 1, 1 );
#! true
compatibleHH( GerstenhaberBracketOrFail, 1, 2, 2 );
#! true
#! @EndExample
#! To transport a concrete class, lift through the left isomorphism
#! on cohomology, choose a cocycle on the union and restrict it on
#! both sides. The representatives can differ by coboundaries.
#! @Example
HH2 := HochschildCohomologyOrFail( A, 2 );;
direction := BasisOfExternalHom( TensorUnit( CapCategory( HH2 ) ), HH2 )[1];;
onUnion := Lift( direction, CohomologyFunctorialAt( cmp.left, 2 ) );;
cocycleHH := HochschildCocycleRepresentativeOrFail( cmp.ambient, 2, onUnion );;
classA := HochschildCohomologyClassOrFail( A, 2, PreCompose( cocycleHH, cmp.left[2] ) );;
classB := HochschildCohomologyClassOrFail( B, 2, PreCompose( cocycleHH, cmp.right[2] ) );;
IsCongruentForMorphisms( classA, direction ) and
    IsCongruentForMorphisms( classB, PreCompose( direction, mapsHH[3] ) );
#! true
IsZero( SecondOrderDeformationObstructionOrFail( B, classB ) );
#! true
compatibleHH( HochschildCupProductOrFail, 0, 2, 2 );
#! true
#! @EndExample
