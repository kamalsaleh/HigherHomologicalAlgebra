# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "IntrinsicNakayama" );
gap> LoadPackage( "HomotopyCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
gap> A := AlgebroidFromDataTables( B );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> S := StalkFunctor( K, 0 );;
gap> a := S( AsAdditiveClosureMorphism( A.a ) );;
gap> b := S( AsAdditiveClosureMorphism( A.b ) );;
gap> nu := MatrixNakayamaFunctorOrFail( A );;
gap> inv := InverseMatrixNakayamaFunctorOrFail( A );;
gap> ForAll( [ nu, inv ], F -> IsWellDefined( F( a ) ) and not IsZero( F( a ) ) and
>     IsCongruentForMorphisms( F( PreCompose( a, b ) ), PreCompose( F( a ), F( b ) ) ) );
true
gap> x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], -1 );;
gap> r := PerfectYonedaAuslanderReitenComponent( A, x, 2 );;
gap> IsEmpty( r.unresolved ) and Length( r.vertices ) = 8 and Length( r.arrows ) = 8;
true
gap> Length( r.meshes ) = 6 and ForAll( r.meshes, m -> IsZero( Sum( List( m.terms, PreCompose ) ) ) );
true
gap> A := AlgebroidFromDataTables( B / [ PreCompose( B.a, B.b ) ] );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> x := CreateComplex( K, [ AsAdditiveClosureMorphism( A.a ) ], -1 );;
gap> nu := MatrixNakayamaFunctorOrFail( A );;
gap> inv := InverseMatrixNakayamaFunctorOrFail( A );;
gap> ForAll( [ nu, inv ], F -> IsWellDefined( F( x ) ) and
>     IsCongruentForMorphisms( F( IdentityMorphism( x ) ), IdentityMorphism( F( x ) ) ) );
true
gap> ForAll( [ [ nu, inv ], [ inv, nu ] ], pair -> ForAny( BasisOfExternalHom( x,
>     SimplifyObject( pair[2]( SimplifyObject( pair[1]( x ), 1 ) ), 1 ) ), IsIsomorphism ) );
true
gap> B := k[PathCategory( FinQuiver( "dual(o)[x:o->o]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.x^2 ] );;
gap> K := HomotopyCategoryByCochains( AdditiveClosure( A ) );;
gap> x := StalkFunctor( K, 0 )( Source( AsAdditiveClosureMorphism( A.x ) ) );;
gap> f := BasisOfJacobsonRadicalOfEndomorphismAlgebra( x )[1];;
gap> d := MatrixAlmostVanishingMorphismOrFail( A, x );;
gap> not IsZero( d ) and IsZero( PreCompose( f, d ) );
true
gap> STOP_TEST( "IntrinsicNakayama", 1 );
