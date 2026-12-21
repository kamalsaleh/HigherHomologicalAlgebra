# SPDX-License-Identifier: GPL-2.0-or-later
gap> START_TEST( "HochschildLieModules" );
gap> LoadPackage( "FunctorCategories", false );;
gap> LoadPackage( "DerivedCategories", false );;
gap> k := HomalgFieldOfRationals( );;
gap> B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
gap> K := AlgebroidFromDataTables( B );;
gap> A := TensorProductOfAlgebroids( K, K );;
gap> lieHH := HochschildCohomologyLieAlgebraOrFail( A );;
gap> moduleHH := HochschildCohomologyModuleOrFail( A, 2 );;
gap> IsIdenticalObj( LeftActingAlgebra( moduleHH ), lieHH );
true
gap> SemiSimpleType( lieHH ) = "A1 A1";
true
gap> List( [ lieHH, moduleHH, HochschildCohomologyModuleOrFail( A, 3 ) ], Dimension );
[ 6, 9, 0 ]
gap> actHH := a -> MatrixOfAction( Basis( moduleHH ), a );;
gap> basisHH := BasisVectors( Basis( lieHH ) );;
gap> rowsHH := EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( GerstenhaberBracketOrFail( A, 1, 2 ) ) );;
gap> Concatenation( List( basisHH, a -> TransposedMat( actHH( a ) ) ) ) = rowsHH;
true
gap> ForAll( basisHH, a -> ForAll( basisHH, b ->
>     actHH( a*b ) = actHH( a )*actHH( b ) - actHH( b )*actHH( a ) ) );
true
gap> D := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
gap> Dimension( HochschildCohomologyLieAlgebraOrFail( D ) ) = 0 and
>     Dimension( HochschildCohomologyModuleOrFail( D, 0 ) ) = 1;
true
gap> ReadPackage( "DerivedCategories", "examples/HochschildDeformations.g" );;
gap> tHH := [ 1/2, 0, 0, 0, 1, 0, 0, 0, -1 ];;
gap> pointHH := PreCompose( parameterRow( tHH ), P );;
gap> specialHH := LinearDeformationAlgebroidOrFail( A, pointHH );;
gap> verticesHH := SetOfObjects( specialHH );;
gap> productHH := function( s )
>     local arrows;
>     arrows := List( [ 1, 2 ], j -> BasisOfExternalHom(
>         verticesHH[s.v[j]], verticesHH[s.v[j+1]] )[s.e[j]] );
>     return CoefficientsOfMorphism( PreCompose( arrows[1], arrows[2] ) );
> end;;
gap> List( pairsHH, productHH ) = List( productsAt( tHH ),
>     f -> EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( f ) )[1] );
true
gap> HochschildCohomologyClassOrFail( A, 1, IdentityMorphism( cochains[1] ) ) = fail;
true
gap> IsZero( HochschildCohomologyClassOrFail( A, 2, cochains^1 ) );
true
gap> STOP_TEST( "HochschildLieModules", 1 );
