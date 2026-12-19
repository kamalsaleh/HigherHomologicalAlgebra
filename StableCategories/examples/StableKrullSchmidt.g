# SPDX-License-Identifier: GPL-2.0-or-later
#! @BeginChunk StableKrullSchmidt
#! Over $A=\mathbb{Q}[x]/(x^3)$ let $M$ be the simple module, $P$ its
#! projective cover and $N=\Omega M$ the kernel of the cover. The stable
#! image of $M\oplus N\oplus P\oplus M$ has two copies of $M$ and one
#! copy of $N$. The projective summand vanishes.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "StableCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "cubic(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^3 ] );;
C := PreSheaves( A : check_admissibility := true );;
M := SimpleObjects( C )[1];;
cover := EpimorphismFromProjectiveCoverObject( M );;
P := Source( cover );;
N := KernelObject( cover );;
S := StableCategoryOfFrobeniusCategory( C,
    MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );;
T := DirectSum( C, [ M, N, P, M ] );;
V := T / S;;
[ DimensionOfExternalHom( C, T, T ), DimensionOfExternalHom( S, V, V ) ];
#! [ 21, 9 ]
dec := KrullSchmidtDecompositionOfObject( S, V );;
summands := IndecomposableSummandsOfObject( S, V );;
projectors := ListN( dec[2], dec[1], { p, i } -> PreCompose( S, p, i ) );;
[ Length( summands ), IsCompleteFamilyOfPrimitiveOrthogonalIdempotentsOrFail( V, projectors ) ];
#! [ 3, true ]
# Both models have scalar stable endomorphisms. A nonzero composite
# through an indecomposable therefore identifies the corresponding model.
models := [ M / S, N / S ];;
List( models, x -> DimensionOfExternalHom( S, x, x ) );
#! [ 1, 1 ]
retract := { x, y } -> ForAny( BasisOfExternalHom( S, x, y ), f ->
    ForAny( BasisOfExternalHom( S, y, x ), g ->
        not IsZeroForMorphisms( S, PreCompose( S, f, g ) ) ) );;
List( models, x -> Number( summands, y -> retract( x, y ) ) );
#! [ 2, 1 ]
IndecomposableSummandsOfObject( P / S );
#! [ ]
# Verify the biproduct identities modulo projectives.
ids := [ 1 .. 3 ];;
entry := { i, j } -> PreCompose( S, dec[1][i], dec[2][j] );;
ForAll( ids, i -> ForAll( ids, j ->
    ( i = j and IsCongruentForMorphisms( S, entry( i, j ),
        IdentityMorphism( S, summands[i] ) ) ) or
    ( i <> j and IsZeroForMorphisms( S, entry( i, j ) ) ) ) );
#! true
IsCongruentForMorphisms( S,
    Sum( ids, i -> PreCompose( S, dec[2][i], dec[1][i] ) ),
    IdentityMorphism( S, V ) );
#! true
#! @EndExample
#! @EndChunk
