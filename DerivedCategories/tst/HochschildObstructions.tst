# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildObstructions" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgRingOfIntegers( 2 );;
gap> B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z,d:u->w,e:u->z]" ) )];;
gap> A := AlgebroidFromDataTables( B / [ B.a*B.b, B.b*B.c, B.d*B.c ] );;
gap> C := HochschildCochainComplexOrFail( A );;
gap> H := HochschildCohomologyOrFail( A, 2 );;
gap> points := BasisOfExternalHom( TensorUnit( CapCategory( H ) ), H );;
gap> Length( points ) = 2 and RankOfObject( HochschildCohomologyOrFail( A, 3 ) ) = 1;
true
gap> family := InfinitesimalDeformationOrFail( A, IdentityMorphism( H ) );;
gap> IsOne( HochschildCohomologyClassOrFail( A, 2, family.correction ) );
true
gap> ForAll( points, t -> IsZero( SecondOrderDeformationObstructionOrFail( A, t ) ) );
true
gap> both := points[1] + points[2];;
gap> IsIsomorphism( SecondOrderDeformationObstructionOrFail( A, both ) );
true
gap> LinearDeformationAlgebroidOrFail( A, both ) = fail;
true
gap> specializations := List( points, t -> LinearDeformationAlgebroidOrFail( A, t ) );;
gap> productRanks := function( D )
>     local V, arrow;
>     V := SetOfObjects( D );
>     arrow := { i, j } -> BasisOfExternalHom( V[i], V[j] )[1];
>     return List( [ [ 1, 2, 3 ], [ 1, 3, 4 ] ], p ->
>         IsZero( PreCompose( arrow( p[1], p[2] ), arrow( p[2], p[3] ) ) ) );
> end;;
gap> Set( List( specializations, productRanks ) ) = Set( [ [ true, false ], [ false, true ] ] );
true
gap> K := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )] );;
gap> moduleHH := HochschildCohomologyModuleOrFail( K, 1 );;
gap> Dimension( moduleHH ) = 3 and LeftActingDomain( moduleHH ) = GF( 2 );
true
gap> STOP_TEST( "HochschildObstructions", 1 );
