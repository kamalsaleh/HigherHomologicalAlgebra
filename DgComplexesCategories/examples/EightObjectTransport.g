# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Two transports for the Kronecker square
#! Use two projectives and two tilted objects. The mixed differential
#! sends each column of the two-term complex to the corresponding arrow.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
arrows := [ [ "a", [1,2], 0 ], [ "b", [1,2], 0 ] ];;
rels := [ [ "d", "a", [] ], [ "d", "b", [] ] ];;
A := PresentedDgCategory( [ "P", "Q" ], arrows, rels );;
B := PresentedDgCategory( [ "T", "S" ], [ [ "u", [1,2], 0 ], [ "v", [1,2], 0 ] ],
    [ [ "d", "u", [] ], [ "d", "v", [] ] ] );;
mixed := [ [ "j", [2,3], 1 ], [ "x", [1,3], 0 ], [ "y", [1,3], 0 ], [ "e", [1,4], 0 ] ];;
quiver := Concatenation( arrows, mixed, [ [ "u", [3,4], 0 ], [ "v", [3,4], 0 ] ] );;
relations := Concatenation( rels, List( [ "j", "e", "u", "v" ], s -> [ "d", s, [] ] ),
    [ [ "d", "x", [ [ 1, [ "a", "j" ] ] ] ], [ "d", "y", [ [ 1, [ "b", "j" ] ] ] ],
      [ "zero", [ [ 1, [ "x", "u" ] ], [ -1, [ "e" ] ] ] ],
      [ "zero", [ [ 1, [ "y", "v" ] ], [ -1, [ "e" ] ] ] ] ],
    List( [ [ "x", "v" ], [ "y", "u" ], [ "j", "u" ], [ "j", "v" ] ], w -> [ "zero", [ [ 1, w ] ] ] ) );;
C := PresentedDgCategory( [ "P", "Q", "T", "S" ], quiver, relations );;
vertices := SetOfObjectsOfCategory( C );;
F := DgFullEmbeddingByBasisOrFail( A, C, vertices{[1,2]} );;
G := DgFullEmbeddingByBasisOrFail( B, C, vertices{[3,4]} );;
phi := DgMoritaComparisonAtOrFail( F, G, 3, 1 );;
U := CategoryOfRowsObject( CapCategory( phi ), 1 );;
edges := [ [ "a", [1,2], 0 ], [ "b", [1,2], 0 ], [ "c", [3,4], 0 ], [ "d", [3,4], 0 ],
           [ "u", [1,3], 0 ], [ "v", [1,3], 0 ], [ "w", [2,4], 0 ], [ "z", [2,4], 0 ] ];;
squares := [ [ "a", "w", "u", "c" ], [ "a", "z", "v", "c" ],
             [ "b", "w", "u", "d" ], [ "b", "z", "v", "d" ] ];;
square := sign -> PresentedDgCategory( [ "00", "01", "10", "11" ], edges,
    Concatenation( List( edges, a -> [ "d", a[1], [] ] ),
      List( squares, s -> [ "zero", [ [ 1, s{[1,2]} ], [ sign, s{[3,4]} ] ] ] ) ) );;
P := square( -1 );; Q := square( 1 );;
slice := { D, S, i } -> DgFullEmbeddingByBasisOrFail( D, S, SetOfObjectsOfCategory( S ){[1,i]} );;
h := slice( A, P, 2 );; k := slice( A, P, 3 );;
u := slice( B, Q, 2 );; v := slice( B, Q, 3 );;
from := DgHochschildSliceInverseOrFail( h, k, 2 );;
into := DgHochschildSliceInverseOrFail( u, v, 2 );;
alpha := PreCompose( PreCompose( InverseForMorphisms( from ), DirectSumFunctorial( [ phi, phi ] ) ), into );;
mu := DgHochschildMixedCupIsomorphismOrFail( h, k, 2 );;
nu := DgHochschildMixedCupIsomorphismOrFail( u, v, 2 );;
beta := PreCompose( PreCompose( InverseForMorphisms( mu ), TensorProductOnMorphisms( phi, phi ) ), nu );;
one := D -> DgHochschildClassOrFail( D, 2, 0, Sum( BasisOfExternalHom( U, DgHochschildCochains( D, 2 )[0] ) ) );;
gamma := PreCompose( InverseForMorphisms( one( P ) ), one( Q ) );;
ids := List( vertices, IdentityMorphism );;
tensor := DgTensorProduct;;
images := { i, j, a, b, s } -> [
    tensor( ids[i], a ), tensor( ids[i], b ), tensor( ids[j], a ), tensor( ids[j], b ),
    tensor( a, ids[i] ), tensor( b, ids[i] ), s * tensor( a, ids[j] ), s * tensor( b, ids[j] ) ];;
lp := images( 1, 2, DgGenerator( C, "a" ), DgGenerator( C, "b" ), 1 );;
rq := images( 3, 4, DgGenerator( C, "u" ), DgGenerator( C, "v" ), -1 );;
wrong := images( 3, 4, DgGenerator( C, "u" ), DgGenerator( C, "v" ), 1 );;
DgTriangularSquareEmbeddingsOrFail( vertices{[1,2]}, vertices{[3,4]}, P, Q, lp, wrong ) = fail;
#! true
pair := DgTriangularSquareEmbeddingsOrFail( vertices{[1,2]}, vertices{[3,4]}, P, Q, lp, rq );;
T := RangeOfFunctor( pair[1] );;
Length( SetOfObjectsOfCategory( T ) );
#! 8
List( [ 4, 5 ], p -> DgBarData( T, p ).complete );
#! [ false, true ]
direct := List( [0..2], n -> DgMoritaComparisonAtOrFail( pair[1], pair[2], 5, n ) );;
List( direct, f -> Length( BasisOfExternalHom( U, Source( f ) ) ) );
#! [ 1, 6, 9 ]
ListN( direct, [ gamma, alpha, beta ], { f, g } -> f = g );
#! [ true, true, true ]
#! @EndExample
