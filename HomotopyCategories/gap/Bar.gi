# SPDX-License-Identifier: GPL-2.0-or-later

# Indices of vertices and basis elements, in path order.
BindGlobal( "BAR_STRINGS_OR_FAIL", function( indices, hom, free )
    local level, strings, next, s, j, h;
    level := List( indices, i -> [ [ i ], [ ] ] );
    strings := ShallowCopy( level );
    while not IsEmpty( level ) do
        next := [ ];
        for s in level do
            for j in indices do
                if Last( s[1] ) <> j then
                    for h in [ 1 .. Length( hom( Last( s[1] ), j ) ) ] do
                        if j in s[1] then
                            return fail;
                        fi;
                        Add( next, [ Concatenation( s[1], [ j ] ), Concatenation( s[2], [ h ] ) ] );
                    od;
                fi;
            od;
        od;
        Append( strings, next );
        if free then
            break;
        fi;
        level := next;
    od;
    return strings;
end );

# Return the deleted vertex and its signed face. At the ends this
# carries a morphism, in the interior a structure coefficient.
BindGlobal( "BAR_FACE", function( hom, compose, r, c )
    local v, e, m, edge, pos, a, z;
    v := r.v;
    e := r.e;
    m := Length( e );
    if m <> Length( c.e ) + 1 then
        return fail;
    fi;
    edge := i -> hom( v[i], v[i+1] )[e[i]];
    pos := PositionProperty( [ 1 .. m+1 ], i -> not v[i] in c.v );
    if pos = fail or Concatenation( v{[ 1 .. pos-1 ]}, v{[ pos+1 .. m+1 ]} ) <> c.v then
        return fail;
    elif pos = 1 then
        if e{[ 2 .. m ]} = c.e then
            return [ 1, edge( 1 ) ];
        fi;
    elif pos = m+1 then
        if e{[ 1 .. m-1 ]} = c.e then
            return [ -1, (-1)^m * edge( m ) ];
        fi;
    elif e{[ 1 .. pos-2 ]} = c.e{[ 1 .. pos-2 ]}
        and e{[ pos+1 .. m ]} = c.e{[ pos .. m-1 ]} then
        a := compose( edge( pos-1 ), edge( pos ) );
        z := CoefficientsOfMorphism( a );
        if not IsEmpty( z ) then
            return [ 0, (-1)^(pos-1) * z[c.e[pos-1]] ];
        fi;
    fi;
    return fail;
end );

InstallMethod( BarResolutionOrFail, [ IsCapCategory ], function( A )
    local V, indices, bases, hom, strings, levels, faces, endpoints;
    if ApplicableMethod( SetOfObjects, [ A ] ) = fail then
        return fail;
    fi;
    V := SetOfObjects( A );
    if IsEmpty( V ) or not CanCompute( A, "BasisOfExternalHom" )
        or not CanCompute( A, "CoefficientsOfMorphism" )
        or not IsFieldForHomalg( CommutativeSemiringOfLinearCategory( A ) ) then
        return fail;
    fi;
    indices := [ 1 .. Length( V ) ];
    bases := List( V, x -> List( V, y -> BasisOfExternalHom( x, y ) ) );
    if not ForAll( indices, i -> Length( bases[i][i] ) = 1 ) then
        return fail;
    fi;
    hom := { i, j } -> bases[i][j];
    strings := BAR_STRINGS_OR_FAIL( indices, hom, false );
    if IsIdenticalObj( strings, fail ) then
        return fail;
    fi;
    levels := List( [ 0 .. Length( Last( strings )[2] ) ], n ->
        List( Filtered( strings, s -> Length( s[2] ) = n ), s -> rec( v := s[1], e := s[2] ) ) );
    faces := List( [ 2 .. Length( levels ) ], n -> List( levels[n], r ->
        List( levels[n-1], c -> BAR_FACE( hom, PreCompose, r, c ) ) ) );
    endpoints := List( levels, level -> List( level, s -> [ s.v[1], Last( s.v ) ] ) );
    return rec( category := A, vertices := V, levels := levels, faces := faces,
        endpoints := endpoints, pivots := [ ] );
end );

# Find the pivots once after killing both endpoint actions. An internal
# entry joins equal endpoints, hence each pivot lifts to a scalar times
# the identity bimodule map. Replay these SAME pivots on coefficients.
BindGlobal( "BAR_REALIZE", function( bar, R, term, action, discover )
    local levels, terms, sums, maps, active, labels, pivots, n, d, pivot,
          step, pos, plan, i, j, inverse, split, result;
    levels := [ 1 .. Length( bar.levels ) ];
    terms := List( bar.levels, level -> List( level, term ) );
    sums := List( terms, row -> DirectSum( R, row ) );
    maps := List( [ 2 .. Length( levels ) ], n ->
        MorphismBetweenDirectSumsWithGivenDirectSums( R, sums[n], terms[n],
            List( [ 1 .. Length( terms[n] ) ], i ->
                List( [ 1 .. Length( terms[n-1] ) ], j ->
                    action( bar.faces[n-1][i][j], terms[n][i], terms[n-1][j], bar.levels[n][i] ) ) ),
            terms[n-1], sums[n-1] ) );
    if not discover and IsEmpty( bar.pivots ) then
        return rec( sums := sums, maps := maps );
    fi;
    active := List( levels, n -> List( [ 1 .. Length( terms[n] ) ], i ->
        [ InjectionOfCofactorOfDirectSumWithGivenDirectSum( R, terms[n], i, sums[n] ),
          ProjectionInFactorOfDirectSumWithGivenDirectSum( R, terms[n], i, sums[n] ) ] ) );
    labels := List( bar.levels, level -> List( level, s -> [ s.v[1], Last( s.v ) ] ) );
    pivots := [ ];
    for n in [ 2 .. Length( levels ) ] do
        d := maps[n-1];
        plan := Filtered( bar.pivots, p -> p[1] = n );
        while discover or not IsEmpty( plan ) do
            if discover then
                pivot := COMPLEXES_INVERTIBLE_COMPONENT( d, active[n], active[n-1] );
                if IsIdenticalObj( pivot, fail ) then
                    break;
                fi;
                i := PositionProperty( active[n], x -> IsIdenticalObj( x, pivot[1] ) );
                j := PositionProperty( active[n-1], x -> IsIdenticalObj( x, pivot[2] ) );
                Add( pivots, [ n, i, j ] );
            else
                pos := Remove( plan, 1 );
                i := pos[2];
                j := pos[3];
                inverse := InverseForMorphisms( PreCompose( [ active[n][i][1], d, active[n-1][j][2] ] ) );
                pivot := [ active[n][i], active[n-1][j], inverse ];
            fi;
            Assert( 0, labels[n][i] = labels[n-1][j] );
            step := COMPLEXES_CANCEL_COMPONENT( d, active[n], active[n-1], pivot );
            active[n] := step[1];
            active[n-1] := step[2];
            Remove( labels[n], i );
            Remove( labels[n-1], j );
        od;
    od;
    if discover then
        result := ShallowCopy( bar );
        result.endpoints := labels;
        result.pivots := pivots;
        result.internal := maps;
        result.projections := List( levels, n ->
            COMPLEXES_SUMMAND_MAPS( R, sums[n], active[n] )[2] );
        return result;
    fi;
    split := List( levels, n -> COMPLEXES_SUMMAND_MAPS( R, sums[n], active[n] ) );
    return rec( split := split, sums := List( split, p -> Source( p[1] ) ),
        maps := List( [ 2 .. Length( levels ) ], n ->
            PreCompose( [ split[n][1], maps[n-1], split[n-1][2] ] ) ) );
end );

InstallMethod( MinimalBarResolutionOrFail, [ IsCapCategory ], function( A )
    local bar, R, unit, action;
    bar := BarResolutionOrFail( A );
    if IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    R := CategoryOfRows( CommutativeSemiringOfLinearCategory( A ) );
    unit := 1 / R;
    action := function( face, S, T, s )
        if IsIdenticalObj( face, fail ) or face[1] <> 0 then
            return ZeroMorphism( S, T );
        fi;
        return face[2] * IdentityMorphism( S );
    end;
    return BAR_REALIZE( bar, R, s -> unit, action, true );
end );

InstallMethod( BarBettiNumbers, [ IsRecord, IsInt ], function( bar, n )
    local indices;
    indices := [ 1 .. Length( bar.vertices ) ];
    if n < 0 or n >= Length( bar.endpoints ) then
        return NullMat( Length( indices ), Length( indices ) );
    fi;
    return List( indices, i -> List( indices, j ->
        Number( bar.endpoints[n+1], p -> p = [ i, j ] ) ) );
end );

# Use G(v0) tensor F(vn), so the rows of the augmentation are
# compositions in path order. Only the two outside faces use actions.
BindGlobal( "BAR_EVALUATE", function( bar, R, G, F )
    local V, term, action;
    V := bar.vertices;
    term := s -> TensorProductOnObjects( G( V[s.v[1]] ), F( V[Last( s.v )] ) );
    action := function( face, S, T, s )
        if IsIdenticalObj( face, fail ) then
            return ZeroMorphism( S, T );
        elif face[1] = 0 then
            return face[2] * IdentityMorphism( S );
        elif face[1] = 1 then
            return TensorProductOnMorphisms( G( face[2] ), IdentityMorphism( F( V[Last( s.v )] ) ) );
        fi;
        return TensorProductOnMorphisms( IdentityMorphism( G( V[s.v[1]] ) ), F( face[2] ) );
    end;
    return BAR_REALIZE( bar, R, term, action, false );
end );

InstallMethod( TwoSidedBarComplex, [ IsRecord, IsCapFunctor, IsCapFunctor ], function( bar, F, G )
    local R, K, data;
    R := RangeOfFunctor( G );
    if not IsIdenticalObj( RangeOfFunctor( F ), R ) or
       not IsIdenticalObj( SourceOfFunctor( G ), bar.category ) or
       not IsIdenticalObj( SourceOfFunctor( F ), Opposite( bar.category ) ) then
        Error( "expected F on the opposite and G on the original category with a common range" );
    fi;
    K := ComplexesCategoryByCochains( R );
    data := BAR_EVALUATE( bar, R, x -> G( x ), x -> F( Opposite( x ) ) );
    if IsEmpty( data.maps ) then
        return StalkFunctor( K, 0 )( data.sums[1] );
    fi;
    return CreateComplex( K, Reversed( data.maps ), -Length( data.maps ) );
end );

InstallMethod( AugmentedBarComplex, [ IsRecord, IsCapCategoryObject, IsCapCategoryObject ],
  function( bar, X, Y )
    local A, R, G, F, data, target, components, augmentation;
    A := bar.category;
    R := RangeCategoryOfHomomorphismStructure( A );
    G := function( f )
        if IsCapCategoryObject( f ) then
            return HomomorphismStructureOnObjects( X, f );
        fi;
        return HomomorphismStructureOnMorphisms( IdentityMorphism( X ), f );
    end;
    F := function( f )
        if IsCapCategoryObject( f ) then
            return HomomorphismStructureOnObjects( f, Y );
        fi;
        return HomomorphismStructureOnMorphisms( f, IdentityMorphism( Y ) );
    end;
    data := BAR_EVALUATE( bar, R, G, F );
    target := HomomorphismStructureOnObjects( X, Y );
    components := List( bar.vertices, function( v )
        local source, pairs, rows;
        source := TensorProductOnObjects( G( v ), F( v ) );
        pairs := Cartesian( BasisOfExternalHom( X, v ), BasisOfExternalHom( v, Y ) );
        if IsEmpty( pairs ) or IsZeroForObjects( target ) then
            return ZeroMorphism( source, target );
        fi;
        rows := List( pairs, p ->
            InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( A, PreCompose( p ) ) );
        return UniversalMorphismFromDirectSumWithGivenDirectSum( R, List( rows, Source ),
            target, rows, source );
    end );
    augmentation := UniversalMorphismFromDirectSumWithGivenDirectSum( R, List( components, Source ),
        target, components, data.sums[1] );
    return CreateComplex( ComplexesCategoryByCochains( R ),
        Concatenation( Reversed( data.maps ), [ augmentation ] ), -Length( data.maps ) );
end );

InstallMethod( IsExactBarResolution, [ IsRecord ], bar ->
    ForAll( bar.vertices, x -> ForAll( bar.vertices, function( y )
        local C;
        C := AugmentedBarComplex( bar, x, y );
        return IsWellDefined( C ) and IsExact( C );
    end ) ) );

# A word f1...fm in a relation lifts to [f1 | f2...fm]. Its internal
# boundary is minus the product. Thus a relation gives a cycle, and
# projecting away the disks takes its class modulo higher boundaries.
InstallMethod( BarPresentationComparisonOrFail, [ IsFpAlgebroidFromDataTables ],
  function( A )
    local bar, P, realize, arrows, relations, k, R, coefficient, lift, compare;
    bar := MinimalBarResolutionOrFail( A );
    if IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    P := MinimalPresentationOfAlgebroid( A );
    realize := RealizationFunctorOfMinimalPresentation( P );
    arrows := List( SetOfGeneratingMorphisms( P ), f -> ApplyFunctor( realize, f ) );
    relations := MinimalSetOfDefiningRelationsOfAlgebroid( P );
    k := CommutativeSemiringOfLinearCategory( A );
    R := CapCategory( Source( bar.projections[1] ) );
    coefficient := function( f, s, j )
        if IsEqualForObjects( Source( f ), bar.vertices[s.v[j]] ) and
           IsEqualForObjects( Range( f ), bar.vertices[s.v[j+1]] ) then
            return CoefficientsOfMorphism( f )[s.e[j]];
        fi;
        return Zero( k );
    end;
    lift := function( relation, s )
        local words;
        words := List( relation[4], w -> List( w, j -> arrows[j+1] ) );
        return Sum( [ 1 .. Length( words ) ], j ->
            relation[3][j] * coefficient( words[j][1], s, 1 ) *
            coefficient( PreCompose( words[j]{[ 2 .. Length( words[j] ) ]} ), s, 2 ) );
    end;
    compare := function( n, inputs, coordinates )
        local rows, f, u;
        u := Length( inputs ) / R;
        if n+1 > Length( bar.levels ) then
            return ZeroMorphism( u, ZeroObject( R ) );
        fi;
        rows := List( inputs, x -> List( bar.levels[n+1], s -> coordinates( x, s ) ) );
        f := MorphismConstructor( R, u, HomalgMatrix( rows, Length( inputs ),
            Length( bar.levels[n+1] ), k ), Source( bar.projections[n+1] ) );
        Assert( 0, IsZero( PreCompose( f, bar.internal[n] ) ) );
        return PreCompose( f, bar.projections[n+1] );
    end;
    return rec( presentation := P, relations := relations,
        arrowMap := compare( 1, arrows, { f, s } -> coefficient( f, s, 1 ) ),
        relationMap := compare( 2, relations, lift ) );
end );
