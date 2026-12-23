# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeExt
#! @Example
LoadPackage( "VisualizationsForCAP" );;
LoadPackage( "FunctorCategories", false );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u)[x:u->u]" ) )];;
T := AlgebroidFromDataTables( B / [ PreCompose( B, B.x, B.x ) ] );;
IsAdmissibleAlgebroid( T );;
F := PreSheaves( T );;
U := SimpleObjects( F )[1];;
Y := U / LazyCategory( F : optimize := 0 );;
N := DirectSum( U, ProjectiveCoverObject( U ) );;
R := ProjectiveResolutionForVisualization( Y, 4 : homTarget := N );;
ext := VisualizationOfProjectiveResolution( R : vertices := SetOfObjects( T ), extDegree := 3 );;
ext.check := Concatenation( "Over ℚ[x]/(x²), M is simple and N = M ⊕ P₀. ", ext.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( ext, "Ext.html" );
fi;
#! @EndExample
