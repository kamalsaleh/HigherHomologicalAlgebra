#! @Chunk VisualizeSnake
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
snakeDetails := function( m )
    if IsCapCategoryObject( m ) then
        return Concatenation( "Dimension ", String( Dimension( m ) ) );
    fi;
    return JoinStringsWithSeparator( List( EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( m ) ),
        row -> JoinStringsWithSeparator( List( row, String ), "  " ) ), "\n" );
end;;
snakeGraph := VisualizationOfComputation( [ j, s, k, HK, HC ] :
    rules := snakeRules, details := snakeDetails,
    expand := PushoutVisualizationExpander( Qmat, snakeDetails ) );;
snakeGraph.nodes[snakeGraph.roots[2]].path := GeneralizedPathVisualization(
    [ f, d, b, g, i ], [ 1, -1, 1, -1, 1 ], s, [ "f", "d⁻", "b", "g⁻", "i" ] );;
snakeGraph.title := "Snake lemma · connecting morphism";;
ExportVisualizationToHTML( snakeGraph, "Snake.html" );
Assert( 0, IsZeroForMorphisms( PreCompose( EvaluatedCell( j ), EvaluatedCell( s ) ) ) );
Assert( 0, IsZeroForMorphisms( PreCompose( EvaluatedCell( s ), EvaluatedCell( k ) ) ) );
Assert( 0, ForAll( [ HK, HC ], x -> Dimension( EvaluatedCell( x ) ) = 0 ) );
#! @EndExample
