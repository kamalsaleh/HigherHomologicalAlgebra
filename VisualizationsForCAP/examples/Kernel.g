#! @Chunk VisualizeKernel
#! @Example
LoadPackage( "LinearAlgebraForCAP" );;
LoadPackage( "VisualizationsForCAP" );;
Q := HomalgFieldOfRationals( );;
L := LazyCategoryForVisualization( MatrixCategory( Q ) );;
a := HomalgMatrix( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ] ], Q ) / L;;
SetLabel( a, "a" );
iota := KernelEmbedding( a );;
ExportVisualizationToHTML( VisualizationOfComputation( iota ), "Kernel-3D.html" );
IsZeroForMorphisms( PreCompose( EvaluatedCell( iota ), EvaluatedCell( a ) ) );
#! true
#! @EndExample
