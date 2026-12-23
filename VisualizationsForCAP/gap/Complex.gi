# SPDX-License-Identifier: GPL-2.0-or-later
# The caller supplies a finite projective replacement q: P -> X ending
# in degree zero. Use a separate occurrence for every term, even if equal.
InstallGlobalFunction( VisualizationOfResolvedCochainComplex, function( q, N )
    local P, X, L, term, obj, sup, x, p, dx, dp, comparison, maps, i, g, r,
          k, n, id, label, order;
    P := Source( q );
    X := Range( q );
    if not IsInt( LowerBound( P ) ) or not IsInt( LowerBound( X ) ) or
       UpperBound( P ) <> 0 or UpperBound( X ) <> 0 or LowerBound( P ) > LowerBound( X ) then
        Error( "expected finite cochain complexes with lower(P) <= lower(X) and upper bounds zero" );
    fi;
    L := LazyCategory( CapCategory( X[0] ) : optimize := 0 );
    obj := value -> CreateCapCategoryObjectWithAttributes( L, EvaluatedCell, value );
    sup := i -> VFC_Index( i, [ "⁰","¹","²","³","⁴","⁵","⁶","⁷","⁸","⁹" ] );
    label := function( value, prefix, degree )
        local sign;
        sign := "";
        if degree < 0 then sign := "⁻"; fi;
        SetLabel( value, Concatenation( prefix, sign, sup( AbsInt( degree ) ) ) );
        return value;
    end;
    term := function( B, prefix )
        return List( [ 0 .. -LowerBound( B ) ], i -> label( obj( B[-i] ), prefix, -i ) );
    end;
    x := term( X, "X" );
    p := term( P, "P" );
    dx := List( [ 2 .. Length( x ) ], i -> label(
        AsMorphismInLazyCategory( x[i], X^(1-i), x[i-1] ), "a", 1-i ) );
    dp := List( [ 2 .. Length( p ) ], i -> label(
        AsMorphismInLazyCategory( p[i], P^(1-i), p[i-1] ), "d", 1-i ) );
    comparison := List( [ 1 .. Length( x ) ], i -> label(
        AsMorphismInLazyCategory( p[i], q[1-i], x[i] ), "q", 1-i ) );
    maps := Concatenation( dx, [ comparison[1] ] );
    for i in [ 2 .. Length( p ) ] do
        Add( maps, dp[i-1] );
        if i <= Length( x ) then Add( maps, comparison[i] ); fi;
    od;
    g := VFC_ComponentGraph( maps );
    g.chain := List( Concatenation( [ comparison[1] ], dp ), g.vfcLookup );
    g.complexRows := [ List( x, g.vfcLookup ), List( p, g.vfcLookup ) ];
    g.layout := "chain";
    # Component values come from the supplied complex morphism. Its
    # internal resolution algorithm is not part of this lazy graph.
    for i in [ 1 .. Length( p ) ] do
        order := [ p[i] ];
        if i > 1 then Add( order, dp[i-1] ); fi;
        for k in order do
            n := g.nodes[g.vfcLookup( k )];
            n.op := "ProjectiveResolution";
            n.style := rec( title := "Projective resolution", note := "Component of the projective replacement supplied by ComplexesCategories." );
        od;
        if i <= Length( x ) then
            n := g.nodes[g.vfcLookup( comparison[i] )];
            n.op := "QuasiIsomorphismFromProjectiveResolution";
            n.style := rec( title := "Comparison map", note := "Component of the quasi-isomorphism from the projective replacement." );
        fi;
    od;
    id := IdentityMorphism( N );
    r := rec( terms := p, maps := maps,
        homTerms := List( p, t -> HomomorphismStructureOnObjects( EvaluatedCell( t ), N ) ),
        homMaps := List( dp, d -> HomomorphismStructureOnMorphisms( EvaluatedCell( d ), id ) ) );
    VFC_AppendHom( g, r, sup );
    Add( g.complexRows, g.homObjects );
    g.title := "Projective replacement and Hom(−, N)";
    g.check := "From bottom to top · X, its projective replacement P, and Hom(P, N). Zero terms beyond the bounds are omitted.";
    return g;
end );
