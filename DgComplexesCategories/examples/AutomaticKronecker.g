# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section The Kronecker comparison from complexes alone
#! The two-term complex and a stalk determine the four vertices.
#! The two occurrences of the same stalk have different vertex tags.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
k := HomalgFieldOfRationals( );;
F := k[ PathCategory( FinQuiver( "q(p,q)[a:p->q,b:p->q]" ) ) ];;
P := AdditiveClosure( F );;
dg := DgCochainComplexCategory( P );;
p := F.p / P;; q := F.q / P;; a := F.a / P;; b := F.b / P;;
T := DgCochainComplex( dg, [ -UniversalMorphismFromDirectSum( [ a, b ] ) ], 0 );;
S := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( p ) ], 0 );;
C := DgTiltingCategoryOrFail( [ T, S ] );;
V := SetOfObjectsOfCategory( C );;
R := DgTiltingRealization( C );;
Length( V ) = 4 and V[1] <> V[4] and ApplyFunctor( R, V[1] ) = ApplyFunctor( R, V[4] );
#! true
B := { i, j } -> BasisOfExternalHom( V[i], V[j] );;
IsEmpty( B( 4, 1 ) ) and Length( B( 1, 4 ) ) = 1;
#! true
L := B( 1, 2 );; W := B( 3, 4 );; j := B( 2, 3 )[1];;
cols := Filtered( B( 1, 3 ), f -> DegreeOfHomogeneousMorphismOrFail( f ) = 0 );;
List( cols, DifferentialOfMorphism ) = List( L, f -> PreCompose( f, j ) );
#! true
ForAll( Cartesian( [1,2], [1,2] ), t ->
    IsZeroForMorphisms( PreCompose( cols[t[1]], W[t[2]] ) ) = ( t[1] <> t[2] ) );
#! true
ForAll( B( 1, 3 ), f -> RespectsDgStructureOnMorphism( R, f ) );
#! true
pair := DgTiltingEmbeddings( C );;
A := SourceOfFunctor( pair[1] );; D := SourceOfFunctor( pair[2] );;
phi := DgTiltingComparisonAtOrFail( C, 3, 1 );;
IsIsomorphism( phi );
#! true
U := CategoryOfRowsObject( CapCategory( phi ), 1 );;
arrows := E -> BasisOfExternalHom( SetOfObjectsOfCategory( E )[1], SetOfObjectsOfCategory( E )[2] );;
entry := { E, x, y } -> BasisOfExternalHom( U, DgHochschildCochains( E, 3 )[1] )[
    Position( DgHochschildBasisLabels( E, 3, 1 ), [ Source( x ), [ x ], y ] ) ];;
unit := { E, i, l } -> DgHochschildClassOrFail( E, 3, 1, entry( E, arrows( E )[i], arrows( E )[l] ) );;
ForAll( Cartesian( [1,2], [1,2] ), t ->
    PreCompose( unit( A, t[1], t[2] ), phi ) = -unit( D, t[2], t[1] ) );
#! true
#! @EndExample
