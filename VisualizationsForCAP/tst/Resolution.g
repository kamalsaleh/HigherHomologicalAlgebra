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
