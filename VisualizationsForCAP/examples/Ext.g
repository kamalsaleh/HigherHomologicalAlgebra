# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeExt
# Player exercise. Select π before exporting the quotient diagram to include the evaluated map as a comment.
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
ext := VisualizationOfProjectiveResolution( R : latex := true, vertices := SetOfObjects( T ),
    details := function( x )
        if IsCapCategoryObject( x ) then
            return Concatenation( "Dimension at u · ", String( RankOfObject( x( SetOfObjects( T )[1] ) ) ) );
        fi;
        return "Component at the unique vertex u";
    end, extDegree := 3 );;
ext.check := Concatenation( "Inspect Z³, B³ and π to see the quotient. Over ℚ[x]/(x²), M is simple and N = M ⊕ P₀. ", ext.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( ext, "Ext.html" );
fi;
#! @EndExample
