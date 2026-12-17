# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, A, C, L, J, R, Q, projectives, injectives

gap> LoadPackage( "StableCategories", false );;

gap> k := HomalgFieldOfRationals( );;
gap> A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(s,t)[a:s->t]" ) )] );;
gap> C := PreSheaves( A : check_admissibility := true, FinalizeCategory := false );;
gap> AddExactStructureFromAbelianCategory( C );
gap> AddDeflationFromSomeExactProjectiveObject( C, { cat, X } -> EpimorphismFromProjectiveCoverObject( X ) );
gap> AddInflationIntoSomeExactInjectiveObject( C, { cat, X } -> MonomorphismIntoInjectiveEnvelopeObject( X ) );
gap> Finalize( C );;

# The two quotients kill different indecomposables for the A2 quiver.
gap> L := StableCategoryByClassOfLiftingObjects( C, EpimorphismFromProjectiveCoverObject );;
gap> J := StableCategoryByClassOfColiftingObjects( C, MonomorphismIntoInjectiveEnvelopeObject );;
gap> projectives := IndecomposableProjectiveObjects( C );;
gap> injectives := IndecomposableInjectiveObjects( C );;
gap> ForAll( projectives, M -> IsZeroForObjects( M / L ) );
true
gap> ForAll( injectives, M -> IsZeroForObjects( M / J ) );
true
gap> Number( projectives, M -> IsZeroForObjects( M / J ) ) = 1;
true
gap> Number( injectives, M -> IsZeroForObjects( M / L ) ) = 1;
true

# No Frobenius assumption. Compare the installed systems with the callbacks.
gap> R := StableCategoryByClassOfLiftingObjects( C );;
gap> Q := StableCategoryByClassOfColiftingObjects( C );;
gap> Assert( 0, ForAll( Concatenation( projectives, injectives ), X ->
>     IsZeroForObjects( X / R ) = IsZeroForObjects( X / L ) and
>     IsZeroForObjects( X / Q ) = IsZeroForObjects( X / J ) and
>     IsLiftingObject( X ) = IsExactProjectiveObject( X ) and
>     IsColiftingObject( X ) = IsExactInjectiveObject( X ) ) );;
