# SPDX-License-Identifier: GPL-2.0-or-later
ReadPackage( "VisualizationsForCAP", "examples/Resolution.g" : skipExport := true );;
Assert( 0, R.complete and Length( R.maps ) = 3 );
Assert( 0, ForAll( R.terms, p -> IsProjective( EvaluatedCell( p ) ) ) );
Assert( 0, IsEpimorphism( EvaluatedCell( R.maps[1] ) ) );
Assert( 0, IsMonomorphism( EvaluatedCell( Last( R.maps ) ) ) );
Assert( 0, ForAll( [ 2, 3 ], i -> IsZeroForObjects( HomologyObject(
    EvaluatedCell( R.maps[i] ), EvaluatedCell( R.maps[i-1] ) ) ) ) );
Assert( 0, List( R.homTerms, RankOfObject ) = [ 1, 2, 2 ] );
Assert( 0, ForAll( R.homMaps, m -> not IsZeroForMorphisms( m ) ) );
Assert( 0, IsZeroForMorphisms( PreCompose( R.homMaps ) ) );
Assert( 0, ForAll( resolution.nodes{[ 1 .. resolution.homStart-1 ]},
    n -> n.op = "Input" or n.explanation.origin = "AutoDoc" ) );
Assert( 0, ForAll( Filtered( resolution.nodes, n -> n.op = "PreCompose" ),
    n -> n.explanation.doc.params = [ "alpha", "beta" ] ) );
Assert( 0, ForAll( resolution.chain, j -> Length( resolution.nodes[j].child.frames ) = 3 ) );

Assert( 0, ForAll( [ 2, 3 ], i -> IsZeroForMorphisms( PreCompose(
    EvaluatedCell( R.maps[i] ), EvaluatedCell( R.maps[i-1] ) ) ) ) );
prefix := ProjectiveResolutionForVisualization( M, 0 );;
Assert( 0, not prefix.complete and Length( VisualizationOfProjectiveResolution( prefix ).roots ) = 1 );
ReadPackage( "VisualizationsForCAP", "examples/PeriodicResolution.g" : skipExport := true );;
Assert( 0, not rr.complete and Length( Set( vv.chain ) ) = 7 );
Assert( 0, Length( rr.homTerms ) = 7 and Length( rr.homMaps ) = 6 );
Assert( 0, ForAll( [ 2 .. 6 ], i ->
    IsZeroForMorphisms( PreCompose( rr.homMaps[i-1], rr.homMaps[i] ) ) ) );
Assert( 0, ForAll( Filtered( vv.nodes, n -> IsBound( n.paired ) and IsBound( n.source ) ),
    n -> vv.nodes[n.source].paired = vv.nodes[n.paired].target and
         vv.nodes[n.target].paired = vv.nodes[n.paired].source and IsBound( n.child ) ) );
Print( "Resolution and Hom tests passed\n" );

# Compare the displayed quotient to CAP's independent homology operation.
CheckExtTrace := function( r, n, graph )
    local a, b, e, nodes, maps, q;
    if n = 0 then a := UniversalMorphismFromZeroObject( r.homTerms[1] );
    else a := r.homMaps[n]; fi;
    if n = Length( r.homMaps ) then b := UniversalMorphismIntoZeroObject( Last( r.homTerms ) );
    else b := r.homMaps[n+1]; fi;
    e := graph.ext;
    nodes := graph.nodes;
    Assert( 0, e.center = graph.homObjects[n+1] );
    Assert( 0, nodes[e.result].detail = Concatenation( "Rank ", String( RankOfObject( HomologyObject( a, b ) ) ) ) );
    Assert( 0, ForAll( [ 1 .. Length( nodes ) ], j -> ForAll( nodes[j].deps, k -> k < j ) ) );
    maps := nodes{graph.roots{[ Length( graph.roots )-3 .. Length( graph.roots ) ]}};
    Assert( 0, maps[3].source = e.boundaries and maps[3].target = e.cycles );
    Assert( 0, maps[4].source = e.cycles and maps[4].target = e.result );
    q := CokernelProjection( KernelLift( b, ImageEmbedding( a ) ) );
    Assert( 0, maps[4].child.frames[1].matrix = VFC_MatrixData( q ) );
end;;
CheckExtTrace( R, 0, VisualizationOfProjectiveResolution( R : extDegree := 0 ) );
CheckExtTrace( R, 2, VisualizationOfProjectiveResolution( R : extDegree := 2 ) );
Assert( 0, not VFC_ExtDegreeAvailable( rr, 6 ) and not VFC_ExtDegreeAvailable( prefix, 0 ) );
ReadPackage( "VisualizationsForCAP", "examples/Ext.g" : skipExport := true );;
CheckExtTrace( R, 3, ext );
Assert( 0, List( [ ext.ext.cycles, ext.ext.boundaries, ext.ext.result ],
    j -> ext.nodes[j].detail ) = [ "Rank 2", "Rank 1", "Rank 1" ] );
Print( "Ext tests passed\n" );

if not IsEmpty( PackageInfo( "ComplexesCategories" ) ) then
    ReadPackage( "VisualizationsForCAP", "examples/ComplexResolution.g" : skipExport := true );
    Assert( 0, List( complexGraph.complexRows, Length ) = [ 2, 3, 3 ] );
    Assert( 0, IsCongruentForMorphisms( PreCompose( P^(-1), nu[0] ),
        PreCompose( nu[-1], CX^(-1) ) ) );
    homDifferentials := List( [ -1, -2 ], j ->
        HomomorphismStructureOnMorphisms( P^j, IdentityMorphism( N ) ) );
    Assert( 0, IsZeroForMorphisms( PreCompose( homDifferentials ) ) );
    Assert( 0, ForAll( homDifferentials, m -> not IsZeroForMorphisms( m ) ) );
    Assert( 0, List( complexGraph.homArrows, j -> complexGraph.nodes[j].child.frames[1].matrix )
        = List( homDifferentials, VFC_MatrixData ) );
    Print( "Complex resolution and Hom tests passed\n" );
fi;
