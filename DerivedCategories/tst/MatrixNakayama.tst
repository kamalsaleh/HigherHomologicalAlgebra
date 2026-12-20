# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "MatrixNakayama" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], 0 );;
gap> nu := MatrixNakayamaFunctorOrFail( C );;
gap> inv := InverseMatrixNakayamaFunctorOrFail( C );;
gap> ForAll( [ nu, inv ], F -> IsCongruentForMorphisms( F( IdentityMorphism( x ) ), IdentityMorphism( F( x ) ) ) );
true
gap> ForAll( [ inv( nu( x ) ), nu( inv( x ) ) ], y -> ForAny( BasisOfExternalHom( x, y ), IsIsomorphism ) );
true
gap> d := MatrixAlmostVanishingMorphismOrFail( C, x );;
gap> e := InverseMatrixAlmostVanishingMorphismOrFail( C, x );;
gap> ForAll( [ d, e ], f -> IsWellDefined( f ) and not IsZero( f ) );
true
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> C := PreSheaves( A : check_admissibility := true );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> p := StalkFunctor( K, 0 )( Source( AsAdditiveClosureMorphism( A.x ) ) );;
gap> f := BasisOfJacobsonRadicalOfEndomorphismAlgebra( p )[1];;
gap> nu := MatrixNakayamaFunctorOrFail( C );;
gap> inv := InverseMatrixNakayamaFunctorOrFail( C );;
gap> IsWellDefined( nu( f ) ) and not IsZero( inv( nu( f ) ) );
true
gap> d := MatrixAlmostVanishingMorphismOrFail( C, p );;
gap> e := InverseMatrixAlmostVanishingMorphismOrFail( C, p );;
gap> not IsZero( d ) and IsZero( PreCompose( f, d ) );
true
gap> not IsZero( e ) and IsZero( PreCompose( e, f ) );
true
gap> STOP_TEST( "MatrixNakayama", 1 );
