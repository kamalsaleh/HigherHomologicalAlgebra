# SPDX-License-Identifier: GPL-2.0-or-later
# A basis of operations, independent of the requested construction.
InstallGlobalFunction( LazyCategoryForVisualization, function( C )
    return LazyCategory( C : optimize := 0, operation_basis := [
        "PreCompose",
        "IdentityMorphism",
        "ZeroMorphism",
        "AdditionForMorphisms",
        "AdditiveInverseForMorphisms",
        "DirectSum",
        "InjectionOfCofactorOfDirectSumWithGivenDirectSum",
        "ProjectionInFactorOfDirectSumWithGivenDirectSum",
        "UniversalMorphismFromDirectSumWithGivenDirectSum",
        "UniversalMorphismIntoDirectSumWithGivenDirectSum",
        "CokernelObject",
        "CokernelProjectionWithGivenCokernelObject",
        "CokernelColiftWithGivenCokernelObject",
        "KernelObject",
        "KernelEmbeddingWithGivenKernelObject",
        "KernelLiftWithGivenKernelObject",
        "ZeroObject",
        "UniversalMorphismIntoZeroObjectWithGivenZeroObject",
        "UniversalMorphismFromZeroObjectWithGivenZeroObject"
    ] );
end );

# Render evaluated cells only when requested. Preserve laziness otherwise.
BindGlobal( "VFC_LaTeXValue", function( node, value )
    local tex;
    if ValueOption( "latex" ) <> true then return; fi;
    if IsCellInLazyCategory( value ) then value := EvaluatedCell( value ); fi;
    if ApplicableMethod( LaTeXOutput, [ value ] ) = fail then return; fi;
    if IsCapCategoryMorphism( value ) then
        tex := LaTeXOutput( value : OnlyDatum := true );
    else
        tex := LaTeXOutput( value );
    fi;
    if IsStringRep( tex ) and not IsEmpty( tex ) then node.latex := tex; fi;
end );

# Retain ordered list arguments, scalar positions and endpoints. Equality of
# evaluated maps is deliberately not equality of constructions.
InstallGlobalFunction( VisualizationOfComputation, function( outputs )
    local nodes, keys, cells, ids, visit, encode, roots, cat, details, x, node, rules, style, field, expand, child, policy;
    if not IsList( outputs ) then outputs := [ outputs ]; fi;
    if IsEmpty( outputs ) or not ForAll( outputs, IsCellInLazyCategory ) then
        Error( "expected one or more lazy cells" );
    fi;
    cat := CapCategory( outputs[1] );
    details := ValueOption( "details" );
    nodes := [ ];
    keys := [ ];
    cells := [ ];
    ids := [ ];
    encode := function( a, deps )
        local id;
        if IsCellInLazyCategory( a ) then
            id := visit( a );
            AddSet( deps, id );
            return rec( ref := id );
        elif IsList( a ) and not IsStringRep( a ) then
            return List( a, b -> encode( b, deps ) );
        elif IsInt( a ) or IsStringRep( a ) or IsRat( a ) then
            return rec( value := String( a ) );
        elif IsIdenticalObj( a, cat ) then
            return rec( category := 1 );
        fi;
        Error( "unsupported genesis argument, expected a cell, list, scalar or category" );
    end;
    visit := function( c )
        local p, n, id, key;
        if not IsIdenticalObj( CapCategory( c ), cat ) then
            Error( "all cells must belong to one lazy category" );
        fi;
        p := PositionProperty( cells, a -> IsIdenticalObj( a, c ) );
        if p <> fail then
            if ids[p] = 0 then Error( "cyclic genesis" ); fi;
            return ids[p];
        fi;
        Add( cells, c );
        Add( ids, 0 );
        p := Length( cells );
        n := rec( op := "Input", kind := "object", deps := [ ], args := [ ], label := "" );
        if IsBound( c!.Label ) and IsString( c!.Label ) then n.label := c!.Label; fi;
        if IsCapCategoryMorphism( c ) then
            n.kind := "morphism";
            n.source := visit( Source( c ) );
            n.target := visit( Range( c ) );
            AddSet( n.deps, n.source );
            AddSet( n.deps, n.target );
        fi;
        id := fail;
        if HasGenesisOfCell( c ) then
            n.op := GenesisOfCellOperation( c );
            n.args := List( GenesisOfCellArguments( c ), a -> encode( a, n.deps ) );
            key := ShallowCopy( n );
            Unbind( key.label );
            id := Position( keys, key );
            if id <> fail and nodes[id].label = "" then nodes[id].label := n.label; fi;
        fi;
        if id = fail then
            if HasGenesisOfCell( c ) then Add( keys, key ); else Add( keys, fail ); fi;
            Add( nodes, n );
            id := Length( nodes );
        fi;
        ids[p] := id;
        return id;
    end;
    roots := List( outputs, visit );
    if ValueOption( "latex" ) = true then
        for x in [ 1 .. Length( nodes ) ] do
            VFC_LaTeXValue( nodes[x], cells[Position( ids, x )] );
        od;
    fi;
    if details <> fail then
        for x in [ 1 .. Length( nodes ) ] do
            node := nodes[x];
            node.detail := details( EvaluatedCell( cells[Position( ids, x )] ) );
            if not IsString( node.detail ) then Error( "details must return a string" ); fi;
        od;
    fi;
    # Callbacks run after structural sharing and never alter graph identity.
    rules := ValueOption( "rules" );
    if rules <> fail then
        for node in nodes do
            if IsBound( rules.(node.op) ) then
                style := rules.(node.op)( StructuralCopy( node ) );
                if not IsRecord( style ) then Error( "rule must return a record" ); fi;
                for field in RecNames( style ) do
                    if field in [ "title", "note", "label" ] then
                        if not IsStringRep( style.(field) ) then Error( "expected text" ); fi;
                    elif field = "seconds" then
                        if not IsInt( style.seconds ) or style.seconds < 1 or style.seconds > 120 then
                            Error( "expected integer seconds from 1 to 120" );
                        fi;
                    elif field = "depth" then
                        if not IsInt( style.depth ) or AbsInt( style.depth ) > 200 then
                            Error( "expected integer depth from -200 to 200" );
                        fi;
                    else
                        Error( "unknown visualization rule field ", field );
                    fi;
                od;
                node.style := style;
            fi;
        od;
    fi;
    VFC_Explain( cat, nodes );
    expand := ValueOption( "expand" );
    if expand <> fail then
        for x in [ 1 .. Length( nodes ) ] do
            child := expand( cells[Position( ids, x )], StructuralCopy( nodes[x] ) );
            if child <> fail then nodes[x].child := child; fi;
        od;
    fi;
    policy := ValueOption( "visibility" );
    if policy = fail then policy := "persistent_outputs"; fi;
    if not policy in [ "accumulate", "dependencies", "last_use", "persistent_outputs" ] then
        Error( "unknown visibility policy" );
    fi;
    # GAP-side identity index only. Do not serialize underlying category data.
    return rec( version := 5, nodes := nodes, roots := roots, visibility := policy,
        vfcLookup := function( c )
            local pos;
            pos := PositionProperty( cells, a -> IsIdenticalObj( a, c ) );
            if pos = fail then Error( "cell does not occur in this computation" ); fi;
            return ids[pos];
        end );
end );

BindGlobal( "VFC_NodeNumber", function( graph, c )
    if IsInt( c ) then
        if c < 1 or c > Length( graph.nodes ) then Error( "invalid cell ID" ); fi;
        return c;
    fi;
    return graph.vfcLookup( c );
end );

InstallGlobalFunction( SetLaTeXLabel, function( graph, c, tex )
    if not IsStringRep( tex ) or IsEmpty( tex ) then Error( "expected a nonempty LaTeX string" ); fi;
    graph.nodes[VFC_NodeNumber( graph, c )].mathLabel := tex;
end );

InstallGlobalFunction( KeepVisible, function( graph, c )
    graph.nodes[VFC_NodeNumber( graph, c )].retention := "keep";
end );

InstallGlobalFunction( HideAfterLastUse, function( graph, c )
    graph.nodes[VFC_NodeNumber( graph, c )].retention := "last_use";
end );

InstallGlobalFunction( SetVisibilityInterval, function( graph, c, first, last )
    local id;
    id := VFC_NodeNumber( graph, c );
    if not IsPosInt( first ) or not IsPosInt( last ) or first < id or last < first
       or last > Length( graph.nodes ) + 1 then
        Error( "use inclusive cell IDs from birth through the result (node count + 1)" );
    fi;
    graph.nodes[id].retention := [ first, last ];
end );

# JSON for the small closed schema above. Escape HTML delimiters even inside
# application/json script data. GAP strings here contain UTF-8 bytes.
BindGlobal( "VFC_JSON", function( value )
    local encode;
    encode := function( v )
        local s, c, k, hex;
        if IsInt( v ) then return String( v ); fi;
        if IsRecord( v ) then
            return Concatenation( "{", JoinStringsWithSeparator(
                List( Difference( RecNames( v ), [ "vfcLookup" ] ), k ->
                    Concatenation( encode( k ), ":", encode( v.(k) ) ) ), "," ), "}" );
        fi;
        if IsStringRep( v ) then
            s := ShallowCopy( "\"" );
            hex := "0123456789abcdef";
            for c in v do
                k := IntChar( c );
                if k < 32 or k in [ 34, 60, 92 ] then
                    Append( s, "\\u00" );
                    Add( s, hex[1 + QuoInt( k, 16 )] );
                    Add( s, hex[1 + k mod 16] );
                else
                    Add( s, c );
                fi;
            od;
            Add( s, CharInt( 34 ) );
            return s;
        fi;
        if IsList( v ) then
            return Concatenation( "[", JoinStringsWithSeparator( List( v, encode ), "," ), "]" );
        fi;
        Error( "invalid visualization data" );
    end;
    return encode( value );
end );

InstallGlobalFunction( ExportVisualizationToHTML, function( graph, filename )
    local template, stream;
    template := StringFile( Filename( DirectoriesPackageLibrary(
        "VisualizationsForCAP", "web" ), "player.html" ) );
    template := ReplacedString( template, "@@KATEX@@", StringFile( Filename(
        DirectoriesPackageLibrary( "VisualizationsForCAP", "web" ), "katex.min.js" ) ) );
    stream := OutputTextFile( filename, false );
    if stream = fail then Error( "cannot open output file" ); fi;
    SetPrintFormattingStatus( stream, false );
    WriteAll( stream, ReplacedString( template, "@@GRAPH@@", VFC_JSON( graph ) ) );
    CloseStream( stream );
end );
