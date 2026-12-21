# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildDeformations" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> ReadPackage( "DerivedCategories", "examples/HochschildWeights.g" );;
gap> cochains := HochschildCochainComplexOrFail( A );;
gap> familyHH := InfinitesimalDeformationOrFail( A, P );;
gap> correction := familyHH.correction;;
gap> IsCongruentForMorphisms( HochschildCohomologyClassOrFail( A, 2, correction ), P ) and IsIsomorphism( P );
true
gap> IsZero( PreCompose( correction, cochains^2 ) );
true
gap> barHH := TensorBarResolutionOrFail( A );;
gap> List( [ 0 .. -LowerBound( barHH ) ], i -> Length( ObjectList( barHH[-i] ) ) );
[ 4, 12, 8 ]
gap> pairsHH := familyHH.pairs;;
gap> linearTerms := familyHH.linearTerms;;
gap> constantTerms := familyHH.constantTerms;;
gap> ForAll( [ 1 .. Length( pairsHH ) ], i ->
>     IsEqualForObjects( Range( constantTerms[i] ), Range( linearTerms[i] ) ) );
true
gap> parameterRow := t -> MorphismConstructor( R, U, HomalgMatrix( [ t ], 1, 9, k ), Source( P ) );;
gap> productsAt := t -> ListN( constantTerms, linearTerms,
>     { c, f } -> c + PreCompose( parameterRow( t ), f ) );;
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
