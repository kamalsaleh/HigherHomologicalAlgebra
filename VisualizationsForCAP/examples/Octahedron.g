# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk OctahedralAxiom
#! @Example
LoadPackage( "VisualizationsForCAP" );;
ReadPackage( "VisualizationsForCAP", "examples/Triangle.g" : skipExport := true );;
g := BasisOfExternalHom( P[2], P[3] )[1];;
oct := VisualizationOfOctahedron( f, g : latex := true, coneComponents := true );;
if ValueOption( "skipExport" ) <> true then
    ExportVisualizationToHTML( oct, "Octahedron.html" );
fi;
#! @EndExample
