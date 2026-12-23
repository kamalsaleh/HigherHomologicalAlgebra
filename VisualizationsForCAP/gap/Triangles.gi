# SPDX-License-Identifier: GPL-2.0-or-later
# The triangle package is optional. Its constructors are resolved at call time.
BindGlobal( "VFC_TriangleCell", function( graph, value, name, op, args, ends )
    local node;
    node := rec( label := name, op := op, kind := "object", deps := Set( args ),
        args := List( args, i -> rec( ref := i ) ) );
    if not IsEmpty( ends ) then
        node.kind := "morphism";
        node.source := ends[1];
        node.target := ends[2];
        UniteSet( node.deps, Set( ends ) );
        node.detail := Concatenation( graph.nodes[ends[1]].label, " → ", graph.nodes[ends[2]].label );
    else
        node.detail := name;
    fi;
    VFC_LaTeXValue( node, value );
    Add( graph.nodes, node );
    return Length( graph.nodes );
end );

# Inspect the actual terms and differentials of the bounded representative.
BindGlobal( "VFC_ConeComponents", function( cone )
    local C, l, u, graph, i, prev, term, d, sup, index;
    C := UnderlyingCell( cone );
    l := LowerBound( C );
    u := UpperBound( C );
    if not IsInt( l ) or not IsInt( u ) or l > u then return fail; fi;
    graph := rec( kind := "graph", nodes := [ ], roots := [ ], visibility := "persistent_outputs",
        check := "Terms and differentials of the cochain representative computed by CAP." );
    sup := i -> VFC_Index( AbsInt( i ), [ "⁰","¹","²","³","⁴","⁵","⁶","⁷","⁸","⁹" ] );
    index := function( i )
        if i < 0 then return Concatenation( "⁻", sup( i ) ); fi;
        return sup( i );
    end;
    for i in [ l .. u ] do
        term := VFC_TriangleCell( graph, C[i], Concatenation( "C", index( i ) ), "Term", [ ], [ ] );
        Add( graph.roots, term );
        if i > l then
            d := VFC_TriangleCell( graph, C^(i-1), Concatenation( "d", index( i-1 ) ),
                "Differential", [ ], [ prev, term ] );
            Add( graph.roots, d );
        fi;
        prev := term;
    od;
    return graph;
end );

# Map occurrences by their role in the triangles. Equal objects can occupy
# different vertices, while the shared sides of a rotation retain their IDs.
BindGlobal( "VFC_TriangleDiagram", function( triangles, octahedral )
    local graph, ids, cell, side, cone, shift, face, t, f, g, h, X, Y, Z, F, G, H,
          SX, SY, SF, first, second, third, fourth, n, ac, bc, ca, cb;
    graph := rec( nodes := [ ], roots := [ ], triangles := [ ], visibility := "persistent_outputs" );
    cell := { value, name, op, args } -> VFC_TriangleCell( graph, value, name, op, args, [ ] );
    side := { value, name, op, args, a, b } -> VFC_TriangleCell( graph, value, name, op, args, [ a, b ] );
    shift := { v, name, src } -> cell( v, name, "ShiftOfObject", [ src ] );
    cone := function( T, name, arrow )
        local id, child;
        id := cell( T[2], name, "StandardConeObject", [ arrow ] );
        if ValueOption( "coneComponents" ) = true then
            child := VFC_ConeComponents( T[2] );
            if child <> fail then graph.nodes[id].child := child; fi;
        fi;
        return id;
    end;
    face := function( title, arrows )
        Add( graph.triangles, rec( title := title, arrows := arrows ) );
    end;
    t := triangles[1];
    X := cell( t[0], "X", "Input", [ ] );
    Y := cell( t[1], "Y", "Input", [ ] );
    f := side( t^0, "f", "Input", [ ], X, Y );
    F := cone( t, "C₁", f );
    ac := side( t^1, "i₁", "MorphismIntoStandardConeObject", [ f ], Y, F );
    SX := shift( Range( t^2 ), "ΣX", X );
    ca := side( t^2, "p₁", "MorphismFromStandardConeObject", [ f ], F, SX );
    first := [ f, ac, ca ];
    face( "Cone of f", first );
    if not octahedral then
        t := triangles[2];
        SY := shift( Range( t^2 ), "ΣY", Y );
        n := side( t^2, "−Σf", "Rotation", [ f ], SX, SY );
        graph.nodes[n].style := rec( title := "Rotate the triangle",
            note := "The first arrow moves to the end as the negative of its shift." );
        graph.roots := [ ac, ca, n ];
        face( "Rotation", graph.roots );
        graph.title := "Mapping cone and rotation";
        graph.check := "Rotation keeps the two shared maps and replaces f by −Σf.";
    else
        t := triangles[2];
        Z := cell( t[1], "Z", "Object", [ ] );
        g := side( t^0, "g", "GivenMorphism", [ ], Y, Z );
        G := cone( t, "C₂", g );
        bc := side( t^1, "i₂", "MorphismIntoStandardConeObject", [ g ], Z, G );
        SY := shift( Range( t^2 ), "ΣY", Y );
        cb := side( t^2, "p₂", "MorphismFromStandardConeObject", [ g ], G, SY );
        second := [ g, bc, cb ];
        face( "Cone of g", second );
        t := triangles[3];
        h := side( t^0, "h", "PreCompose", [ f, g ], X, Z );
        H := cone( t, "C₃", h );
        third := [ h, side( t^1, "i₃", "MorphismIntoStandardConeObject", [ h ], Z, H ),
            side( t^2, "p₃", "MorphismFromStandardConeObject", [ h ], H, SX ) ];
        face( "Cone of g ∘ f", third );
        t := triangles[4];
        ids := [ f, g, h ];
        fourth := [ side( t^0, "u", "DomainMorphismByOctahedralAxiom", ids, F, H ),
            side( t^1, "v", "MorphismIntoConeObjectByOctahedralAxiom", ids, H, G ) ];
        SF := shift( Range( t^2 ), "ΣC₁", F );
        Add( fourth, side( t^2, "w", "MorphismFromConeObjectByOctahedralAxiom", ids, G, SF ) );
        face( "Fourth triangle", fourth );
        graph.roots := Concatenation( first, second, third, fourth );
        graph.octahedron := [ [ X, Y, Z ], [ F, H, G ], [ SX, SF, SY ] ];
        graph.title := "Octahedral axiom";
        graph.check := "C₁, C₂ and C₃ are the cones of f, g and h = g ∘ f. The fourth triangle joins C₁ to C₃ to C₂.";
    fi;
    return graph;
end );

InstallGlobalFunction( VisualizationOfExactTriangle, function( t )
    local rot;
    if not ValueGlobal( "IsStandardExactTriangle" )( t ) then
        Error( "expected a standard exact triangle" );
    fi;
    rot := ValueGlobal( "Rotation" )( t : compute_witnesses := true );
    return VFC_TriangleDiagram( [ t, rot ], false );
end );

InstallGlobalFunction( VisualizationOfOctahedron, function( f, g )
    local standard, t, u, v, w;
    standard := ValueGlobal( "StandardExactTriangle" );
    t := standard( f );
    u := standard( g );
    v := standard( PreCompose( f, g ) );
    w := ValueGlobal( "ExactTriangleByOctahedralAxiom" )( t, u, v : compute_witnesses := true );
    return VFC_TriangleDiagram( [ t, u, v, w ], true );
end );
