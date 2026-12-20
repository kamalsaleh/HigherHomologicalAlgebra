# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The Lie algebra of outer derivations of the Kronecker tensor square
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( B );;
A := TensorProductOfAlgebroids( K, K );;
L := HochschildCohomologyOrFail( A, 1 );;
br := GerstenhaberBracketOrFail( A, 1, 1 );;
R := CapCategory( L );;
U := TensorUnit( R );;
v := BasisOfExternalHom( U, L );;
x := [ v[1], v[2], 2*v[3] ];;
y := [ v[4], v[5], 2*v[6] ];;
IsIsomorphism( UniversalMorphismFromDirectSum( R,
    ListWithIdenticalEntries( 6, U ), L, Concatenation( x, y ) ) );
#! true
#! @EndExample
#! In the computed basis each triple is ordered E, F, H.
#! Together with skew symmetry the following checks determine all brackets.
#! @Example
lie := { a, b } -> PreCompose( TensorProductOnMorphisms( a, b ), br );;
sl2 := t -> IsCongruentForMorphisms( lie( t[1], t[2] ), t[3] )
    and IsCongruentForMorphisms( lie( t[3], t[1] ), 2*t[1] )
    and IsCongruentForMorphisms( lie( t[3], t[2] ), -2*t[2] );;
IsZero( br + PreCompose( Braiding( L, L ), br ) );
#! true
sl2( x ) and sl2( y );
#! true
ForAll( x, a -> ForAll( y, b -> IsZero( lie( a, b ) ) ) );
#! true
#! @EndExample
#! The action on degree two is determined by the derivation rule
#! since products of degree-one classes span degree two.
#! @Example
cup := HochschildCupProductOrFail( A, 1, 1 );;
action := GerstenhaberBracketOrFail( A, 1, 2 );;
IsEpimorphism( cup ) and IsEpimorphism( action );
#! true
idL := IdentityMorphism( L );;
lhs := PreCompose( TensorProductOnMorphisms( idL, cup ), action );;
first := TensorProductOnMorphisms( br, idL );;
second := PreCompose( TensorProductOnMorphisms( Braiding( L, L ), idL ),
    TensorProductOnMorphisms( idL, br ) );;
IsCongruentForMorphisms( lhs, PreCompose( first + second, cup ) );
#! true
IsZero( GerstenhaberBracketOrFail( A, 0, 1 ) );
#! true
IsZero( GerstenhaberBracketOrFail( A, 2, 2 ) );
#! true
#! @EndExample
