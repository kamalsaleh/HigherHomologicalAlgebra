# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, split, B, A, C, V, M, S, e, j, u, v
#@local t, a, b, eq, L, J, P, I

gap> LoadPackage( "StableCategories", false );;

gap> k := HomalgFieldOfRationals( );;
gap> eq := IsCongruentForMorphisms;;

# Distinct presentations avoid sharing a cached CAP category.
gap> for split in [ false, true ] do
>     if split then
>         B := k[PathCategory( FinQuiver( "split(s)[x:s->s]" ) )];
>     else
>         B := k[PathCategory( FinQuiver( "usual(u)[x:u->u]" ) )];
>     fi;
>     A := AlgebroidFromDataTables( B / [ B.x^2 ] );
>     C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );
>     if split then
>         AddSplitExactStructure( C );
>     else
>         AddExactStructureFromAbelianCategory( C );
>         AddFrobeniusStructure( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );
>     fi;
>     Finalize( C );
>     Assert( 0, IsExactCategory( C ) and IsFrobeniusCategory( C ) );
>     Assert( 0, CanCompute( C, "ExactPushout" ) and CanCompute( C, "ExactFiberProduct" ) );
>     V := 1 / Target( C );
>     M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );
>     # The nonsplit self-extension is short exact in the ambient abelian category.
>     e := EpimorphismFromProjectiveCoverObject( M );
>     j := KernelEmbedding( e );
>     Assert( 0, IsMonomorphism( j ) and IsEpimorphism( e ) );
>     Assert( 0, IsInflation( j ) = (not split) and IsDeflation( e ) = (not split) );
>     Assert( 0, IsConflationPair( j, e ) = (not split) );
>     Assert( 0, IsExactProjectiveObject( M ) = split and IsExactInjectiveObject( M ) = split );
>     Assert( 0, IsExactProjectiveObject( Source( e ) ) and IsExactInjectiveObject( Source( e ) ) );
>     Assert( 0, IsConflationPair( Opposite( e ), Opposite( j ) ) = (not split) );
>     j := InflationIntoSomeExactInjectiveObject( M );
>     e := DeflationFromSomeExactProjectiveObject( M );
>     Assert( 0, IsConflationPair( j, ExactCokernelProjection( j ) ) );
>     Assert( 0, IsConflationPair( ExactKernelEmbedding( e ), e ) );
>     Assert( 0, not IsConflationPair( IdentityMorphism( M ), IdentityMorphism( M ) ) );
>     Assert( 0, IsLiftableAlongDeflationFromSomeExactProjectiveObject( e ) );
>     Assert( 0, IsColiftableAlongInflationIntoSomeExactInjectiveObject( j ) );
>     Assert( 0, eq( PreCompose( LiftAlongDeflationFromSomeExactProjectiveObject( e ), e ), e ) );
>     Assert( 0, eq( PreCompose( j, ColiftAlongInflationIntoSomeExactInjectiveObject( j ) ), j ) );
>     u := InjectionOfFirstCofactorOfExactPushout( j, j );
>     v := InjectionOfSecondCofactorOfExactPushout( j, j );
>     Assert( 0, IsInflation( v ) and eq( PreCompose( j, u ), PreCompose( j, v ) ) );
>     t := UniversalMorphismFromExactPushout( j, j, u, v );
>     Assert( 0, eq( t, IdentityMorphism( ExactPushout( j, j ) ) ) );
>     a := ProjectionInFirstFactorOfExactFiberProduct( e, e );
>     b := ProjectionInSecondFactorOfExactFiberProduct( e, e );
>     Assert( 0, IsDeflation( b ) and eq( PreCompose( a, e ), PreCompose( b, e ) ) );
>     t := UniversalMorphismIntoExactFiberProduct( e, e, a, b );
>     Assert( 0, eq( t, IdentityMorphism( ExactFiberProduct( e, e ) ) ) );
>     # Both approximation systems are derived from the exact structure.
>     L := StableCategoryByClassOfLiftingObjects( C );
>     J := StableCategoryByClassOfColiftingObjects( C );
>     P := LiftingObject( M );
>     I := ColiftingObject( M );
>     Assert( 0, IsEqualForObjects( P, Source( e ) ) and IsEqualForObjects( I, Target( j ) ) );
>     Assert( 0, eq( MorphismFromLiftingObjectWithGivenLiftingObject( M, P ), e ) );
>     Assert( 0, eq( MorphismToColiftingObjectWithGivenColiftingObject( M, I ), j ) );
>     Assert( 0, eq( PreCompose( SectionOfMorphismFromLiftingObject( P ),
>         MorphismFromLiftingObject( P ) ), IdentityMorphism( P ) ) );
>     Assert( 0, eq( PreCompose( MorphismToColiftingObject( I ),
>         RetractionOfMorphismToColiftingObject( I ) ), IdentityMorphism( I ) ) );
>     Assert( 0, IsZeroForObjects( M / L ) = split and IsZeroForObjects( M / J ) = split );
>     Assert( 0, IsZeroForMorphisms( e / L ) and IsZeroForMorphisms( j / J ) );
>     S := StableCategoryOfFrobeniusCategory( C );
>     Assert( 0, IsZeroForObjects( M / S ) = split );
>     if split then
>         Assert( 0, IsEmpty( BasisOfExternalHom( M / S, M / S ) ) );
>     else
>         Assert( 0, Length( BasisOfExternalHom( M / S, M / S ) ) = 1 );
>     fi;
>     Assert( 0, IsZeroForObjects( StandardConeObject( IdentityMorphism( M / S ) ) ) );
> od;
