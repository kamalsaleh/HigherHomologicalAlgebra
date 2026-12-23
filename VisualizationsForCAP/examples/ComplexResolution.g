# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeComplexResolution
#! @Example
LoadPackage( "VisualizationsForCAP" );;
LoadPackage( "FunctorCategories", false );;
LoadPackage( "ComplexesCategories", false );;
k := HomalgFieldOfRationals( );;
D := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( D / [ PreCompose( D, D.a, D.b ) ] );;
IsAdmissibleAlgebroid( A );;
C := PreSheaves( A );;
S := SimpleObjects( C );;
K := ComplexesCategoryByCochains( C );;
CX := CreateComplex( K, [ KernelEmbedding( EpimorphismFromProjectiveCoverObject( S[3] ) ) ], -1 );;
# This bound quiver has finite global dimension.
nu := QuasiIsomorphismFromProjectiveResolution( CX, true );;
P := Source( nu );;
N := DirectSum( List( S, ProjectiveCoverObject ) );;
Assert( 0, IsWellDefined( CX ) and IsWellDefined( nu ) and IsQuasiIsomorphism( nu ) );
Assert( 0, LowerBound( P ) = -2 and ForAll( [ -2 .. 0 ], j -> IsProjective( P[j] ) ) );
complexGraph := VisualizationOfResolvedCochainComplex( nu, N :
    vertices := SetOfObjects( A ), latex := true );;
SetLaTeXLabel( complexGraph, complexGraph.complexRows[1][1], "\\mathcal{X}^{0}" );
SetLaTeXLabel( complexGraph, complexGraph.complexRows[1][2], "\\mathcal{X}^{-1}" );
complexGraph.check := Concatenation( "For u → v → w with ab = 0, N is the sum of the three projective covers. ", complexGraph.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( complexGraph, "ComplexResolution.html" );
fi;
#! @EndExample
