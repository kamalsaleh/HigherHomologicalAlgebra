# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "PerfectYoneda" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> F := PerfectYonedaEquivalence( C );;
gap> G := InversePerfectYonedaEquivalence( C );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> SourceOfFunctor( F ) = K and RangeOfFunctor( F ) = PerfectDerivedCategory( C );
true
gap> x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], 0 );;
gap> y := CreateComplex( K, [ AsAdditiveClosureMorphism( A.b ) ], 0 );;
gap> eta := UnitOfPerfectYonedaEquivalence( C );;
gap> eps := CounitOfPerfectYonedaEquivalence( C );;
gap> obj := DirectSum( [ y, x, x ] );;
gap> i := InjectionOfCofactorOfDirectSumWithGivenDirectSum( [ y, x, x ], 2, obj );;
gap> IsWellDefined( eta( obj ) ) and IsIsomorphism( eta( obj ) );
true
gap> IsCongruentForMorphisms( PreCompose( i, eta( obj ) ), PreCompose( eta( x ), G( F( i ) ) ) );
true
gap> IsCongruentForMorphisms( PreCompose( F( eta( x ) ), eps( F( x ) ) ), IdentityMorphism( F( x ) ) );
true
gap> IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( F )( x ) );
true
gap> D := DerivedCategoryByCochains( C );;
gap> s := PerfectObjectOrFail( StalkFunctor( D, 0 )( SimpleObjects( C )[2] ), 1 );;
gap> IsWellDefined( G( s ) ) and IsIsomorphism( eps( s ) );
true
gap> IsCongruentForMorphisms( PreCompose( eta( G( s ) ), G( eps( s ) ) ), IdentityMorphism( G( s ) ) );
true
gap> IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( G )( s ) );
true
gap> STOP_TEST( "PerfectYoneda", 1 );
