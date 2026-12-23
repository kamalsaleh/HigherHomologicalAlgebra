# SPDX-License-Identifier: GPL-2.0-or-later
# Read local declarations once per package. Keep overloads distinct by arity.
BindGlobal( "VFC_DocIndex", rec( ) );
BindGlobal( "VFC_Documentation", function( pkg, op, arity )
    local index, dir, file, lines, i, line, doc, fields, key, text, part;
    if not IsBound( VFC_DocIndex.(pkg) ) then
        index := rec( );
        for dir in DirectoriesPackageLibrary( pkg, "gap" ) do
            for file in Filtered( DirectoryContents( dir ), f -> EndsWith( f, ".gd" ) ) do
                lines := SplitString( StringFile( Filename( dir, file ) ), "\n" );
                doc := fail;
                for i in [ 1 .. Length( lines ) ] do
                    line := lines[i];
                    if StartsWith( line, "#! @Description" ) then
                        doc := rec( file := Concatenation( pkg, "/gap/", file ),
                                    line := i, description := "" );
                        part := "description";
                    elif doc <> fail and StartsWith( line, "#!" ) then
                        text := NormalizedWhitespace( line{[ 3 .. Length( line ) ]} );
                        if StartsWith( text, "@Arguments " ) then
                            doc.params := List( SplitString( text{[ 12 .. Length( text ) ]}, "," ), NormalizedWhitespace );
                            part := "";
                        elif StartsWith( text, "@Returns " ) then
                            doc.returns := text{[ 10 .. Length( text ) ]};
                            part := "";
                        elif StartsWith( text, "@" ) then
                            part := "";
                        elif part = "description" then
                            doc.description := Concatenation( doc.description, " ", text );
                        fi;
                    elif doc <> fail and line <> "" then
                        if IsBound( doc.params ) and
                           ( StartsWith( line, "DeclareOperation(" ) or StartsWith( line, "DeclareAttribute(" ) ) then
                            fields := SplitString( line, "\"" );
                            if Length( fields ) >= 2 then
                                key := Concatenation( fields[2], "/", String( Length( doc.params ) ) );
                                doc.description := NormalizedWhitespace( doc.description );
                                if not IsBound( index.(key) ) then index.(key) := doc; fi;
                            fi;
                        fi;
                        doc := fail;
                    fi;
                od;
            od;
        od;
        VFC_DocIndex.(pkg) := index;
    fi;
    key := Concatenation( op, "/", String( arity ) );
    if IsBound( VFC_DocIndex.(pkg).(key) ) then return VFC_DocIndex.(pkg).(key); fi;
    return fail;
end );

BindGlobal( "VFC_Words", function( op )
    local result, i;
    result := "";
    for i in [ 1 .. Length( op ) ] do
        if i > 1 and IsUpperAlphaChar( op[i] ) and IsLowerAlphaChar( op[i-1] ) then
            Add( result, ' ' );
        fi;
        Add( result, op[i] );
    od;
    return LowercaseString( result );
end );

# Extract short English output phrases only. Never evaluate documentation
# or getter strings. Unrecognized TeX remains available in the inspector.
BindGlobal( "VFC_OutputPhrase", function( doc )
    local marker, start, words, word, result, raw;
    marker := "The output is ";
    start := PositionSublist( doc.description, marker );
    if start = fail then return fail; fi;
    raw := doc.description{[ start + Length( marker ) .. Length( doc.description ) ]};
    words := SplitString( raw, " " );
    result := [ ];
    for word in words do
        if not ForAll( word, IsAlphaChar ) or word in
            [ "of", "from", "to", "into", "in", "with", "which", "that", "such", "for" ] then break; fi;
        Add( result, word );
    od;
    if Length( result ) < 2 or Length( result ) > 6 or not result[1] in [ "a", "an", "the" ] then
        return fail;
    fi;
    return rec( article := result[1], noun := JoinStringsWithSeparator( result{[ 2 .. Length( result ) ]}, " " ),
                raw := raw );
end );

BindGlobal( "VFC_SelectedDerivation", function( cat, op )
    local d, owl;
    if not IsBound( cat!.derivations_weight_list ) then return fail; fi;
    owl := cat!.derivations_weight_list;
    if not IsBound( owl!.operation_derivations.(op) ) then return fail; fi;
    d := DerivationOfOperation( owl, op );
    if d = fail then return fail; fi;
    return Description( d );
end );

# A phrase contains literal strings and cell references. Labels can still
# change after extraction, e.g. when an expanded graph gets its own names.
BindGlobal( "VFC_Explain", function( cat, nodes )
    local n, i, args, meta, pkg, doc, phrase, info, layer, d, title,
          j, refs, pattern, parts, self, output, first, second;
    for i in [ 1 .. Length( nodes ) ] do
        n := nodes[i];
        self := rec( ref := i );
        args := Filtered( n.args, a -> not ( IsRecord( a ) and IsBound( a.category ) ) );
        title := VFC_Words( n.op );
        info := rec( origin := "signature" );
        parts := [ self, " is the result of ", n.op, "(" ];
        for j in [ 1 .. Length( args ) ] do
            if j > 1 then Add( parts, ", " ); fi;
            Add( parts, args[j] );
        od;
        Append( parts, [ ")." ] );
        if n.op = "Input" then
            info.origin := "input";
            parts := [ self, " is a given ", n.kind, "." ];
        elif IsBound( CAP_INTERNAL_METHOD_NAME_RECORD.(n.op) ) then
            meta := CAP_INTERNAL_METHOD_NAME_RECORD.(n.op);
            info.signature := meta.input_arguments_names;
            info.result := meta.return_type;
            info.filters := List( meta.filter_list, String );
            if IsBound( meta.dual_operation ) and IsString( meta.dual_operation ) then
                info.dual := meta.dual_operation;
            fi;
            for layer in [ "lazy", "underlying" ] do
                if layer = "lazy" then d := VFC_SelectedDerivation( cat, n.op );
                else d := VFC_SelectedDerivation( UnderlyingCategory( cat ), n.op ); fi;
                if d <> fail then info.(layer) := d; fi;
            od;
            pkg := First( SortedList( RecNames( CAP_INTERNAL_METHOD_NAME_RECORDS_BY_PACKAGE ) ),
                p -> IsBound( CAP_INTERNAL_METHOD_NAME_RECORDS_BY_PACKAGE.(p).(n.op) ) );
            doc := fail;
            if pkg <> fail then doc := VFC_Documentation( pkg, n.op, Length( args ) ); fi;
            if doc <> fail then
                info.doc := doc;
                phrase := VFC_OutputPhrase( doc );
                if phrase <> fail and Length( meta.filter_list ) = Length( args ) + 1 then
                    title := phrase.noun;
                    output := Concatenation( phrase.article, " ", title );
                    refs := Filtered( args, a -> IsRecord( a ) and IsBound( a.ref ) );
                    if Length( args ) = 1 and Length( refs ) = 1 then
                        # Match a documented unary result to its formal argument.
                        pattern := Concatenation( " of $", doc.params[1], "$" );
                        if PositionSublist( phrase.raw, pattern ) <> fail and
                           PositionSublist( phrase.raw, "$" ) = PositionSublist( phrase.raw, pattern ) + 4 then
                            first := PositionSublist( phrase.raw, pattern );
                            if IsBound( n.source ) and StartsWith( phrase.raw, Concatenation( output, " from " ) )
                               and n.target = refs[1].ref and IsBound( meta.output_range_getter_string )
                               and meta.output_range_getter_string = meta.input_arguments_names[2] then
                                parts := [ self, " is ", output, " from ", rec( ref := n.source ),
                                           " to ", args[1], "." ];
                            else
                                parts := [ self, " is ", phrase.raw{[ 1 .. first-1 ]}, " of ", args[1], "." ];
                            fi;
                            info.origin := "AutoDoc";
                        elif PositionSublist( phrase.raw, Concatenation( "\\", doc.params[1] ) ) <> fail
                             and meta.filter_list[2] = "morphism" then
                            parts := [ self, " is ", output, " of ", args[1], "." ];
                            info.origin := "AutoDoc";
                        fi;
                    elif Length( args ) = 2 and Length( refs ) = 2 then
                        first := Concatenation( "\\", doc.params[1] );
                        second := Concatenation( "\\", doc.params[2] );
                        if PositionSublist( phrase.raw, Concatenation( second, " \\circ ", first ) ) <> fail then
                            parts := [ "Follow ", args[1], " with ", args[2], " to obtain ", self, "." ];
                            info.origin := "AutoDoc";
                        fi;
                    fi;
                fi;
            fi;
        fi;
        if info.origin = "signature" and IsBound( info.underlying ) then
            Append( parts, [ " CAP uses the derivation “", info.underlying, "”." ] );
            info.origin := "derivation";
        fi;
        info.title := Concatenation( UppercaseString( title{[1]} ), title{[2..Length(title)]} );
        info.parts := parts;
        n.explanation := info;
    od;
end );
