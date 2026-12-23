# SPDX-License-Identifier: GPL-2.0-or-later
# The augmentation occupies slot 1. Slot i+1 contains d_i for i > 0.
InstallGlobalFunction( ProjectiveResolutionForVisualization, function( M, bound )
    local r, i, step, inclusion, N, id;
    if not IsInt( bound ) or bound < 0 then Error( "expected a nonnegative degree" ); fi;
    if not IsCellInLazyCategory( M ) then Error( "expected a lazy object" ); fi;
    r := rec( maps := [ ], kernels := [ ], covers := [ ], complete := false );
    for i in [ 0 .. bound ] do
        step := ProjectiveResolutionStep( M );
        Add( r.covers, step[2] );
        if i = 0 then
            Add( r.maps, step[2] );
        else
            Add( r.maps, PreCompose( step[2], inclusion ) );
        fi;
        inclusion := step[1];
        Add( r.kernels, inclusion );
        M := Source( inclusion );
        if IsZeroForObjects( EvaluatedCell( M ) ) then
            r.complete := true;
            break;
        fi;
    od;
    r.terms := List( r.maps, Source );
    N := ValueOption( "homTarget" );
    if N <> fail then
        if IsCellInLazyCategory( N ) then N := EvaluatedCell( N ); fi;
        id := IdentityMorphism( N );
        r.homTarget := N;
        r.homTerms := List( r.terms, P -> HomomorphismStructureOnObjects( EvaluatedCell( P ), N ) );
        r.homMaps := List( r.maps{[ 2 .. Length( r.maps ) ]},
            d -> HomomorphismStructureOnMorphisms( EvaluatedCell( d ), id ) );
    fi;
    return r;
end );

BindGlobal( "VFC_Index", function( i, digits )
    return Concatenation( List( String( i ), c -> digits[IntChar( c ) - IntChar( '0' ) + 1] ) );
end );

BindGlobal( "VFC_ComponentGraph", function( maps )
    local vertices, g;
    vertices := ValueOption( "vertices" );
    if vertices <> fail and ValueOption( "expand" ) = fail then
        g := VisualizationOfComputation( maps : expand := function( x, n )
            local f;
            if not IsCapCategoryMorphism( x ) then return fail; fi;
            f := EvaluatedCell( x );
            return rec( kind := "matrix", check := "Presheaf components in the supplied vertex order.",
                frames := List( [ 1 .. Length( vertices ) ], k -> rec(
                    title := Concatenation( "Component at vertex ", String( k ) ),
                    matrix := VFC_MatrixData( f( vertices[k] ) ), changed := 0 ) ) );
        end );
    else
        g := VisualizationOfComputation( maps );
    fi;
    return g;
end );

BindGlobal( "VFC_AppendHom", function( g, r, sup )
    local i, p, a, b, obj, m, d, mat, j;
    g.homObjects := [ ];
    g.homArrows := [ ];
    if not IsBound( r.homTerms ) then return; fi;
    g.homStart := Length( g.nodes ) + 1;
    # A degree is an occurrence, even if CAP returns the same range object twice.
    for i in [ 1 .. Length( r.terms ) ] do
        p := g.vfcLookup( r.terms[i] );
        obj := rec( kind := "object", op := "HomomorphismStructureOnObjects",
            label := Concatenation( "C", sup( i-1 ) ), paired := p, deps := [ p ],
            args := [ rec( ref := p ), rec( value := "N" ) ] );
        if ApplicableMethod( RankOfObject, [ r.homTerms[i] ] ) <> fail then
            obj.detail := Concatenation( "Rank ", String( RankOfObject( r.homTerms[i] ) ) );
        fi;
        VFC_LaTeXValue( obj, r.homTerms[i] );
        Add( g.nodes, obj );
        b := Length( g.nodes );
        Add( g.roots, b );
        Add( g.homObjects, b );
        if i > 1 then
            j := g.chain[i];
            m := r.homMaps[i-1];
            d := rec( kind := "morphism", op := "HomomorphismStructureOnMorphisms",
                source := a, target := b, paired := j, deps := [ j, a, b ],
                args := [ rec( ref := j ), rec( value := "id_N" ) ],
                label := Concatenation( "δ", sup( i-2 ) ) );
            if ApplicableMethod( UnderlyingMatrix, [ m ] ) <> fail and IsHomalgMatrix( UnderlyingMatrix( m ) ) then
                mat := VFC_MatrixData( m );
                d.child := rec( kind := "matrix", frames := [ rec( title := d.label,
                    matrix := mat, changed := 0 ) ], check := "Induced map computed by CAP." );
            fi;
            VFC_LaTeXValue( d, m );
            Add( g.nodes, d );
            Add( g.roots, Length( g.nodes ) );
            Add( g.homArrows, Length( g.nodes ) );
        fi;
        a := b;
    od;
    VFC_Explain( CapCategory( r.maps[1] ), g.nodes );
end );

InstallGlobalFunction( VisualizationOfProjectiveResolution, function( r )
    local g, sub, sup, i, label, degree;
    sub := i -> VFC_Index( i, [ "₀","₁","₂","₃","₄","₅","₆","₇","₈","₉" ] );
    sup := i -> VFC_Index( i, [ "⁰","¹","²","³","⁴","⁵","⁶","⁷","⁸","⁹" ] );
    g := VFC_ComponentGraph( r.maps );
    g.layout := "chain";
    g.chain := ShallowCopy( g.roots );
    g.title := "Projective resolution";
    if r.complete then
        g.check := "The next syzygy vanishes.";
    else
        g.check := "Truncated at the requested degree. The next syzygy is nonzero.";
    fi;
    label := function( x, text )
        local n;
        n := g.nodes[g.vfcLookup( x )];
        if n.label = "" then n.label := text; fi;
    end;
    label( Range( r.maps[1] ), "M" );
    label( r.maps[1], "ε" );
    for i in [ 1 .. Length( r.maps ) ] do
        label( r.terms[i], Concatenation( "P", sub( i-1 ) ) );
        if i > 1 then
            label( r.maps[i], Concatenation( "d", sub( i-1 ) ) );
            label( r.covers[i], Concatenation( "p", sub( i-1 ) ) );
            label( r.kernels[i-1], Concatenation( "ι", sub( i-1 ) ) );
            label( Source( r.kernels[i-1] ), Concatenation( "Ω", sup( i-1 ) ) );
        fi;
    od;
    degree := ValueOption( "extDegree" );
    if degree <> fail and not VFC_ExtDegreeAvailable( r, degree ) then
        Error( "Ext requires homTarget and a nonnegative degree with an outgoing map or a completed final term" );
    fi;
    if IsBound( r.homTerms ) then
        g.title := "Projective resolution and Hom(−, N)";
        g.check := Concatenation( g.check, "  Cⁱ = Hom(Pᵢ, N). Only the projective terms enter the cochain complex." );
        VFC_AppendHom( g, r, sup );
    fi;
    if degree <> fail then VFC_AppendExt( g, r, degree, sup ); fi;
    return g;
end );
