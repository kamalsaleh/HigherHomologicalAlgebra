# SPDX-License-Identifier: GPL-2.0-or-later
#! @BeginChunk TiltingA3
#! In the bounded homotopy category of the additive closure of the path
#! algebroid of $1\to 2\to 3$, put the first arrow in degrees $-1,0$.
#! @Example
LoadPackage( "HomotopyCategories", false );;
k := HomalgFieldOfRationals( );;
A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )] );;
D := AdditiveClosure( A );;
K := HomotopyCategoryByCochains( D );;
P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
stalks := CreateStrongExceptionalSequence( P );;
mutation := LeftTiltingMutation( stalks, 1 );;
[ Length( mutation.components ), mutation.is_tilting, mutation.replacement_index ];
#! [ 1, true, 2 ]
#! @EndExample
#! The path to the third stalk factors through the first arrow. The
#! approximation therefore uses only the second stalk. Its cone replaces
#! the first stalk and moves to position two in the exceptional ordering.
#! @Example
firstCone := mutation.replacement;;
seq := mutation.sequence;;
L := List( SetOfObjects( seq ), UnderlyingCell );;
IsStrongExceptionalSequenceOfObjects( L );
#! true
IsFullStrongExceptionalSequenceOrFail( seq );
#! true
B := AbstractionAlgebroid( seq );;
HomomorphismStructureOnObjectsRanks( B );
#! [ [ 1, 1, 1 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ]
#! @EndExample
#! The first stalk is absent from the sequence. Replacement writes it
#! as a complex over the new generators. The counit recovers the original
#! stalk, and the unit gives the inverse comparison after replacement.
#! @Example
F := ConvolutionFunctor( seq );;
G := ReplacementFunctor( seq );;
eta := UnitOfConvolutionReplacementAdjunction( seq );;
eps := CounitOfConvolutionReplacementAdjunction( seq );;
replacement := ApplyFunctor( G, P[1] );;
e := ApplyNaturalTransformation( eps, P[1] );;
u := ApplyNaturalTransformation( eta, replacement );;
IsIsomorphism( e ) and IsCongruentForMorphisms( PreCompose( u, ApplyFunctor( G, e ) ), IdentityMorphism( replacement ) );
#! true
#! @EndExample
#! Both functors carry a suspension comparison. The extension to triangles
#! composes the image of the connecting map with this comparison.
#! @Example
sigmaG := CommutativityNaturalTransformationWithShiftFunctor( G );;
IsIsomorphism( ApplyNaturalTransformation( sigmaG, P[1] ) );
#! true
triangle := StandardExactTriangle( BasisOfExternalHom( P[1], P[2] )[1] );;
imageTriangle := ApplyFunctor( ExtendFunctorToCategoryOfTriangles( G ), triangle );;
IsExactTriangle( imageTriangle^0, imageTriangle^1, imageTriangle^2 );
#! true
#! @EndExample
#! @EndChunk
