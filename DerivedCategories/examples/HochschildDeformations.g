# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Nine deformation parameters for the Kronecker tensor square
#! Use the mixed cup basis P from the weight decomposition. Lift it
#! through the quotient of cocycles and retain actual normalized cochains.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
ReadPackage( "DerivedCategories", "examples/HochschildWeights.g" );;
dataHH := HH_BAR_DATA( A );;
cochains := dataHH.complex;;
quot := HH_BAR_PROJECTION( cochains, 2 );;
reps := Lift( P, quot );;
IsCongruentForMorphisms( PreCompose( reps, quot ), P ) and IsIsomorphism( P );
#! true
correction := PreCompose( reps, CocyclesEmbeddingAt( cochains, 2 ) );;
IsZero( PreCompose( correction, cochains^2 ) );
#! true
#! @EndExample
#! The last bar level consists of pairs. There is no composable triple
#! of nonidentity basis arrows. Each correction has the same endpoints
#! as the original product and we keep identities unchanged. Hence every
#! associator vanishes identically, even for independent formal parameters.
#! @Example
List( dataHH.paths, Length );
#! [ 4, 12, 8 ]
pairsHH := dataHH.paths[3];;
linearTerms := List( [ 1 .. Length( pairsHH ) ], i -> PreCompose(
    correction, ProjectionInFactorOfDirectSum( R, dataHH.terms[3], i ) ) );;
constantTerms := List( pairsHH, s ->
    InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure(
        A, PreCompose( s.maps[1], s.maps[2] ) ) );;
ForAll( [ 1 .. Length( pairsHH ) ], i ->
    IsEqualForObjects( Range( constantTerms[i] ), Range( linearTerms[i] ) ) );
#! true
#! @EndExample
#! Row j of each linear term is the coefficient of parameter j.
#! Evaluate the eight products at a rational parameter row.
#! @Example
productsAt := function( t )
    local point;
    point := MorphismConstructor( R, U, HomalgMatrix( [ t ], 1, 9, k ), Source( P ) );
    return ListN( constantTerms, linearTerms, { c, f } -> c + PreCompose( point, f ) );
end;;
originHH := ListWithIdenticalEntries( 9, 0 );;
ForAll( ListN( productsAt( originHH ), constantTerms, IsCongruentForMorphisms ), b -> b );
#! true
specialized := productsAt( [ 1, 0, 0, 0, 0, 0, 0, 0, 0 ] );;
ForAny( ListN( specialized, constantTerms, IsCongruentForMorphisms ), b -> not b );
#! true
#! @EndExample
#! Compare tangent spaces to the Lie algebra orbits in second cohomology.
#! Different ranks distinguish orbits. Equal ranks alone do not classify them.
#! @Example
orbitRank := z -> RankOfObject( ImageObject( PreCompose(
    TensorProductOnMorphisms( IdentityMorphism( L ), z ), action ) ) );;
zHH := vectors[1] + vectors[5] + 2*vectors[9];;
List( [ highest, vectors[5], zHH, zHH + vectors[3] + vectors[7] ], orbitRank );
#! [ 3, 4, 5, 6 ]
#! @EndExample
