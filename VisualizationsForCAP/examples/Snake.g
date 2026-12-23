# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeSnake
# Player exercise. Open the generalized path of δ and export it to see the reversed factors as dashed arrows.
#! @Example
LoadPackage( "VisualizationsForCAP" );;
ReadPackage( "LazyCategories", "examples/SnakeInAbelianPrimitive.g" );;
SetLabel( Source( a ), "A" ); SetLabel( Range( a ), "B" ); SetLabel( Range( c ), "D" );
SetLabel( Source( j ), "ker b" ); SetLabel( Source( s ), "ker e" );
SetLabel( Range( s ), "coker h" ); SetLabel( Range( k ), "coker b" );
SetLabel( j, "j" ); SetLabel( s, "δ" ); SetLabel( k, "k" );
SetLabel( HK, "H₁" ); SetLabel( HC, "H₂" );
snakeRules := rec(
    ImageObject := n -> rec( title := "Image", note := "Take the image of the composite from cycles to the quotient by boundaries.", seconds := 5 ),
    PreCompose := function( n )
        if n.label = "δ" then
            return rec( title := "Connecting morphism", seconds := 6,
                note := "This is the honest representative of the generalized composite through the two pseudo-inverses." );
        fi;
        return rec( );
    end
);;
snakeGraph := VisualizationOfComputation( [ j, s, k, HK, HC ] : latex := true,
    rules := snakeRules, details := MatrixVisualizationDetails,
    expand := PushoutVisualizationExpander( Qmat, MatrixVisualizationDetails ) );;
snakeGraph.nodes[snakeGraph.roots[2]].path := GeneralizedPathVisualization(
    [ f, d, b, g, i ], [ 1, -1, 1, -1, 1 ], s, [ "f", "d⁻", "b", "g⁻", "i" ] : latex := true );;
snakeGraph.title := "Snake lemma · connecting morphism";;
snakeGraph.check := "Inspect δ for its matrix and generalized path. Select a pushout to expand its construction.";;
ExportVisualizationToHTML( snakeGraph, "Snake.html" );
Assert( 0, IsZeroForMorphisms( PreCompose( EvaluatedCell( j ), EvaluatedCell( s ) ) ) );
Assert( 0, IsZeroForMorphisms( PreCompose( EvaluatedCell( s ), EvaluatedCell( k ) ) ) );
Assert( 0, ForAll( [ HK, HC ], x -> Dimension( EvaluatedCell( x ) ) = 0 ) );
#! @EndExample
