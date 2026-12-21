# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildDeformations" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> ReadPackage( "DerivedCategories", "examples/HochschildWeights.g" );;
gap> dataHH := HH_BAR_DATA( A );;
gap> cochains := dataHH.complex;;
gap> quot := HH_BAR_PROJECTION( cochains, 2 );;
gap> reps := Lift( P, quot );;
gap> IsCongruentForMorphisms( PreCompose( reps, quot ), P ) and IsIsomorphism( P );
true
gap> correction := PreCompose( reps, CocyclesEmbeddingAt( cochains, 2 ) );;
gap> IsZero( PreCompose( correction, cochains^2 ) );
true
gap> List( dataHH.paths, Length );
[ 4, 12, 8 ]
gap> pairsHH := dataHH.paths[3];;
gap> linearTerms := List( [ 1 .. Length( pairsHH ) ], i -> PreCompose(
>     correction, ProjectionInFactorOfDirectSum( R, dataHH.terms[3], i ) ) );;
gap> constantTerms := List( pairsHH, s ->
>     InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure(
>         A, PreCompose( s.maps[1], s.maps[2] ) ) );;
gap> ForAll( [ 1 .. Length( pairsHH ) ], i ->
>     IsEqualForObjects( Range( constantTerms[i] ), Range( linearTerms[i] ) ) );
true
gap> productsAt := function( t )
>     local point;
>     point := MorphismConstructor( R, U, HomalgMatrix( [ t ], 1, 9, k ), Source( P ) );
>     return ListN( constantTerms, linearTerms, { c, f } -> c + PreCompose( point, f ) );
> end;;
gap> originHH := ListWithIdenticalEntries( 9, 0 );;
gap> ForAll( ListN( productsAt( originHH ), constantTerms, IsCongruentForMorphisms ), b -> b );
true
gap> specialized := productsAt( [ 1, 0, 0, 0, 0, 0, 0, 0, 0 ] );;
gap> ForAny( ListN( specialized, constantTerms, IsCongruentForMorphisms ), b -> not b );
true
gap> orbitRank := z -> RankOfObject( ImageObject( PreCompose(
>     TensorProductOnMorphisms( IdentityMorphism( L ), z ), action ) ) );;
gap> zHH := vectors[1] + vectors[5] + 2*vectors[9];;
gap> List( [ highest, vectors[5], zHH, zHH + vectors[3] + vectors[7] ], orbitRank );
[ 3, 4, 5, 6 ]
gap> STOP_TEST( "HochschildDeformations", 1 );
