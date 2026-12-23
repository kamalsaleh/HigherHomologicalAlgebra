# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizePushout
# Player exercise. Compare j₁ and j₂ in the rotating diagram and export the pushout square.
#! @Example
LoadPackage( "LinearAlgebraForCAP" );;
LoadPackage( "VisualizationsForCAP" );;
Q := HomalgFieldOfRationals( );;
L := LazyCategoryForVisualization( MatrixCategory( Q ) );;
f := HomalgMatrix( [ [ 1, 0 ] ], Q ) / L;;
g := HomalgMatrix( [ [ 0, 1, 1 ] ], Q ) / L;;
SetLabel( Source( f ), "A" ); SetLabel( Range( f ), "B" ); SetLabel( Range( g ), "C" );
SetLabel( f, "f" ); SetLabel( g, "g" );
span := [ f, g ];;
P := Pushout( span );;
legs := List( [ 1, 2 ], i -> InjectionOfCofactorOfPushout( span, i ) );;
SetLabel( P, "P" );
SetLabel( legs[1], "j₁" ); SetLabel( legs[2], "j₂" );
diagram := VisualizationOfComputation( Concatenation( [ P ], legs ) : latex := true,
    details := MatrixVisualizationDetails, expand := RationalMatrixVisualization );;
diagram.title := "Pushout · from the span to the quotient";;
diagram.check := "Inspect P for the quotient projection or j₁ and j₂ for the two induced maps.";;
ExportVisualizationToHTML( diagram, "Pushout-3D.html" );
Dimension( EvaluatedCell( P ) );
#! 4
IsCongruentForMorphisms( PreCompose( EvaluatedCell( f ), EvaluatedCell( legs[1] ) ),
                         PreCompose( EvaluatedCell( g ), EvaluatedCell( legs[2] ) ) );
#! true
#! @EndExample
