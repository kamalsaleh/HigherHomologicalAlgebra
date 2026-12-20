# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Splitting an idempotent represented by a roof
#! Let S be the simple module over the dual numbers. Its projective
#! dimension is infinite. A nonzero extension a from S to S[1] gives
#! the projector onto the graph of a in the direct sum of S and S[1].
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
t := ShiftOfObject( s );;
a := BasisOfExternalHom( s, t )[1];;
summands := [ s, t ];;
obj := DirectSum( summands );;
i := InjectionOfCofactorOfDirectSum( summands, 1 );;
j := InjectionOfCofactorOfDirectSum( summands, 2 );;
p := ProjectionInFactorOfDirectSum( summands, 1 );;
e := PreCompose( p, i + PreCompose( a, j ) );;
IsIdempotent( e ) and not IsCongruentForMorphisms( e, PreCompose( p, i ) );
#! true
not IsEqualForObjects( Source( DefiningPairOfMorphisms( e )[1] ), UnderlyingCell( obj ) );
#! true
#! @EndExample
#! Truncate a projective resolution below the apex of the roof and
#! the original complex. The lifted endomorphism splits up to homotopy.
#! Transport the two maps back and check both equations in the derived category.
#! @Example
r := IdempotentSplitting( e );;
ForAll( r, IsWellDefined );
#! true
IsCongruentForMorphisms( PreCompose( r[1], r[2] ), IdentityMorphism( Source( r[1] ) ) );
#! true
IsCongruentForMorphisms( PreCompose( r[2], r[1] ), e );
#! true
#! @EndExample
#! Over the rationals use the partial decomposition operation. Each
#! summand has a one-dimensional endomorphism algebra, hence is indecomposable.
#! @Example
dec := KrullSchmidtDecompositionOfObjectOrFail( obj );;
Length( dec[1] ) = 2 and ForAll( dec[1], u -> DimensionOfExternalHom( Source( u ), Source( u ) ) = 1 );
#! true
ForAll( [ 1, 2 ], n -> IsCongruentForMorphisms( PreCompose( dec[1][n], dec[2][n] ),
    IdentityMorphism( Source( dec[1][n] ) ) ) );
#! true
IsZero( PreCompose( dec[1][1], dec[2][2] ) ) and IsZero( PreCompose( dec[1][2], dec[2][1] ) );
#! true
IsCongruentForMorphisms( Sum( ListN( dec[2], dec[1], PreCompose ) ), IdentityMorphism( obj ) );
#! true
#! @EndExample
#! Over a finite field the total decomposition operation is available.
#! The cone of the augmentation of a nonsplit short exact sequence
#! is nonzero in the homotopy category but vanishes after localization.
#! Adding it to the simple stalk must leave just one summand.
#! @Example
k := HomalgRingOfIntegers( 5 );;
B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
C := PreSheaves( A : check_admissibility := true );;
U := 1 / Target( C );;
M := CreatePreSheafByValues( C, Pair( [ U ], [ ZeroMorphism( U, U ) ] ) );;
D := DerivedCategoryByCochains( C );;
K := UnderlyingCategory( D );;
L := LocalizationFunctor( K );;
p := EpimorphismFromProjectiveCoverObject( M );;
c := CreateComplex( K, [ KernelEmbedding( p ) ], -1 );;
b := StalkFunctor( K, 0 )( M );;
q := CreateComplexMorphism( K, c, [ p ], 0, b );;
z := StandardConeObject( q );;
not IsZero( z ) and IsZero( L( z ) );
#! true
KrullSchmidtDecompositionOfObject( L( z ) ) = [ [ ], [ ] ];
#! true
obj := L( DirectSum( [ b, z ] ) );;
dec := KrullSchmidtDecompositionOfObject( obj );;
Length( dec[1] ) = 1 and IsCongruentForMorphisms(
    PreCompose( dec[2][1], dec[1][1] ), IdentityMorphism( obj ) );
#! true
#! @EndExample
