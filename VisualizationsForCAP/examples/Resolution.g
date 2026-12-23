# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeResolution
# Player exercise. Export before and after applying Hom to compare the directions of the arrows.
#! @Example
LoadPackage( "FunctorCategories", false );;
k := HomalgFieldOfRationals( );;
D := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( D / [ PreCompose( D, D.a, D.b ) ] );;
IsAdmissibleAlgebroid( A );
#! true
C := PreSheaves( A );;
S := SimpleObjects( C );;
dimvec := M -> List( SetOfObjects( A ), x -> RankOfObject( M( x ) ) );;
LoadPackage( "VisualizationsForCAP" );;
L := LazyCategory( C : optimize := 0 );;
M := S[3] / L;;
SetLabel( M, "S₃" );
N := DirectSum( List( S, ProjectiveCoverObject ) );;
R := ProjectiveResolutionForVisualization( M, 6 : homTarget := N );;
resolutionDetail := function( x )
    if IsCapCategoryObject( x ) then return Concatenation( "Dimensions at u, v, w · ", String( dimvec( x ) ) ); fi;
    return Concatenation( String( dimvec( Source( x ) ) ), " → ", String( dimvec( Range( x ) ) ) );
end;;
resolution := VisualizationOfProjectiveResolution( R : latex := true,
    details := resolutionDetail, vertices := SetOfObjects( A ) );;
resolution.title := "Resolution of S₃ and Hom(−, N)";;
resolution.check := Concatenation( "Inspect d₁ for the three vertex matrices. N is the sum of the three projective covers. ", resolution.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( resolution, "Resolution.html" );
fi;
#! @EndExample
