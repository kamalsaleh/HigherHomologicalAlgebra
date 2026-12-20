# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Derived Hom for a simple module of infinite projective dimension
#! The simple module over the dual numbers has a periodic projective
#! resolution. For bounded X and Y, truncate a resolution of X strictly
#! below both complexes, using a cokernel in the lowest retained degree.
#! Maps to Y and homotopies between them descend to that truncation.
#! Thus the homotopy category computes the derived Hom object using
#! only finitely many terms.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
C := PreSheaves( A : check_admissibility := true );;
U := 1 / Target( C );;
M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
D := DerivedCategoryByCochains( C );;
s := StalkFunctor( D, 0 )( M );;
List( [ -1 .. 3 ], i -> Length( BasisOfExternalHom( s, ShiftOfObjectByInteger( s, i ) ) ) );
#! [ 0, 1, 1, 1, 1 ]
IsZero( HomStructure( ZeroObject( D ), s ) ) and IsZero( HomStructure( s, ZeroObject( D ) ) );
#! true
#! @EndExample
#! The Yoneda square of a generator of the first extension group is
#! nonzero. Compute it both by composition and by applying the Hom
#! bifunctor to the identity of the intermediate object.
#! @Example
e := BasisOfExternalHom( s, ShiftOfObject( s ) )[1];;
t := ShiftOfMorphism( e );;
w := PreCompose( e, t );;
IsWellDefined( w ) and not IsZero( w );
#! true
IsCongruentForMorphisms( HomStructure( w ),
    PreCompose( HomStructure( IdentityMorphism( Range( e ) ) ), HomStructure( e, t ) ) );
#! true
IsCongruentForMorphisms( w, InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
    D, s, Range( w ), HomStructure( w ) ) );
#! true
IsCongruentForMorphisms( w, CoefficientsOfMorphism( w )[1] * BasisOfExternalHom( s, Range( w ) )[1] );
#! true
#! @EndExample
#! A contractible summand moves the denominator below both endpoints.
#! The roof acts by two, hence its actions in the two variables together
#! multiply the extension class by four.
#! @Example
K := UnderlyingCategory( D );;
disk := CreateComplex( K, [ IdentityMorphism( M ) ], -5 );;
p := ProjectionInFactorOfDirectSum( [ UnderlyingCell( s ), disk ], 1 );;
f := MorphismConstructor( s, [ p, 2 * p ], s );;
IsWellDefined( f ) and IsCongruentForMorphisms( HomStructure( f ), HomStructure( 2 * IdentityMorphism( s ) ) );
#! true
h := HomStructure( f, ShiftOfMorphism( f ) );;
IsCongruentForMorphisms( PreCompose( HomStructure( e ), h ), HomStructure( 4 * e ) );
#! true
#! @EndExample
