# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section The perfect derived category of the dual numbers
#! A certificate is a quasi-isomorphism from a bounded complex of
#! projectives. Failure at a given depth is inconclusive in general.
#! The simple module here has an infinite periodic projective resolution.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgRingOfIntegers( 5 );;
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
C := PreSheaves( A : check_admissibility := true );;
U := 1 / Target( C );;
M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
D := DerivedCategoryByCochains( C );;
K := UnderlyingCategory( D );;
P := Source( EpimorphismFromProjectiveCoverObject( M ) );;
PerfectObjectOrFail( StalkFunctor( D, 0 )( M ), 2 ) = fail;
#! true
#! @EndExample
#! Add a disk of nonprojectives to force a change of representative.
#! The inverse functor lifts a roof against the two augmentations.
#! @Example
p := StalkFunctor( D, 0 )( P );;
disk := CreateComplex( K, [ IdentityMorphism( M ) ], -1 );;
obj := ObjectConstructor( D, DirectSum( [ UnderlyingCell( p ), disk ] ) );;
y := PerfectObjectOrFail( obj, 1 );;
per := PerfectDerivedCategory( C );;
CapCategory( y ) = per and IsWellDefined( y );
#! true
IsWellDefined( MinimalProjectiveRepresentativeOrFail( obj, 1 ) );
#! true
F := PerfectDerivedEquivalence( C );;
G := InversePerfectDerivedEquivalence( C );;
IsCongruentForMorphisms( G( IdentityMorphism( y ) ), IdentityMorphism( G( y ) ) );
#! true
IsIsomorphism( CounitOfPerfectDerivedEquivalence( C )( y ) );
#! true
IsIsomorphism( UnitOfPerfectDerivedEquivalence( C )( G( y ) ) );
#! true
IsIsomorphism( CommutativityNaturalTransformationWithShiftFunctor( G )( y ) );
#! true
z := PerfectObjectOrFail( p, 1 );;
IsWellDefined( StandardConeObject( IdentityMorphism( z ) ) );
#! true
ForAll( AuslanderReitenTriangleEndingInOrFail( z ), IsWellDefined );
#! true
#! @EndExample
#! Over this finite field CAP can decompose objects unconditionally.
#! Check the Serre comparison on the additive closure of the projective
#! stalk. This calculation alone makes no assertion about naturality on
#! all perfect complexes.
#! @Example
SerrePowerIsomorphismOrFail( z, 1, 0 ) <> fail;
#! true
#! @EndExample
