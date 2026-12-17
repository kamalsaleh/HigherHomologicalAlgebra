# SPDX-License-Identifier: GPL-2.0-or-later
#@local k, q, B, A, C, V, M, i, p, S, X, P
#@local f, T, u, v, L, J, a, b

gap> LoadPackage( "StableCategories", false );;

# The simple module over Q[x]/(x^2) has trivial loop action.
gap> k := HomalgFieldOfRationals( );;
gap> q := FinQuiver( "q(o)[x:o->o]" );;
gap> B := k[PathCategory( q )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> V := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ V ], [ ZeroMorphism( V, V ) ] ) );;
gap> i := MonomorphismIntoInjectiveEnvelopeObject;;
gap> p := EpimorphismFromProjectiveCoverObject;;
gap> S := StableCategoryOfFrobeniusCategory( C, i, p );;
gap> X := M / S;;
gap> P := Source( p( M ) ) / S;;
gap> f := IdentityMorphism( X );;
gap> not IsZeroForMorphisms( f );
true
gap> IsZeroForObjects( P );
true
gap> IsCongruentForMorphisms( ShiftOfMorphism( f ), IdentityMorphism( ShiftOfObject( X ) ) );
true
gap> IsCongruentForMorphisms( InverseShiftOfMorphism( f ), IdentityMorphism( InverseShiftOfObject( X ) ) );
true
gap> for a in [ -2, 0, 2 ] do
>     Assert( 0, IsCongruentForMorphisms( ShiftOfMorphismByInteger( f, a ),
>         IdentityMorphism( ShiftOfObjectByInteger( X, a ) ) ) );
> od;
gap> IsZeroForObjects( StandardConeObject( f ) );
true
gap> IsWellDefined( MorphismIntoStandardConeObject( f ) );
true
gap> IsWellDefined( MorphismFromStandardConeObject( f ) );
true
gap> Length( BasisOfExternalHom( X, X ) ) = 1;
true
gap> IsZeroForObjects( HomomorphismStructureOnObjects( X, P ) );
true
gap> IsWellDefined( HomomorphismStructureOnMorphisms( f, f ) );
true
gap> T := DirectSum( [ M, Source( p( M ) ) ] ) / S;;
gap> for u in [ [ UnitOfShiftAdjunction( T ), InverseOfUnitOfShiftAdjunction( T ) ],
>            [ InverseOfCounitOfShiftAdjunction( T ), CounitOfShiftAdjunction( T ) ] ] do
>     Assert( 0, IsCongruentForMorphisms( PreCompose( u ), IdentityMorphism( T ) ) );
>     Assert( 0, IsCongruentForMorphisms( PreCompose( Reversed( u ) ), IdentityMorphism( Target( u[1] ) ) ) );
> od;
gap> L := StableCategoryByClassOfLiftingObjects( C, p );;
gap> J := StableCategoryByClassOfColiftingObjects( C, i );;
gap> for a in [ L, J ] do
>     Assert( 0, IsZeroForMorphisms( i( M ) / a ) );
>     Assert( 0, not IsZeroForObjects( M / a ) );
>     Assert( 0, Length( BasisOfExternalHom( M / a, M / a ) ) = 1 );
> od;

# A square commuting only in the quotient. The left edge is zero
# and the right edge is the identity on the projective.
gap> a := i( M ) / S;;
gap> b := ZeroMorphism( X, X );;
gap> v := MorphismBetweenStandardConeObjects( a, b, IdentityMorphism( Target( a ) ), a );;
gap> IsWellDefined( v );
true
gap> IsZeroForMorphisms( v );
true
gap> not IsZeroForObjects( StandardConeObject( a ) );
true
gap> not IsZeroForObjects( StandardConeObject( b ) );
true
