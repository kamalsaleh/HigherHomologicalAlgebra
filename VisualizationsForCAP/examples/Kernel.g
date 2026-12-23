# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeKernel
# Player exercise. Inspect ι and export the final diagram to include its matrix as a comment.
#! @Example
LoadPackage( "LinearAlgebraForCAP" );;
LoadPackage( "VisualizationsForCAP" );;
Q := HomalgFieldOfRationals( );;
L := LazyCategoryForVisualization( MatrixCategory( Q ) );;
a := HomalgMatrix( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ] ], Q ) / L;;
SetLabel( a, "a" );
iota := KernelEmbedding( a );;
SetLabel( Source( a ), "V" ); SetLabel( Range( a ), "W" );
SetLabel( Source( iota ), "K" ); SetLabel( iota, "ι" );
kernelGraph := VisualizationOfComputation( [ a, iota ] : latex := true,
    details := MatrixVisualizationDetails, expand := RationalMatrixVisualization );;
kernelGraph.title := "Kernel · the inclusion K → V";;
kernelGraph.check := "Inspect a and ι to compare their matrices. Open matrices to follow row reduction.";;
ExportVisualizationToHTML( kernelGraph, "Kernel-3D.html" );
IsZeroForMorphisms( PreCompose( EvaluatedCell( iota ), EvaluatedCell( a ) ) );
#! true
#! @EndExample
