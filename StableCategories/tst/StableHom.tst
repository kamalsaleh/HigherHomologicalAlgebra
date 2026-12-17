# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, B, A, C, V, M, P, Z, i, p, e, S
#@local X, Y, q, r, h, v, f, g, eq, encode, decode

gap> LoadPackage( "StableCategories", false );;

gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "stableHom(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
gap> AddExactStructureFromAbelianCategory( C );
gap> AddFrobeniusStructure( C, MonomorphismIntoInjectiveEnvelopeObject, EpimorphismFromProjectiveCoverObject );
gap> Finalize( C );;
gap> V := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );;
gap> P := Source( DeflationFromSomeExactProjectiveObject( M ) );;
gap> Z := DirectSum( [ M, P ] );;
gap> i := InjectionOfCofactorOfDirectSum( [ M, P ], 1 );;
gap> p := ProjectionInFactorOfDirectSum( [ M, P ], 1 );;
gap> e := PreCompose( p, i );;
gap> eq := IsCongruentForMorphisms;;
gap> encode := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure;;
gap> decode := InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism;;
gap> Length( BasisOfExternalHom( Z, Z ) ) = 5 and not eq( e, IdentityMorphism( Z ) );
true
gap> for S in [ StableCategoryByClassOfLiftingObjects( C ), StableCategoryByClassOfColiftingObjects( C ),
>            StableCategoryOfFrobeniusCategory( C ) ] do
>     X := Z / S;
>     Y := M / S;
>     q := StableHomProjection( X, X );
>     r := StableHomRelation( X, X );
>     Assert( 0, IsEpimorphism( q ) and IsZeroForMorphisms( PreCompose( r, q ) ) );
>     Assert( 0, IsEqualForObjects( Target( q ), HomomorphismStructureOnObjects( X, X ) ) );
>     Assert( 0, Length( BasisOfExternalHom( X, X ) ) = 1 );
>     v := encode( e / S );
>     Assert( 0, eq( v, encode( IdentityMorphism( X ) ) ) and eq( v, PreCompose( encode( e ), q ) ) );
>     Assert( 0, eq( decode( X, X, v ), e / S ) and eq( encode( decode( X, X, v ) ), v ) );
>     # Contravariance in the first variable and covariance in the second.
>     f := i / S;
>     g := p / S;
>     h := HomomorphismStructureOnMorphisms( f, g );
>     Assert( 0, eq( PreCompose( q, h ), PreCompose( HomomorphismStructureOnMorphisms( i, p ),
>         StableHomProjection( Y, Y ) ) ) );
>     Assert( 0, eq( PreCompose( v, h ), encode( IdentityMorphism( Y ) ) ) );
>     Assert( 0, eq( PreCompose( h, HomomorphismStructureOnMorphisms( g, f ) ),
>         IdentityMorphism( Target( q ) ) ) );
> od;
