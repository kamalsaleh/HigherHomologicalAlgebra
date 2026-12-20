# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "Gerstenhaber" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( B );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> L := HochschildCohomologyOrFail( A, 1 );;
gap> br := GerstenhaberBracketOrFail( A, 1, 1 );;
gap> R := CapCategory( L );;
gap> U := TensorUnit( R );;
gap> v := BasisOfExternalHom( U, L );;
gap> x := [ v[1], v[2], 2*v[3] ];;
gap> y := [ v[4], v[5], 2*v[6] ];;
gap> IsIsomorphism( UniversalMorphismFromDirectSum( R,
>     ListWithIdenticalEntries( 6, U ), L, Concatenation( x, y ) ) );
true
gap> lie := { a, b } -> PreCompose( TensorProductOnMorphisms( a, b ), br );;
gap> sl2 := t -> IsCongruentForMorphisms( lie( t[1], t[2] ), t[3] )
>     and IsCongruentForMorphisms( lie( t[3], t[1] ), 2*t[1] )
>     and IsCongruentForMorphisms( lie( t[3], t[2] ), -2*t[2] );;
gap> IsZero( br + PreCompose( Braiding( L, L ), br ) );
true
gap> sl2( x ) and sl2( y );
true
gap> ForAll( x, a -> ForAll( y, b -> IsZero( lie( a, b ) ) ) );
true
gap> cup := HochschildCupProductOrFail( A, 1, 1 );;
gap> action := GerstenhaberBracketOrFail( A, 1, 2 );;
gap> IsEpimorphism( cup ) and IsEpimorphism( action );
true
gap> idL := IdentityMorphism( L );;
gap> lhs := PreCompose( TensorProductOnMorphisms( idL, cup ), action );;
gap> first := TensorProductOnMorphisms( br, idL );;
gap> second := PreCompose( TensorProductOnMorphisms( Braiding( L, L ), idL ),
>     TensorProductOnMorphisms( idL, br ) );;
gap> IsCongruentForMorphisms( lhs, PreCompose( first + second, cup ) );
true
gap> IsZero( GerstenhaberBracketOrFail( A, 0, 1 ) );
true
gap> IsZero( GerstenhaberBracketOrFail( A, 2, 2 ) );
true
gap> STOP_TEST( "Gerstenhaber", 1 );
