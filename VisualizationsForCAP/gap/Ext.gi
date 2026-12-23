# SPDX-License-Identifier: GPL-2.0-or-later
# A truncated complex determines cohomology only before its last term.
BindGlobal( "VFC_ExtDegreeAvailable", function( r, n )
    return IsBound( r.homTerms ) and IsInt( n ) and n >= 0 and
        ( n < Length( r.homMaps ) or ( r.complete and n = Length( r.homMaps ) ) );
end );

# Trace in the range of the homomorphism structure. Equal vector spaces
# in consecutive degrees must remain distinct occurrences in the diagram.
BindGlobal( "VFC_AppendExt", function( g, r, n, sup )
    local L, term, C, incoming, outgoing, boundaries, cycles, lift, quotient,
          trace, ids, x, node, new, i, bind, remap, result, suffix, rank, matrices;
    L := LazyCategory( CapCategory( r.homTerms[n+1] ) : optimize := 0 );
    term := k -> CreateCapCategoryObjectWithAttributes( L, EvaluatedCell, r.homTerms[k+1] );
    C := term( n );
    if n = 0 then
        incoming := UniversalMorphismFromZeroObject( C );
    else
        incoming := AsMorphismInLazyCategory( term( n-1 ), r.homMaps[n], C );
    fi;
    if n = Length( r.homMaps ) then
        outgoing := UniversalMorphismIntoZeroObject( C );
    else
        outgoing := AsMorphismInLazyCategory( C, r.homMaps[n+1], term( n+1 ) );
    fi;
    boundaries := ImageEmbedding( incoming );
    cycles := KernelEmbedding( outgoing );
    lift := KernelLift( outgoing, boundaries );
    quotient := CokernelProjection( lift );
    result := Range( quotient );
    suffix := sup( n );
    SetLabel( Source( boundaries ), Concatenation( "B", suffix ) );
    SetLabel( Source( cycles ), Concatenation( "Z", suffix ) );
    SetLabel( result, Concatenation( "Ext", suffix ) );
    SetLabel( boundaries, "b" );
    SetLabel( cycles, "z" );
    SetLabel( lift, "ι" );
    SetLabel( quotient, "π" );
    rank := function( value )
        if IsCapCategoryObject( value ) and ApplicableMethod( RankOfObject, [ value ] ) <> fail then
            return Concatenation( "Rank ", String( RankOfObject( value ) ) );
        fi;
        return "";
    end;
    matrices := function( value, info )
        local m;
        if not IsCapCategoryMorphism( value ) then return fail; fi;
        m := EvaluatedCell( value );
        if ApplicableMethod( UnderlyingMatrix, [ m ] ) = fail or not IsHomalgMatrix( UnderlyingMatrix( m ) ) then
            return fail;
        fi;
        return rec( kind := "matrix", check := "Computed in the range of the Hom structure.",
            frames := [ rec( title := info.op, matrix := VFC_MatrixData( m ), changed := 0 ) ] );
    end;
    trace := VisualizationOfComputation( [ cycles, boundaries, lift, quotient ] :
        details := rank, expand := matrices );
    ids := [ ];
    bind := function( value, id )
        ids[trace.vfcLookup( value )] := id;
    end;
    bind( C, g.homObjects[n+1] );
    if n > 0 then
        bind( incoming, g.homArrows[n] );
        bind( Source( incoming ), g.homObjects[n] );
    fi;
    if n < Length( r.homMaps ) then
        bind( outgoing, g.homArrows[n+1] );
        bind( Range( outgoing ), g.homObjects[n+2] );
    fi;
    # Translate graph references, including the references in AutoDoc prose.
    remap := function( a )
        if IsRecord( a ) and IsBound( a.ref ) then return rec( ref := ids[a.ref] ); fi;
        if IsList( a ) and not IsString( a ) then return List( a, remap ); fi;
        return a;
    end;
    g.extStart := Length( g.nodes ) + 1;
    for i in [ 1 .. Length( trace.nodes ) ] do
        if IsBound( ids[i] ) then continue; fi;
        node := trace.nodes[i];
        ids[i] := Length( g.nodes ) + 1;
        node.deps := List( node.deps, j -> ids[j] );
        node.args := remap( node.args );
        node.explanation.parts := remap( node.explanation.parts );
        if IsBound( node.source ) then
            node.source := ids[node.source];
            node.target := ids[node.target];
        elif node.op = "ZeroObject" then
            node.label := "0";
        fi;
        Add( g.nodes, node );
    od;
    new := value -> ids[trace.vfcLookup( value )];
    g.ext := rec( degree := n, center := new( C ), cycles := new( Source( cycles ) ),
        boundaries := new( Source( boundaries ) ), result := new( result ) );
    for x in [ cycles, boundaries, lift, quotient ] do Add( g.roots, new( x ) ); od;
    g.title := Concatenation( "Computing Ext", suffix, "(M, N)" );
    g.check := Concatenation( g.check, "  Ext", suffix, " = Z", suffix, " / B", suffix, "." );
end );
