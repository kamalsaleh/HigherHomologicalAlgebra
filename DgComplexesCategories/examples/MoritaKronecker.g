# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The Kronecker shifted simples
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
DgFullEmbeddingByBasisOrFail( A, C, vertices{[2,3]} ) = fail;
#! true
ForAll( [ F, G ], f -> IsWellDefinedForMorphisms( DgHochschildRestrictionOrFail( f, 3 ) ) );
#! true
DgMoritaComparisonAtOrFail( F, G, 2, 1 ) = fail;
#! true
maps := List( [0..3], n -> DgMoritaComparisonAtOrFail( F, G, 3, n ) );;
ForAll( maps, IsIsomorphism );
#! true
phi := maps[2];;
PreCompose( phi, DgMoritaComparisonAtOrFail( G, F, 3, 1 ) ) = IdentityMorphism( Source( phi ) );
#! true
U := CategoryOfRowsObject( CapCategory( phi ), 1 );;
entry := { D, a, b } -> BasisOfExternalHom( U, DgHochschildCochains( D, 3 )[1] )[
    Position( DgHochschildBasisLabels( D, 3, 1 ), [ Source( a ), [ a ], b ] ) ];;
left := List( [ "a", "b" ], name -> DgGenerator( A, name ) );;
right := List( [ "u", "v" ], name -> DgGenerator( B, name ) );;
unit := { D, a, b } -> DgHochschildClassOrFail( D, 3, 1, entry( D, a, b ) );;
ForAll( Cartesian( [1,2], [1,2] ), t ->
    PreCompose( unit( A, left[t[1]], left[t[2]] ), phi ) = -unit( B, right[t[2]], right[t[1]] ) );
#! true
f := entry( A, left[1], left[2] );;
lift := DgHochschildCocycleLiftOrFail( F, 3, 1, f );;
PreCompose( lift, DgHochschildRestrictionOrFail( F, 3 )[1] ) = f;
#! true
g := PreCompose( lift, DgHochschildRestrictionOrFail( G, 3 )[1] );;
DgHochschildClassOrFail( B, 3, 1, g ) = PreCompose( DgHochschildClassOrFail( A, 3, 1, f ), phi );
#! true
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
List( [ alpha, beta ], m -> Length( BasisOfExternalHom( U, Source( m ) ) ) );
#! [ 6, 9 ]
IsIsomorphism( alpha ) and IsIsomorphism( beta );
#! true
L := BasisOfExternalHom( U, Source( alpha ) );; M := BasisOfExternalHom( U, Source( beta ) );;
tr := x -> PreCompose( x, alpha );; tr2 := x -> PreCompose( x, beta );;
cup := { D, x, y } -> DgHochschildCupProductOnCohomologyOrFail( D, 2, 1, x, 1, y );;
br := { D, x, n, y } -> DgGerstenhaberBracketOnCohomologyOrFail( D, 2, 1, x, n, y );;
ForAll( Cartesian( L, L ), t -> tr2( cup( P, t[1], t[2] ) ) = cup( Q, tr( t[1] ), tr( t[2] ) ) );
#! true
ForAll( Cartesian( L, L ), t -> tr( br( P, t[1], 1, t[2] ) ) = br( Q, tr( t[1] ), 1, tr( t[2] ) ) );
#! true
ForAll( Cartesian( L, M ), t -> tr2( br( P, t[1], 2, t[2] ) ) = br( Q, tr( t[1] ), 2, tr2( t[2] ) ) );
#! true
one := D -> DgHochschildClassOrFail( D, 2, 0, Sum( BasisOfExternalHom( U, DgHochschildCochains( D, 2 )[0] ) ) );;
gamma := PreCompose( InverseForMorphisms( one( P ) ), one( Q ) );;
PreCompose( one( P ), gamma ) = one( Q ) and IsIsomorphism( gamma );
#! true
ForAll( [ P, Q ], D -> IsZeroForObjects( DgHochschildCohomologyAtOrFail( D, 2, 3 ) ) );
#! true
#! @EndExample
