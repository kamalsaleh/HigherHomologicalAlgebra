# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Removing a contractible pair from the Kronecker square
#! Use two parallel arrows along every edge and commute each horizontal
#! arrow with each vertical arrow. There are no strings of length three.
#! Add a degree minus one arrow h with differential t parallel to the length-two paths.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
arrows := [ [ "a", [1,2], 0 ], [ "b", [1,2], 0 ], [ "c", [3,4], 0 ], [ "d", [3,4], 0 ],
            [ "u", [1,3], 0 ], [ "v", [1,3], 0 ], [ "w", [2,4], 0 ], [ "z", [2,4], 0 ] ];;
squares := [ [ "a", "w", "u", "c" ], [ "a", "z", "v", "c" ],
             [ "b", "w", "u", "d" ], [ "b", "z", "v", "d" ] ];;
rels := Concatenation( List( arrows, a -> [ "d", a[1], [] ] ),
    List( squares, s -> [ "zero", [ [ 1, s{[1,2]} ], [ -1, s{[3,4]} ] ] ] ) );;
A := PresentedDgCategory( [ "P", "Q", "R", "S" ],
    Concatenation( arrows, [ [ "h", [1,4], -1 ], [ "t", [1,4], 0 ] ] ),
    Concatenation( rels, [ [ "d", "h", [ [ 1, [ "t" ] ] ] ], [ "d", "t", [] ] ] ) );;
F := DgH0ProjectionFunctorOrFail( A );;
B := RangeOfFunctor( F );;
IsDgQuasiEquivalenceWithWitnesses( F, [] ) and DgHochschildRestrictionOrFail( F, 2 ) = fail;
#! true
maps := DgHochschildGraphMaps( F, 2 );;
ForAll( maps, IsWellDefinedForMorphisms );
#! true
alpha := DgHochschildTransportAtOrFail( F, 2, 1 );;
beta := DgHochschildTransportAtOrFail( F, 2, 2 );;
U := CategoryOfRowsObject( CapCategory( alpha ), 1 );;
L := BasisOfExternalHom( U, Source( alpha ) );; M := BasisOfExternalHom( U, Source( beta ) );;
[ Length( L ), Length( M ) ];
#! [ 6, 9 ]
tr := x -> PreCompose( x, alpha );; tr2 := x -> PreCompose( x, beta );;
cup := { D, x, y } -> DgHochschildCupProductOnCohomologyOrFail( D, 2, 1, x, 1, y );;
br := { D, x, n, y } -> DgGerstenhaberBracketOnCohomologyOrFail( D, 2, 1, x, n, y );;
ForAll( Cartesian( L, L ), t -> tr2( cup( A, t[1], t[2] ) ) = cup( B, tr( t[1] ), tr( t[2] ) ) );
#! true
ForAll( Cartesian( L, L ), t -> tr( br( A, t[1], 1, t[2] ) ) = br( B, tr( t[1] ), 1, tr( t[2] ) ) );
#! true
ForAll( Cartesian( L, M ), t -> tr2( br( A, t[1], 2, t[2] ) ) = br( B, tr( t[1] ), 2, tr2( t[2] ) ) );
#! true
K := Source( maps[1] );;
t := DgGenerator( A, "t" );;
path := PreCompose( DgGenerator( A, "a" ), DgGenerator( A, "w" ) );;
i := Position( DgHochschildBasisLabels( A, 2, 1 ), [ Source( t ), [ t ], path ] );;
f := BasisOfExternalHom( U, K[1] )[i];;
DgHochschildTransportCocycleOrFail( F, 2, 1, f ) = fail;
#! true
z := PreCompose( f, K^1 );;
pair := DgHochschildTransportCocycleOrFail( F, 2, 2, z );;
IsZeroForMorphisms( pair[1] ) and not IsZeroForMorphisms( pair[2] );
#! true
PreCompose( pair[2], Range( maps[1] )^1 ) =
    PreCompose( z, maps[1][2] ) - PreCompose( pair[1], maps[2][2] );
#! true
#! @EndExample
