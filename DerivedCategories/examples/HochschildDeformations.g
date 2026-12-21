# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Nine deformation parameters for the Kronecker tensor square
#! Use the mixed cup basis P from the weight decomposition. Lift it
#! through the quotient of cocycles and retain actual normalized cochains.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
ReadPackage( "DerivedCategories", "examples/HochschildWeights.g" );;
cochains := HochschildCochainComplexOrFail( A );;
familyHH := InfinitesimalDeformationOrFail( A, P );;
correction := familyHH.correction;;
IsCongruentForMorphisms( HochschildCohomologyClassOrFail( A, 2, correction ), P ) and IsIsomorphism( P );
#! true
IsZero( PreCompose( correction, cochains^2 ) );
#! true
#! @EndExample
#! The last bar level consists of pairs. There is no composable triple
#! of nonidentity basis arrows. Each correction has the same endpoints
#! as the original product and we keep identities unchanged. Hence every
#! associator vanishes identically, even for independent formal parameters.
#! @Example
barHH := TensorBarResolutionOrFail( A );;
List( [ 0 .. -LowerBound( barHH ) ], i -> Length( ObjectList( barHH[-i] ) ) );
#! [ 4, 12, 8 ]
pairsHH := familyHH.pairs;;
linearTerms := familyHH.linearTerms;;
constantTerms := familyHH.constantTerms;;
ForAll( [ 1 .. Length( pairsHH ) ], i ->
    IsEqualForObjects( Range( constantTerms[i] ), Range( linearTerms[i] ) ) );
#! true
#! @EndExample
#! Row j of each linear term is the coefficient of parameter j.
#! Evaluate the eight products at a rational parameter row.
#! @Example
parameterRow := t -> MorphismConstructor( R, U, HomalgMatrix( [ t ], 1, 9, k ), Source( P ) );;
productsAt := t -> ListN( constantTerms, linearTerms,
    { c, f } -> c + PreCompose( parameterRow( t ), f ) );;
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
