# SPDX-License-Identifier: GPL-2.0-or-later
# Exact teaching replay over Q. Store entries as strings, including fractions.
BindGlobal( "VFC_MatrixData", function( m )
    local mat;
    mat := UnderlyingMatrix( m );
    return rec( rows := NumberRows( mat ), cols := NumberColumns( mat ),
        data := List( EntriesOfHomalgMatrixAsListList( mat ), row -> List( row, String ) ) );
end );

BindGlobal( "VFC_Reduction", function( mat )
    local rows, frames, capture, r, c, k, i, q, tmp, order;
    rows := List( mat.data, row -> List( row, Rat ) );
    order := [ 1 .. mat.rows ];
    frames := [ ];
    capture := function( title, changed )
        Add( frames, rec( title := title, changed := changed, order := ShallowCopy( order ),
            matrix := rec( rows := mat.rows, cols := mat.cols,
                data := List( rows, row -> List( row, String ) ) ) ) );
    end;
    capture( "Original matrix", 0 );
    r := 1;
    for c in [ 1 .. mat.cols ] do
        if r > mat.rows then break; fi;
        k := First( [ r .. mat.rows ], i -> rows[i][c] <> 0 );
        if k = fail then continue; fi;
        if k <> r then
            tmp := order[k]; order[k] := order[r]; order[r] := tmp;
            tmp := rows[k]; rows[k] := rows[r]; rows[r] := tmp;
            capture( Concatenation( "Swap rows ", String( r ), " and ", String( k ) ), r );
        fi;
        q := rows[r][c];
        if q <> 1 then
            rows[r] := rows[r] / q;
            capture( Concatenation( "Divide row ", String( r ), " by ", String( q ) ), r );
        fi;
        for i in [ 1 .. mat.rows ] do
            if i <> r and rows[i][c] <> 0 then
                q := rows[i][c];
                rows[i] := rows[i] - q * rows[r];
                capture( Concatenation( "R", String( i ), " ← R", String( i ),
                    " − (", String( q ), ") R", String( r ) ), i );
            fi;
        od;
        r := r + 1;
    od;
    capture( Concatenation( "Reduced form · rank ", String( r - 1 ) ), 0 );
    return rec( kind := "matrix", rank := r - 1, frames := frames );
end );

InstallGlobalFunction( MatrixVisualizationDetails, function( c )
    if IsCapCategoryObject( c ) then
        return Concatenation( "Dimension ", String( Dimension( c ) ) );
    fi;
    return Concatenation( "Dimensions ", String( Dimension( Source( c ) ) ), " → ",
        String( Dimension( Range( c ) ) ) );
end );

InstallGlobalFunction( RationalMatrixVisualization, function( c, n )
    local a, m, result, q, child, args, op;
    if n.op = "CokernelObject" then
        a := EvaluatedCell( GenesisOfCellArguments( c )[2] );
        m := VFC_MatrixData( a );
        result := VFC_Reduction( m );
        q := CokernelProjection( a );
        Assert( 0, IsZeroForMorphisms( PreCompose( a, q ) ) );
        Assert( 0, Dimension( Range( q ) ) = m.cols - result.rank );
        child := VFC_MatrixData( q );
        Assert( 0, VFC_Reduction( child ).rank = child.cols );
        result.preview := Length( result.frames ) + 1;
        Add( result.frames, rec( title := "CAP quotient projection q", changed := 0, matrix := child ) );
        Add( result.frames, rec( title := "Check D q = 0", changed := 0,
            matrix := VFC_MatrixData( PreCompose( a, q ) ) ) );
        result.check := Concatenation( "dim coker D = ", String( m.cols ), " − ",
            String( result.rank ), " = ", String( child.cols ), ". Projection has full column rank." );
        return result;
    elif IsCapCategoryMorphism( c ) then
        result := VFC_Reduction( VFC_MatrixData( EvaluatedCell( c ) ) );
        if n.op in [ "PreCompose", "AdditionForMorphisms" ] then
            args := List( Filtered( GenesisOfCellArguments( c ), IsCapCategoryMorphism ), EvaluatedCell );
            if n.op = "PreCompose" then op := "A B"; else op := "A + B"; fi;
            result.preview := 3;
            result.frames[1].title := Concatenation( "CAP result · ", op );
            Add( result.frames, rec( title := "Second operand B", changed := 0,
                matrix := VFC_MatrixData( args[2] ) ), 1 );
            Add( result.frames, rec( title := "First operand A", changed := 0,
                matrix := VFC_MatrixData( args[1] ) ), 1 );
        fi;
        return result;
    fi;
    return fail;
end );

# Recompute the same span in a restricted lazy basis. Compare the cocones
# by the unique maps in both directions, allowing different quotient bases.
InstallGlobalFunction( PushoutVisualizationExpander, function( C, details )
    local L;
    L := LazyCategoryForVisualization( C );
    return function( c, n )
        local span, lifted, P, legs, actual, original, to, back, graph, i;
        if n.op <> "Pushout" then return RationalMatrixVisualization( c, n ); fi;
        span := List( GenesisOfCellArguments( c )[2], EvaluatedCell );
        lifted := List( span, m -> m / L );
        P := Pushout( lifted );
        legs := List( [ 1 .. Length( span ) ], i -> InjectionOfCofactorOfPushout( lifted, i ) );
        actual := List( legs, EvaluatedCell );
        original := List( [ 1 .. Length( span ) ], i -> InjectionOfCofactorOfPushout( span, i ) );
        to := UniversalMorphismFromPushout( span, actual );
        back := InverseForMorphisms( to );
        Assert( 0, IsEqualForObjects( Source( to ), EvaluatedCell( c ) ) );
        Assert( 0, IsEqualForObjects( Range( to ), EvaluatedCell( P ) ) );
        Assert( 0, IsEqualToIdentityMorphism( PreCompose( to, back ) ) );
        Assert( 0, IsEqualToIdentityMorphism( PreCompose( back, to ) ) );
        for i in [ 1 .. Length( span ) ] do
            Assert( 0, IsCongruentForMorphisms( PreCompose( original[i], to ), actual[i] ) );
        od;
        graph := VisualizationOfComputation( Concatenation( [ P ], legs ) :
            details := details, expand := RationalMatrixVisualization, rules := rec( ) );
        graph.nodes[graph.roots[1]].label := "P";
        for i in [ 1 .. Length( legs ) ] do
            graph.nodes[graph.roots[i+1]].label := Concatenation( "j", String( i ) );
        od;
        graph.kind := "graph";
        graph.check := "CAP verified the comparison isomorphism and every leg.";
        graph.comparison := VFC_MatrixData( to );
        return graph;
    end;
end );

# A signed path is supplied by the caller because honest representatives
# alone do not retain their generalized factors.
InstallGlobalFunction( GeneralizedPathVisualization, function( maps, signs, result, labels )
    local factors, honest, nodes, roots, i, m, op, caption, rep, reverse;
    factors := List( maps, ValueGlobal( "AsGeneralizedMorphism" ) );
    for i in [ 1 .. Length( maps ) ] do
        if signs[i] = -1 then
            factors[i] := ValueGlobal( "PseudoInverse" )( factors[i] );
        elif signs[i] <> 1 then
            Error( "path signs must be 1 or -1" );
        fi;
    od;
    honest := ValueGlobal( "HonestRepresentative" )( PreCompose( factors ) );
    Assert( 0, IsCongruentForMorphisms( EvaluatedCell( honest ), EvaluatedCell( result ) ) );
    nodes := [ ];
    roots := [ ];
    for i in [ 1 .. Length( maps ) + 1 ] do
        Add( nodes, rec( kind := "object", op := "Input", label := Concatenation( "Y", String( i ) ),
            deps := [ ], args := [ ] ) );
    od;
    for i in [ 1 .. Length( maps ) ] do
        reverse := signs[i] = -1;
        m := EvaluatedCell( maps[i] );
        if reverse then
            nodes[i].detail := MatrixVisualizationDetails( Range( m ) );
            nodes[i+1].detail := MatrixVisualizationDetails( Source( m ) );
        else
            nodes[i].detail := MatrixVisualizationDetails( Source( m ) );
            nodes[i+1].detail := MatrixVisualizationDetails( Range( m ) );
        fi;
        op := "AsGeneralizedMorphism";
        caption := "Regard the ordinary map as a generalized morphism.";
        if reverse then
            op := "PseudoInverse";
            caption := "Reverse the relation. The matrix shown belongs to the original forward map, not an inverse matrix.";
        fi;
        rep := rec( kind := "morphism", op := op, source := i, target := i + 1,
            deps := [ i, i + 1 ], args := [ ], label := labels[i],
            style := rec( title := op, note := caption ),
            child := VFC_Reduction( VFC_MatrixData( m ) ) );
        VFC_LaTeXValue( rep, m );
        if reverse then
            VFC_LaTeXValue( nodes[i], Range( m ) );
            VFC_LaTeXValue( nodes[i+1], Source( m ) );
        else
            VFC_LaTeXValue( nodes[i], Source( m ) );
            VFC_LaTeXValue( nodes[i+1], Range( m ) );
        fi;
        Add( nodes, rep );
        Add( roots, Length( nodes ) );
    od;
    Add( nodes, rec( kind := "morphism", op := "HonestRepresentative", label := "δ",
        source := 1, target := Length( maps ) + 1, args := [ ], deps := ShallowCopy( roots ),
        style := rec( title := "Honest representative", note := "CAP verified equality with the original connecting morphism." ),
        child := VFC_Reduction( VFC_MatrixData( EvaluatedCell( honest ) ) ) ) );
    Add( roots, Length( nodes ) );
    VFC_LaTeXValue( Last( nodes ), EvaluatedCell( honest ) );
    return rec( kind := "graph", nodes := nodes, roots := roots,
        check := "Signed path checked against its honest representative." );
end );
