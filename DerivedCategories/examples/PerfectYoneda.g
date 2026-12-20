# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Perfect complexes as matrices over an admissible algebroid
#! For an admissible algebroid the representables form a complete
#! family of indecomposable projectives. On bounded complexes the
#! additive Yoneda functor therefore identifies the homotopy category
#! of formal sums with the perfect derived category. In general one
#! must allow direct summands of formal sums as well.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( B );;
C := PreSheaves( A : check_admissibility := true );;
F := PerfectYonedaEquivalence( C );;
G := InversePerfectYonedaEquivalence( C );;
K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
SourceOfFunctor( F ) = K and RangeOfFunctor( F ) = PerfectDerivedCategory( C );
#! true
x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], 0 );;
y := CreateComplex( K, [ AsAdditiveClosureMorphism( A.b ) ], 0 );;
eta := UnitOfPerfectYonedaEquivalence( C );;
eps := CounitOfPerfectYonedaEquivalence( C );;
#! @EndExample
#! The cover may reorder summands. Check naturality on an inclusion
#! and the first triangle identity in the category of roofs.
#! @Example
obj := DirectSum( [ y, x, x ] );;
i := InjectionOfCofactorOfDirectSumWithGivenDirectSum( [ y, x, x ], 2, obj );;
IsWellDefined( eta( obj ) ) and IsIsomorphism( eta( obj ) );
#! true
IsCongruentForMorphisms( PreCompose( i, eta( obj ) ), PreCompose( eta( x ), G( F( i ) ) ) );
#! true
IsCongruentForMorphisms( PreCompose( F( eta( x ) ), eps( F( x ) ) ), IdentityMorphism( F( x ) ) );
#! true
IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( F )( x ) );
#! true
#! @EndExample
#! The middle simple is not projective. Its lift tests the second
#! triangle identity on a genuine replacement.
#! @Example
D := DerivedCategoryByCochains( C );;
s := PerfectObjectOrFail( StalkFunctor( D, 0 )( SimpleObjects( C )[2] ), 1 );;
IsWellDefined( G( s ) ) and IsIsomorphism( eps( s ) );
#! true
IsCongruentForMorphisms( PreCompose( eta( G( s ) ), G( eps( s ) ) ), IdentityMorphism( G( s ) ) );
#! true
IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( G )( s ) );
#! true
#! @EndExample
