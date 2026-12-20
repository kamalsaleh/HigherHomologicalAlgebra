# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "FiniteDerivedHom" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> U := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> D := DerivedCategoryByCochains( C );;
gap> s := StalkFunctor( D, 0 )( M );;
gap> List( [ -1 .. 3 ], i -> Length( BasisOfExternalHom( s, ShiftOfObjectByInteger( s, i ) ) ) );
[ 0, 1, 1, 1, 1 ]
gap> IsZero( HomStructure( ZeroObject( D ), s ) ) and IsZero( HomStructure( s, ZeroObject( D ) ) );
true
gap> e := BasisOfExternalHom( s, ShiftOfObject( s ) )[1];;
gap> t := ShiftOfMorphism( e );;
gap> w := PreCompose( e, t );;
gap> IsWellDefined( w ) and not IsZero( w );
true
gap> IsCongruentForMorphisms( HomStructure( w ),
>     PreCompose( HomStructure( IdentityMorphism( Range( e ) ) ), HomStructure( e, t ) ) );
true
gap> IsCongruentForMorphisms( w, InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
>     D, s, Range( w ), HomStructure( w ) ) );
true
gap> IsCongruentForMorphisms( w, CoefficientsOfMorphism( w )[1] * BasisOfExternalHom( s, Range( w ) )[1] );
true
gap> K := UnderlyingCategory( D );;
gap> disk := CreateComplex( K, [ IdentityMorphism( M ) ], -5 );;
gap> p := ProjectionInFactorOfDirectSum( [ UnderlyingCell( s ), disk ], 1 );;
gap> f := MorphismConstructor( s, [ p, 2 * p ], s );;
gap> IsWellDefined( f ) and IsCongruentForMorphisms( HomStructure( f ), HomStructure( 2 * IdentityMorphism( s ) ) );
true
gap> h := HomStructure( f, ShiftOfMorphism( f ) );;
gap> IsCongruentForMorphisms( PreCompose( HomStructure( e ), h ), HomStructure( 4 * e ) );
true
gap> STOP_TEST( "FiniteDerivedHom", 1 );
