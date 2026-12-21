# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chapter Examples
#! @Section Native GAP Lie algebras and Hochschild modules
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "DerivedCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u,v)[a:u->v,b:u->v]" ) )];;
K := AlgebroidFromDataTables( B );;
A := TensorProductOfAlgebroids( K, K );;
lieHH := HochschildCohomologyLieAlgebraOrFail( A );;
moduleHH := HochschildCohomologyModuleOrFail( A, 2 );;
IsIdenticalObj( LeftActingAlgebra( moduleHH ), lieHH );
#! true
SemiSimpleType( lieHH ) = "A1 A1";
#! true
List( [ lieHH, moduleHH, HochschildCohomologyModuleOrFail( A, 3 ) ], Dimension );
#! [ 6, 9, 0 ]
#! @EndExample
#! GAP uses columns for left actions. Compare every matrix with
#! the corresponding rows of the CAP bracket and check the Lie law.
#! @Example
actHH := a -> MatrixOfAction( Basis( moduleHH ), a );;
basisHH := BasisVectors( Basis( lieHH ) );;
rowsHH := EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( GerstenhaberBracketOrFail( A, 1, 2 ) ) );;
Concatenation( List( basisHH, a -> TransposedMat( actHH( a ) ) ) ) = rowsHH;
#! true
ForAll( basisHH, a -> ForAll( basisHH, b ->
    actHH( a*b ) = actHH( a )*actHH( b ) - actHH( b )*actHH( a ) ) );
#! true
D := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v)[a:u->v]" ) )] );;
Dimension( HochschildCohomologyLieAlgebraOrFail( D ) ) = 0 and
    Dimension( HochschildCohomologyModuleOrFail( D, 0 ) ) = 1;
#! true
#! @EndExample
#! Compare the products of a rational specialization with the
#! corresponding linear combination of all nine lifted basis classes.
#! @Example
ReadPackage( "DerivedCategories", "examples/HochschildDeformations.g" );;
tHH := [ 1/2, 0, 0, 0, 1, 0, 0, 0, -1 ];;
pointHH := PreCompose( parameterRow( tHH ), P );;
specialHH := LinearDeformationAlgebroidOrFail( A, pointHH );;
verticesHH := SetOfObjects( specialHH );;
productHH := function( s )
    local arrows;
    arrows := List( [ 1, 2 ], j -> BasisOfExternalHom(
        verticesHH[s.v[j]], verticesHH[s.v[j+1]] )[s.e[j]] );
    return CoefficientsOfMorphism( PreCompose( arrows[1], arrows[2] ) );
end;;
List( pairsHH, productHH ) = List( productsAt( tHH ),
    f -> EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( f ) )[1] );
#! true
HochschildCohomologyClassOrFail( A, 1, IdentityMorphism( cochains[1] ) ) = fail;
#! true
IsZero( HochschildCohomologyClassOrFail( A, 2, cochains^1 ) );
#! true
#! @EndExample
