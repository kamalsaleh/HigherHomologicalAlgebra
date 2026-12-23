# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeExtTwo
# Player exercise. Compare the kernel and quotient stages using Export tikz-cd.
#! @Example
LoadPackage( "VisualizationsForCAP" );;
ReadPackage( "VisualizationsForCAP", "examples/Resolution.g" : skipExport := true );;
target := DirectSum( N, S[1] );;
finite := ProjectiveResolutionForVisualization( M, 3 : homTarget := target );;
extTwo := VisualizationOfProjectiveResolution( finite : latex := true,
    details := resolutionDetail, vertices := SetOfObjects( A ), extDegree := 2 );;
extTwo.check := Concatenation( "M = S₃ and N is the sum of all projective covers and S₁. Inspect π for the quotient matrix. ", extTwo.check );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( extTwo, "Ext2.html" );
fi;
#! @EndExample
