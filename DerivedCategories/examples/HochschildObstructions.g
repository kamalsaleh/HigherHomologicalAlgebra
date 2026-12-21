# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section A second-order obstruction in characteristic two
#! All products of two arrows vanish. The two available corrections
#! send (a,b) to d and (d,c) to e. Together they give a nonzero
#! associator on (a,b,c), although each alone gives an associative law.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgRingOfIntegers( 2 );;
B := k[PathCategory( FinQuiver( "q(u,v,w,z)[a:u->v,b:v->w,c:w->z,d:u->w,e:u->z]" ) )];;
A := AlgebroidFromDataTables( B / [ B.a*B.b, B.b*B.c, B.d*B.c ] );;
C := HochschildCochainComplexOrFail( A );;
H := HochschildCohomologyOrFail( A, 2 );;
points := BasisOfExternalHom( TensorUnit( CapCategory( H ) ), H );;
Length( points ) = 2 and RankOfObject( HochschildCohomologyOrFail( A, 3 ) ) = 1;
#! true
family := InfinitesimalDeformationOrFail( A, IdentityMorphism( H ) );;
IsOne( HochschildCohomologyClassOrFail( A, 2, family.correction ) );
#! true
ForAll( points, t -> IsZero( SecondOrderDeformationObstructionOrFail( A, t ) ) );
#! true
both := points[1] + points[2];;
IsIsomorphism( SecondOrderDeformationObstructionOrFail( A, both ) );
#! true
LinearDeformationAlgebroidOrFail( A, both ) = fail;
#! true
specializations := List( points, t -> LinearDeformationAlgebroidOrFail( A, t ) );;
productRanks := function( D )
    local V, arrow;
    V := SetOfObjects( D );
    arrow := { i, j } -> BasisOfExternalHom( V[i], V[j] )[1];
    return List( [ [ 1, 2, 3 ], [ 1, 3, 4 ] ], p ->
        IsZero( PreCompose( arrow( p[1], p[2] ), arrow( p[2], p[3] ) ) ) );
end;;
Set( List( specializations, productRanks ) ) = Set( [ [ true, false ], [ false, true ] ] );
#! true
K := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )] );;
moduleHH := HochschildCohomologyModuleOrFail( K, 1 );;
Dimension( moduleHH ) = 3 and LeftActingDomain( moduleHH ) = GF( 2 );
#! true
#! @EndExample
