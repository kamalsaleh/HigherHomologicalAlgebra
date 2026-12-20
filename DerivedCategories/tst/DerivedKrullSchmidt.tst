# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "DerivedKrullSchmidt" );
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
gap> t := ShiftOfObject( s );;
gap> a := BasisOfExternalHom( s, t )[1];;
gap> summands := [ s, t ];;
gap> obj := DirectSum( summands );;
gap> i := InjectionOfCofactorOfDirectSum( summands, 1 );;
gap> j := InjectionOfCofactorOfDirectSum( summands, 2 );;
gap> p := ProjectionInFactorOfDirectSum( summands, 1 );;
gap> e := PreCompose( p, i + PreCompose( a, j ) );;
gap> IsIdempotent( e ) and not IsCongruentForMorphisms( e, PreCompose( p, i ) );
true
gap> not IsEqualForObjects( Source( DefiningPairOfMorphisms( e )[1] ), UnderlyingCell( obj ) );
true
gap> r := IdempotentSplitting( e );;
gap> ForAll( r, IsWellDefined );
true
gap> IsCongruentForMorphisms( PreCompose( r[1], r[2] ), IdentityMorphism( Source( r[1] ) ) );
true
gap> IsCongruentForMorphisms( PreCompose( r[2], r[1] ), e );
true
gap> dec := KrullSchmidtDecompositionOfObjectOrFail( obj );;
gap> Length( dec[1] ) = 2 and ForAll( dec[1], u -> DimensionOfExternalHom( Source( u ), Source( u ) ) = 1 );
true
gap> ForAll( [ 1, 2 ], n -> IsCongruentForMorphisms( PreCompose( dec[1][n], dec[2][n] ),
>     IdentityMorphism( Source( dec[1][n] ) ) ) );
true
gap> IsZero( PreCompose( dec[1][1], dec[2][2] ) ) and IsZero( PreCompose( dec[1][2], dec[2][1] ) );
true
gap> IsCongruentForMorphisms( Sum( ListN( dec[2], dec[1], PreCompose ) ), IdentityMorphism( obj ) );
true
gap> k := HomalgRingOfIntegers( 5 );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> U := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> D := DerivedCategoryByCochains( C );;
gap> K := UnderlyingCategory( D );;
gap> L := LocalizationFunctor( K );;
gap> p := EpimorphismFromProjectiveCoverObject( M );;
gap> c := CreateComplex( K, [ KernelEmbedding( p ) ], -1 );;
gap> b := StalkFunctor( K, 0 )( M );;
gap> q := CreateComplexMorphism( K, c, [ p ], 0, b );;
gap> z := StandardConeObject( q );;
gap> not IsZero( z ) and IsZero( L( z ) );
true
gap> KrullSchmidtDecompositionOfObject( L( z ) ) = [ [ ], [ ] ];
true
gap> obj := L( DirectSum( [ b, z ] ) );;
gap> dec := KrullSchmidtDecompositionOfObject( obj );;
gap> Length( dec[1] ) = 1 and IsCongruentForMorphisms(
>     PreCompose( dec[2][1], dec[1][1] ), IdentityMorphism( obj ) );
true
gap> STOP_TEST( "DerivedKrullSchmidt", 1 );
