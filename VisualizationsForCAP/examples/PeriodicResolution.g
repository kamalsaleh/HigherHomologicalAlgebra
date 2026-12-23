# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizePeriodicResolution
# Player exercise. Export at d₆ to keep the last syzygy, or select Result for the two completed rows.
#! @Example
LoadPackage( "FunctorCategories", false );;
LoadPackage( "VisualizationsForCAP" );;
k := HomalgFieldOfRationals( );;
B := k[PathCategory( FinQuiver( "q(u)[x:u->u]" ) )];;
T := AlgebroidFromDataTables( B / [ PreCompose( B, B.x, B.x ) ] );;
IsAdmissibleAlgebroid( T );;
F := PreSheaves( T );;
U := SimpleObjects( F )[1];;
Y := U / LazyCategory( F : optimize := 0 );;
rr := ProjectiveResolutionForVisualization( Y, 6 : homTarget := ProjectiveCoverObject( U ) );;
vv := VisualizationOfProjectiveResolution( rr : latex := true, vertices := SetOfObjects( T ),
    details := function( x )
        if IsCapCategoryObject( x ) then
            return Concatenation( "Dimension at u · ", String( RankOfObject( x( SetOfObjects( T )[1] ) ) ) );
        fi;
        return "Component at the unique vertex u";
    end );;
vv.title := "Dual numbers · Resolution and Hom(−, N)";;
vv.check := Concatenation( "Inspect d₆ and its induced δ⁵. M is the simple module over ℚ[x]/(x²) and N its projective cover. ", vv.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( vv, "PeriodicResolution.html" );
fi;
#! @EndExample
