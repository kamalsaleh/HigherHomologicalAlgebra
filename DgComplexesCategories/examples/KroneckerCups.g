# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The Kronecker tensor square
#! Use two parallel arrows along every edge and commute each horizontal
#! arrow with each vertical arrow. There are no strings of length three.
#! Extend both matrix actions to the four length-two paths by Leibniz.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
arrows := [ [ "a", [1,2], 0 ], [ "b", [1,2], 0 ], [ "c", [3,4], 0 ], [ "d", [3,4], 0 ],
            [ "u", [1,3], 0 ], [ "v", [1,3], 0 ], [ "w", [2,4], 0 ], [ "z", [2,4], 0 ] ];;
squares := [ [ "a", "w", "u", "c" ], [ "a", "z", "v", "c" ],
             [ "b", "w", "u", "d" ], [ "b", "z", "v", "d" ] ];;
rels := Concatenation( List( arrows, a -> [ "d", a[1], [] ] ),
    List( squares, s -> [ "zero", [ [ 1, s{[1,2]} ], [ -1, s{[3,4]} ] ] ] ) );;
C := PresentedDgCategory( [ "P", "Q", "R", "S" ], arrows, rels );;
K := DgHochschildCochains( C, 2 );;
U := CategoryOfRowsObject( UnderlyingCategory( CapCategory( K ) ), 1 );;
List( [0..2], n -> Length( BasisOfExternalHom( U, DgHochschildCohomologyAtOrFail( C, 2, n ) ) ) );
#! [ 1, 6, 9 ]
labels := DgHochschildBasisLabels( C, 2, 1 );;
B := BasisOfExternalHom( U, K[1] );;
g := List( arrows, a -> DgGenerator( C, a[1] ) );;
entry := { a, b } -> B[Position( labels, [ Source( a ), [ a ], b ] )];;
horizontal := { i, j } -> List( [7,8], k -> entry( PreCompose( g[i], g[k] ), PreCompose( g[j], g[k] ) ) );;
vertical := { i, j } -> List( [1,2], k -> entry( PreCompose( g[k], g[i+2] ), PreCompose( g[k], g[j+2] ) ) );;
edge := { i, j, paths } -> entry( g[i], g[j] ) + entry( g[i+2], g[j+2] ) + Sum( paths( i, j ) );;
cls := f -> DgHochschildClassOrFail( C, 2, 1, f );;
triple := { i, paths } -> List( [ edge( i+1, i, paths ), edge( i, i+1, paths ),
    edge( i, i, paths ) - edge( i+1, i+1, paths ) ], cls );;
L := triple( 1, horizontal );; R := triple( 5, vertical );;
RankMat( List( Concatenation( L, R ), CoefficientsOfMorphism ) );
#! 6
br := { x, y } -> DgGerstenhaberBracketOnCohomologyOrFail( C, 2, 1, x, 1, y );;
ForAll( [ L, R ], t -> br( t[1], t[2] ) = t[3] and br( t[3], t[1] ) = 2*t[1]
    and br( t[3], t[2] ) = -2*t[2] );
#! true
ForAll( Cartesian( L, R ), t -> IsZeroForMorphisms( br( t[1], t[2] ) ) );
#! true
cup := { x, y } -> DgHochschildCupProductOnCohomologyOrFail( C, 2, 1, x, 1, y );;
products := List( Cartesian( L, R ), t -> cup( t[1], t[2] ) );;
RankMat( List( products, CoefficientsOfMorphism ) );
#! 9
cup( R[1], L[1] ) = -products[1];
#! true
act := { x, y } -> DgGerstenhaberBracketOnCohomologyOrFail( C, 2, 1, x, 2, y );;
act( L[3], products[1] ) = 2*products[1] and act( R[3], products[1] ) = 2*products[1];
#! true
ForAll( Cartesian( L, L, R ), t -> act( t[1], cup( t[2], t[3] ) ) = cup( br( t[1], t[2] ), t[3] ) );
#! true
ForAll( Cartesian( R, L, R ), t -> act( t[1], cup( t[2], t[3] ) ) = cup( t[2], br( t[1], t[3] ) ) );
#! true
#! @EndExample
