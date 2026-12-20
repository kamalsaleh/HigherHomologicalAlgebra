# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The action of outer derivations on second Hochschild cohomology
#! We use the two commuting triples from the Kronecker tensor square
#! example. Order each triple E, H, F so its weights decrease.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( B );;
A := TensorProductOfAlgebroids( K, K );;
L := HochschildCohomologyOrFail( A, 1 );;
R := CapCategory( L );;
U := TensorUnit( R );;
v := BasisOfExternalHom( U, L );;
x := [ v[1], 2*v[3], v[2] ];;
y := [ v[4], 2*v[6], v[5] ];;
M := HochschildCohomologyOrFail( A, 2 );;
action := GerstenhaberBracketOrFail( A, 1, 2 );;
idM := IdentityMorphism( M );;
rho := a -> PreCompose( [ LeftUnitorInverse( M ),
    TensorProductOnMorphisms( a, idM ), action ] );;
rhoX := List( x, rho );;
rhoY := List( y, rho );;
#! @EndExample
#! The kernel of the map into the direct sum imposes both
#! eigenvalue equations simultaneously. An invertible sum of
#! embeddings certifies that these weights exhaust the module.
#! @Example
jointKernel := function( f, g )
    return KernelEmbedding( UniversalMorphismIntoDirectSum(
        R, [ M, M ], M, [ f, g ] ) );
end;;
weights := Cartesian( [ 2, 0, -2 ], [ 2, 0, -2 ] );;
spaces := List( weights, w -> jointKernel(
    rhoX[2] - w[1]*idM, rhoY[2] - w[2]*idM ) );;
assemble := maps -> UniversalMorphismFromDirectSum( R, List( maps, Source ), M, maps );;
List( spaces, s -> RankOfObject( Source( s ) ) );
#! [ 1, 1, 1, 1, 1, 1, 1, 1, 1 ]
IsIsomorphism( assemble( spaces ) );
#! true
#! @EndExample
#! Normalize each line by taking the mixed cup product. In particular
#! E in the first factor times E in the second gives a highest vector.
#! @Example
cup := HochschildCupProductOrFail( A, 1, 1 );;
vectors := List( Cartesian( x, y ), pair -> PreCompose(
    TensorProductOnMorphisms( pair[1], pair[2] ), cup ) );;
P := assemble( vectors );;
IsIsomorphism( P ) and ForAll( [ 1 .. 9 ], i ->
    IsLiftable( vectors[i], spaces[i] ) );
#! true
highest := vectors[1];;
line := jointKernel( rhoX[1], rhoY[1] );;
RankOfObject( Source( line ) ) = 1 and IsLiftable( highest, line );
#! true
#! @EndExample
#! In the row convention the ith row is the image of vector i.
#! Compare all six matrices with the two adjoint actions.
#! @Example
Pinv := InverseForMorphisms( P );;
matrices := List( Concatenation( rhoX, rhoY ), f -> PreCompose( [ P, f, Pinv ] ) );;
W := 3 / R;;
adj := rows -> MorphismConstructor( R, W, HomalgMatrix( rows, 3, 3, k ), W );;
adE := adj( [ [ 0, 0, 0 ], [ -2, 0, 0 ], [ 0, 1, 0 ] ] );;
adH := adj( [ [ 2, 0, 0 ], [ 0, 0, 0 ], [ 0, 0, -2 ] ] );;
adF := adj( [ [ 0, -1, 0 ], [ 0, 0, 2 ], [ 0, 0, 0 ] ] );;
triple := [ adE, adH, adF ];;
expected := Concatenation(
    List( triple, f -> TensorProductOnMorphisms( f, IdentityMorphism( W ) ) ),
    List( triple, f -> TensorProductOnMorphisms( IdentityMorphism( W ), f ) ) );;
ListN( matrices, expected, IsCongruentForMorphisms );
#! [ true, true, true, true, true, true ]
#! @EndExample
