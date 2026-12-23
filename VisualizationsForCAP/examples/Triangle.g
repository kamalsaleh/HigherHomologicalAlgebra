# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk MappingConeAndRotation
#! @Example
LoadPackage( "VisualizationsForCAP" );;
LoadPackage( "HomotopyCategories" );;
k := HomalgFieldOfRationals( );;
A := AlgebroidFromDataTables( k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )] );;
D := AdditiveClosure( A );;
K := HomotopyCategoryByCochains( D );;
P := List( SetOfObjects( A ), x -> CreateComplex( K, x / D, 0 ) );;
f := BasisOfExternalHom( P[1], P[2] )[1];;
t := StandardExactTriangle( f );;
tr := VisualizationOfExactTriangle( t : latex := true, coneComponents := true );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( tr, "Triangle.html" );
fi;
#! @EndExample
