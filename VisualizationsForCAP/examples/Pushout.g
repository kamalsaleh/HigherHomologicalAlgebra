#! @Chunk VisualizePushout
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
matrixDetail := function( c )
    if IsCapCategoryObject( c ) then
        return Concatenation( "Dimension ", String( Dimension( c ) ) );
    fi;
    return JoinStringsWithSeparator(
        List( EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( c ) ),
              row -> JoinStringsWithSeparator( List( row, String ), "   " ) ), "\n" );
end;;
diagram := VisualizationOfComputation( Concatenation( [ P ], legs ) : details := matrixDetail );;
ExportVisualizationToHTML( diagram, "Pushout-3D.html" );
Dimension( EvaluatedCell( P ) );
#! 4
IsCongruentForMorphisms( PreCompose( EvaluatedCell( f ), EvaluatedCell( legs[1] ) ),
                         PreCompose( EvaluatedCell( g ), EvaluatedCell( legs[2] ) ) );
#! true
#! @EndExample
