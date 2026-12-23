# SPDX-License-Identifier: GPL-2.0-or-later
LoadPackage( "LinearAlgebraForCAP" );;
LoadPackage( "VisualizationsForCAP" );;
# FunctorCategories can bring in QPA2, which also declares Label.
# Test the two orders in separate interpreters with no autoloaded packages.
TestVisualizationLoadOrder := function( first, second )
    local args, status;
    args := [ "-A", "-q", "--quitonbreak", "--norepl",
              "-l", JoinStringsWithSeparator( GAPInfo.RootPaths, ";" ),
              "-c", Concatenation(
                  "Assert( 0, LoadPackage( \"", first, "\", false ) = true );",
                  "Assert( 0, LoadPackage( \"", second, "\", false ) = true );" ),
              Filename( DirectoriesPackageLibrary( "VisualizationsForCAP", "tst" ), "LoadOrder.g" ) ];
    status := Process( DirectoryCurrent( ), GAPInfo.SystemCommandLine[1],
                       InputTextNone( ), OutputTextUser( ), args );
    if status <> 0 then Error( "Failed loading ", first, " before ", second ); fi;
end;;

if not IsEmpty( PackageInfo( "FunctorCategories" ) ) then
    TestVisualizationLoadOrder( "VisualizationsForCAP", "FunctorCategories" );
    TestVisualizationLoadOrder( "FunctorCategories", "VisualizationsForCAP" );
    LoadPackage( "FunctorCategories", false );
    ReadPackage( "VisualizationsForCAP", "tst/Resolution.g" );
fi;

TestVisualizationsForCAP := function( )
    local Q, C, L, span, inputs, P, legs, graph, out, file, html, a, i, v, native, old, child;
    Q := HomalgFieldOfRationals( );
    C := MatrixCategory( Q );
    L := LazyCategoryForVisualization( C );
    span := List( [ [ [ 1, 0 ] ], [ [ 0, 1, 1 ] ] ], m -> HomalgMatrix( m, Q ) / L );
    SetLabel( span[1], "</script>\n\"" );
    P := Pushout( span );
    SetLabel( P, "P" );
    legs := List( [ 1, 2 ], j -> InjectionOfCofactorOfPushout( span, j ) );
    graph := VisualizationOfComputation( Concatenation( [ P ], legs ) );
    Assert( 0, ForAll( [ 1 .. Length( graph.nodes ) ],
        j -> ForAll( graph.nodes[j].deps, k -> k < j ) ) );
    Assert( 0, ForAll( graph.roots{[ 2, 3 ]}, j -> graph.nodes[j].target = graph.roots[1] ) );
    Assert( 0, graph.nodes[graph.roots[1]].op = "CokernelObject" );
    Assert( 0, ForAny( graph.nodes, n -> n.op = "DirectSum" ) );
    Assert( 0, ForAny( graph.nodes, n -> n.op = "AdditionForMorphisms" ) );
    inputs := List( span, EvaluatedCell );
    out := List( legs, EvaluatedCell );
    Assert( 0, Dimension( EvaluatedCell( P ) ) = 4 );
    Assert( 0, IsCongruentForMorphisms( PreCompose( inputs[1], out[1] ),
                                        PreCompose( inputs[2], out[2] ) ) );
    Assert( 0, ForAll( [ 1, 2 ], j -> IsCongruentForMorphisms( out[j],
        InjectionOfCofactorOfPushout( inputs, j ) ) ) );
    v := VisualizationOfComputation( Concatenation( [ P ], legs ) :
        latex := true, details := MatrixVisualizationDetails, expand := RationalMatrixVisualization );
    Assert( 0, ForAll( graph.nodes, n -> not IsBound( n.latex ) ) );
    Assert( 0, v.nodes[v.roots[1]].latex = LaTeXOutput( EvaluatedCell( P ) ) );
    Assert( 0, v.nodes[v.roots[2]].latex = LaTeXOutput( out[1] : OnlyDatum := true ) );
    Assert( 0, v.nodes[v.roots[1]].detail = "Dimension 4" );
    child := v.nodes[v.roots[1]].child;
    Assert( 0, child.frames[child.preview].matrix.cols = 4 );
    for i in [ 1, 2 ] do
        child := v.nodes[v.roots[i+1]].child;
        Assert( 0, child.frames[child.preview].matrix = VFC_MatrixData( out[i] ) );
    od;
    SetLaTeXLabel( graph, P, "\\mathcal{P}" );
    Assert( 0, graph.nodes[graph.roots[1]].mathLabel = "\\mathcal{P}" );
    Assert( 0, graph.nodes[graph.roots[1]].label = "P" );
    file := Filename( DirectoryTemporary( ), "demo.html" );
    ExportVisualizationToHTML( graph, file );
    html := StringFile( file );
    Assert( 0, PositionSublist( html, "@@GRAPH@@" ) = fail );
    Assert( 0, PositionSublist( html, "@@KATEX@@" ) = fail );
    Assert( 0, PositionSublist( html, "\\u003c/script>\\u000a\\u0022" ) <> fail );
    a := HomalgMatrix( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ] ], Q ) / L;
    i := KernelEmbedding( a );
    v := VisualizationOfComputation( i );
    Assert( 0, IsZeroForMorphisms( PreCompose( EvaluatedCell( i ), EvaluatedCell( a ) ) ) );
    Assert( 0, ForAny( v.nodes, n -> n.op = "KernelObject" ) );
    Assert( 0, not ForAny( v.nodes, n -> n.op = "CokernelObject" ) );
    # Keep argument multiplicity even though each dependency appears only once.
    v := VisualizationOfComputation( DirectSum( [ Source( a ), Source( a ) ] ) );
    Assert( 0, Length( v.nodes ) = 2 and Length( v.nodes[2].args[2] ) = 2 );
    v := VisualizationOfComputation( i : rules := rec( KernelObject := n ->
        rec( label := "K", title := "Test", seconds := 7, depth := 75 ) ) );
    Assert( 0, First( v.nodes, n -> n.op = "KernelObject" ).style.seconds = 7 );
    Assert( 0, ForAll( VisualizationOfComputation( i ).nodes, n -> not IsBound( n.style ) ) );
    old := LazyCategory( C );
    native := Pushout( List( inputs, m -> m / old ) );
    Assert( 0, GenesisOfCellOperation( native ) = "Pushout" );
    v := VisualizationOfComputation( native : expand := PushoutVisualizationExpander( C, x -> "test" ) );
    graph := v.nodes[v.roots[1]].child;
    Assert( 0, Length( graph.roots ) = 3 );
    Assert( 0, graph.nodes[graph.roots[1]].child.rank = 1 );
    v := VFC_Reduction( rec( rows := 2, cols := 2, data := [ [ "0", "1/2" ], [ "2", "1" ] ] ) );
    Assert( 0, v.rank = 2 and v.frames[2].order = [ 2, 1 ] );
    Assert( 0, Last( v.frames ).matrix.data = [ [ "1", "0" ], [ "0", "1" ] ] );
    v := VisualizationOfComputation( [ P, legs[1] ] : visibility := "accumulate" );
    Assert( 0, v.visibility = "accumulate" );
    KeepVisible( v, P );
    Assert( 0, v.nodes[v.roots[1]].retention = "keep" );
    HideAfterLastUse( v, P );
    Assert( 0, v.nodes[v.roots[1]].retention = "last_use" );
    SetVisibilityInterval( v, legs[1], Length( v.nodes ), Length( v.nodes ) + 1 );
    Assert( 0, v.nodes[v.roots[2]].retention = [ Length( v.nodes ), Length( v.nodes ) + 1 ] );
    Assert( 0, PositionSublist( VFC_JSON( v ), "vfcLookup" ) = fail );
    Assert( 0, VFC_Documentation( "CAP", "PreCompose", 1 ).params = [ "L" ] );
    Assert( 0, VFC_Documentation( "CAP", "PreCompose", 2 ).params = [ "alpha", "beta" ] );
    Assert( 0, VFC_Documentation( "CAP", "PreCompose", 9 ) = fail );
    Assert( 0, VFC_OutputPhrase( rec( description := "No output formula." ) ) = fail );
    v := VisualizationOfComputation( i : rules := rec( KernelObject := n -> rec( note := "custom" ) ) );
    Assert( 0, First( v.nodes, n -> n.op = "KernelObject" ).style.note = "custom" );
    Print( "VisualizationsForCAP tests passed\n" );
end;;
TestVisualizationsForCAP( );
if not IsEmpty( PackageInfo( "HomotopyCategories" ) ) then
    ReadPackage( "VisualizationsForCAP", "tst/Triangles.g" );
fi;
QUIT;
