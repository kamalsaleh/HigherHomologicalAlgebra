# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildWeights" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( B );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> L := HochschildCohomologyOrFail( A, 1 );;
gap> R := CapCategory( L );;
gap> U := TensorUnit( R );;
gap> v := BasisOfExternalHom( U, L );;
gap> x := [ v[1], 2*v[3], v[2] ];;
gap> y := [ v[4], 2*v[6], v[5] ];;
gap> M := HochschildCohomologyOrFail( A, 2 );;
gap> action := GerstenhaberBracketOrFail( A, 1, 2 );;
gap> idM := IdentityMorphism( M );;
gap> rho := a -> PreCompose( [ LeftUnitorInverse( M ),
>     TensorProductOnMorphisms( a, idM ), action ] );;
gap> rhoX := List( x, rho );;
gap> rhoY := List( y, rho );;
gap> jointKernel := function( f, g )
>     return KernelEmbedding( UniversalMorphismIntoDirectSum(
>         R, [ M, M ], M, [ f, g ] ) );
> end;;
gap> weights := Cartesian( [ 2, 0, -2 ], [ 2, 0, -2 ] );;
gap> spaces := List( weights, w -> jointKernel(
>     rhoX[2] - w[1]*idM, rhoY[2] - w[2]*idM ) );;
gap> assemble := maps -> UniversalMorphismFromDirectSum( R, List( maps, Source ), M, maps );;
gap> List( spaces, s -> RankOfObject( Source( s ) ) );
[ 1, 1, 1, 1, 1, 1, 1, 1, 1 ]
gap> IsIsomorphism( assemble( spaces ) );
true
gap> cup := HochschildCupProductOrFail( A, 1, 1 );;
gap> vectors := List( Cartesian( x, y ), pair -> PreCompose(
>     TensorProductOnMorphisms( pair[1], pair[2] ), cup ) );;
gap> P := assemble( vectors );;
gap> IsIsomorphism( P ) and ForAll( [ 1 .. 9 ], i ->
>     IsLiftable( vectors[i], spaces[i] ) );
true
gap> highest := vectors[1];;
gap> line := jointKernel( rhoX[1], rhoY[1] );;
gap> RankOfObject( Source( line ) ) = 1 and IsLiftable( highest, line );
true
gap> Pinv := InverseForMorphisms( P );;
gap> matrices := List( Concatenation( rhoX, rhoY ), f -> PreCompose( [ P, f, Pinv ] ) );;
gap> W := 3 / R;;
gap> adj := rows -> MorphismConstructor( R, W, HomalgMatrix( rows, 3, 3, k ), W );;
gap> adE := adj( [ [ 0, 0, 0 ], [ -2, 0, 0 ], [ 0, 1, 0 ] ] );;
gap> adH := adj( [ [ 2, 0, 0 ], [ 0, 0, 0 ], [ 0, 0, -2 ] ] );;
gap> adF := adj( [ [ 0, -1, 0 ], [ 0, 0, 2 ], [ 0, 0, 0 ] ] );;
gap> triple := [ adE, adH, adF ];;
gap> expected := Concatenation(
>     List( triple, f -> TensorProductOnMorphisms( f, IdentityMorphism( W ) ) ),
>     List( triple, f -> TensorProductOnMorphisms( IdentityMorphism( W ), f ) ) );;
gap> ListN( matrices, expected, IsCongruentForMorphisms );
[ true, true, true, true, true, true ]
gap> STOP_TEST( "HochschildWeights", 1 );
