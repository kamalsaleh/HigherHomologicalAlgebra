# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( AuslanderReitenComponent, [ IsCapCategoryObject, IsInt ],
  function( X, depth )
    return AuslanderReitenComponent( X, depth, function( Y, ending )
        local C;
        C := CapCategory( Y );
        if ending and CanCompute( C, "AuslanderReitenTriangleEndingInOrFail" ) then
            return AuslanderReitenTriangleEndingInOrFail( C, Y );
        elif not ending and CanCompute( C, "AuslanderReitenTriangleStartingInOrFail" ) then
            return AuslanderReitenTriangleStartingInOrFail( C, Y );
        fi;
        return fail;
    end );
end );

InstallMethod( AuslanderReitenComponent, [ IsCapCategoryObject, IsInt, IsFunction ],
  function( X, depth, triangle )
    local C, vertices, depths, arrows, meshes, unresolved, identify, expand,
          i, indices, residue, a, d, tau, sigma, m, j, period;
    C := CapCategory( X );
    if depth < 0 or IsIndecomposableObjectOrFail( C, X ) <> true then
        Error( "expected an indecomposable seed and a nonnegative depth" );
    fi;
    vertices := [ X ];
    depths := [ 0 ];
    arrows := [ ];
    meshes := [ ];
    unresolved := [ ];

    # Between indecomposables the nonunits form the radical subspace.
    # Thus if an isomorphism exists some basis element is invertible.
    identify := function( Y )
        local k, u;
        for k in [ 1 .. Length( vertices ) ] do
            if IsEqualForObjects( C, vertices[k], Y ) then
                return [ k, IdentityMorphism( Y ) ];
            fi;
            u := First( BasisOfExternalHom( C, vertices[k], Y ), IsIsomorphism );
            if not IsIdenticalObj( u, fail ) then
                return [ k, u ];
            fi;
        od;
        return [ fail, fail ];
    end;

    expand := function( k, ending )
        local t, pair, dec, terms, h, Y, id, f, g, src, dst, edge;
        t := triangle( vertices[k], ending );
        if IsIdenticalObj( t, fail ) then
            Add( unresolved, [ k, ending ] );
            return;
        fi;
        if ending then
            pair := t{[ 1, 2 ]};
        else
            pair := t{[ 2, 3 ]};
        fi;
        dec := KrullSchmidtDecompositionOfObjectOrFail( C, Range( pair[1] ) );
        if IsIdenticalObj( dec, fail ) then
            Add( unresolved, [ k, ending ] );
            return;
        fi;
        terms := [ ];
        for h in [ 1 .. Length( dec[1] ) ] do
            Y := Source( dec[1][h] );
            id := identify( Y );
            if id[1] = fail then
                Add( vertices, Y );
                Add( depths, depths[k] + 1 );
                id := [ Length( vertices ), IdentityMorphism( Y ) ];
            fi;
            f := PreCompose( [ pair[1], dec[2][h], Inverse( id[2] ) ] );
            g := PreCompose( [ id[2], dec[1][h], pair[2] ] );
            Add( terms, [ f, g ] );
            if ending then
                src := id[1];
                dst := k;
            else
                src := k;
                dst := id[1];
            fi;
            # Keep one choice of basis when the other endpoint is expanded.
            edge := First( arrows, e -> e.source = src and e.target = dst );
            if edge = fail then
                edge := rec( source := src, target := dst, ending := ending, maps := [ ] );
                Add( arrows, edge );
            fi;
            if edge.ending = ending then
                if ending then
                    Add( edge.maps, g );
                else
                    Add( edge.maps, f );
                fi;
            fi;
        od;
        Add( meshes, rec( vertex := k, ending := ending, triangle := t, terms := terms ) );
    end;

    i := 1;
    while i <= Length( vertices ) and depths[i] < depth do
        expand( i, true );
        expand( i, false );
        i := i + 1;
    od;
    indices := [ 1 .. Length( vertices ) ];
    residue := List( vertices, Y -> DimensionOfExternalHom( Y, Y )
        - Length( BasisOfJacobsonRadicalOfEndomorphismAlgebra( Y ) ) );
    for a in arrows do
        if a.ending then
            d := Length( a.maps ) * residue[a.source];
        else
            d := Length( a.maps ) * residue[a.target];
        fi;
        a.valuation := [ d / residue[a.source], d / residue[a.target] ];
    od;
    tau := List( indices, k -> fail );
    for m in meshes do
        if m.ending then
            tau[m.vertex] := identify( Source( m.triangle[1] ) )[1];
        else
            j := identify( Range( m.triangle[3] ) )[1];
            if j <> fail then
                tau[j] := m.vertex;
            fi;
        fi;
    od;
    sigma := List( vertices, Y -> identify( ShiftOfObject( Y ) )[1] );
    period := function( perm, k )
        local n, pos;
        pos := k;
        for n in indices do
            pos := perm[pos];
            if pos = fail then
                return fail;
            elif pos = k then
                return n;
            fi;
        od;
        return fail;
    end;
    return rec( vertices := vertices, depths := depths, arrows := arrows,
        meshes := meshes, translation := tau, suspension := sigma,
        translationPeriods := List( indices, k -> period( tau, k ) ),
        suspensionPeriods := List( indices, k -> period( sigma, k ) ),
        unresolved := unresolved );
end );

InstallGlobalFunction( DotOfAuslanderReitenComponent, function( r )
    local lines, i, a;
    lines := [ "digraph AR {", "rankdir=LR;", "node [shape=circle];",
        "label=\"Dashed: translation    Dotted: suspension\";" ];
    for i in [ 1 .. Length( r.vertices ) ] do
        Add( lines, Concatenation( String( i ), " [group=\"", String( r.depths[i] ), "\"];" ) );
        if r.translation[i] <> fail then
            Add( lines, Concatenation( String( i ), " -> ", String( r.translation[i] ),
                " [style=dashed,constraint=false];" ) );
        fi;
        if r.suspension[i] <> fail then
            Add( lines, Concatenation( String( i ), " -> ", String( r.suspension[i] ),
                " [style=dotted,constraint=false];" ) );
        fi;
    od;
    for a in r.arrows do
        Add( lines, Concatenation( String( a.source ), " -> ", String( a.target ),
            " [label=\"", String( a.valuation ), "\"];" ) );
    od;
    return Concatenation( JoinStringsWithSeparator( lines, "\n" ), "\n}\n" );
end );
