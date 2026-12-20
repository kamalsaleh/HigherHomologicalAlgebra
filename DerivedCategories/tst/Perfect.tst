# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "Perfect" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgRingOfIntegers( 5 );;
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> U := 1 / Target( C );;
gap> M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
gap> D := DerivedCategoryByCochains( C );;
gap> K := UnderlyingCategory( D );;
gap> P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
gap> PerfectObjectOrFail( StalkFunctor( D, 0 )( M ), 2 ) = fail;
true
gap> p := StalkFunctor( D, 0 )( P );;
gap> disk := CreateComplex( K, [ IdentityMorphism( M ) ], -1 );;
gap> obj := ObjectConstructor( D, DirectSum( [ UnderlyingCell( p ), disk ] ) );;
gap> y := PerfectObjectOrFail( obj, 1 );;
gap> per := PerfectDerivedCategory( C );;
gap> CapCategory( y ) = per and IsWellDefined( y );
true
gap> IsWellDefined( MinimalProjectiveRepresentativeOrFail( obj, 1 ) );
true
gap> F := PerfectDerivedEquivalence( C );;
gap> G := InversePerfectDerivedEquivalence( C );;
gap> IsCongruentForMorphisms( G( IdentityMorphism( y ) ), IdentityMorphism( G( y ) ) );
true
gap> IsIsomorphism( CounitOfPerfectDerivedEquivalence( C )( y ) );
true
gap> IsIsomorphism( UnitOfPerfectDerivedEquivalence( C )( G( y ) ) );
true
gap> IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( G )( y ) );
true
gap> z := PerfectObjectOrFail( p, 1 );;
gap> IsWellDefined( StandardConeObject( IdentityMorphism( z ) ) );
true
gap> ForAll( AuslanderReitenTriangleEndingInOrFail( z ), IsWellDefined );
true
gap> SerrePowerIsomorphismOrFail( z, 1, 0 ) <> fail;
true
gap> STOP_TEST( "Perfect", 1 );
