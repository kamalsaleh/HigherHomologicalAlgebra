# SPDX-License-Identifier: GPL-2.0-or-later

# In the opposite data tables each basis path is reversed in place.
BindGlobal( "TENSOR_BAR_OP", function( f )
    local B, v;
    B := OppositeOfObjectFiniteCategory( CapCategory( f ) );
    v := SetOfObjects( B );
    return MorphismConstructor( B, v[ObjectIndex( Range( f ) )],
        CoefficientsList( f ), v[ObjectIndex( Source( f ) )] );
end );

# Generate strings by PREPENDING an arrow. Keep actual basis maps
# to compute the differential independently of BAR_FACE.
BindGlobal( "TENSOR_BAR_DATA", FunctionWithCache( function( A )
    local V, B, E, L, K, paths, level, next, p, i, j, f, basis, term,
          terms, differential, maps, complex;
    V := SetOfObjects( A );
    if IsEmpty( V ) or not IsFieldForHomalg( CommutativeSemiringOfLinearCategory( A ) )
        or not ForAll( V, x -> DimensionOfExternalHom( x, x ) = 1 ) then
        return fail;
    fi;
    basis := List( V, x -> List( V, y -> BasisOfExternalHom( x, y ) ) );
    level := List( [ 1 .. Length( V ) ], i -> rec( v := [ i ], e := [ ], maps := [ ] ) );
    paths := [ ];
    while not IsEmpty( level ) do
        Add( paths, level );
        next := [ ];
        for p in level do
            j := p.v[1];
            for i in Difference( [ 1 .. Length( V ) ], [ j ] ) do
                for f in [ 1 .. Length( basis[i][j] ) ] do
                    if i in p.v then
                        return fail;
                    fi;
                    Add( next, rec( v := Concatenation( [ i ], p.v ),
                        e := Concatenation( [ f ], p.e ),
                        maps := Concatenation( [ basis[i][j][f] ], p.maps ) ) );
                od;
            od;
        od;
        level := next;
    od;
    B := SetOfObjects( OppositeOfObjectFiniteCategory( A ) );
    E := EnvelopingAlgebroid( A );
    L := AdditiveClosure( E );
    K := ComplexesCategoryByCochains( L );
    term := p -> ElementaryTensor( B[Last( p.v )], V[p.v[1]], E );
    terms := List( paths, row -> AdditiveClosureObject( L, List( row, term ) ) );
    differential := function( n )
        local row;
        row := function( p )
            local values, put, i, product, coeff, j;
            values := List( paths[n], q -> ZeroMorphism( term( p ), term( q ) ) );
            put := function( vertices, edges, value )
                local k;
                k := PositionProperty( paths[n], q -> q.v = vertices and q.e = edges );
                values[k] := values[k] + value;
            end;
            put( p.v{[ 2 .. n+1 ]}, p.e{[ 2 .. n ]}, ElementaryTensor(
                IdentityMorphism( B[Last( p.v )] ), p.maps[1], E ) );
            for i in [ 1 .. n-1 ] do
                product := PreCompose( p.maps[i], p.maps[i+1] );
                coeff := CoefficientsOfMorphism( product );
                for j in [ 1 .. Length( coeff ) ] do
                    if not IsZero( coeff[j] ) then
                        put( Concatenation( p.v{[ 1 .. i ]}, p.v{[ i+2 .. n+1 ]} ),
                            Concatenation( p.e{[ 1 .. i-1 ]}, [ j ], p.e{[ i+2 .. n ]} ),
                            (-1)^i * coeff[j] * IdentityMorphism( term( p ) ) );
                    fi;
                od;
            od;
            put( p.v{[ 1 .. n ]}, p.e{[ 1 .. n-1 ]}, (-1)^n * ElementaryTensor(
                TENSOR_BAR_OP( p.maps[n] ), IdentityMorphism( V[p.v[1]] ), E ) );
            return values;
        end;
        return AdditiveClosureMorphism( terms[n+1], List( paths[n+1], row ), terms[n] );
    end;
    maps := List( [ 1 .. Length( paths )-1 ], differential );
    if IsEmpty( maps ) then
        complex := StalkFunctor( K, 0 )( terms[1] );
    else
        complex := CreateComplex( K, Reversed( maps ), -Length( maps ) );
    fi;
    return rec( complex := complex, paths := paths );
end ) );

InstallMethod( TensorBarResolutionOrFail, [ IsFpAlgebroidFromDataTables ], function( A )
    local data;
    data := TENSOR_BAR_DATA( A );
    if IsIdenticalObj( data, fail ) then
        return fail;
    fi;
    return data.complex;
end );

BindGlobal( "TENSOR_BAR_AUGMENT", function( A, minimal )
    local X, diagonal, P, Y, C, components, eps, dec;
    X := TensorBarResolutionOrFail( A );
    if IsIdenticalObj( X, fail ) then
        return fail;
    fi;
    diagonal := AlgebroidAsObjectInPreSheavesCategory( A );
    P := CapCategory( diagonal );
    Y := ExtendFunctorToAdditiveClosureOfSource( YonedaEmbeddingOfSourceCategory( P ) );
    # By Yoneda each diagonal summand maps to the identity at its vertex.
    components := List( SetOfObjects( A ), x ->
        AssociatedMorphismIntoAlgebroidAsObjectInPreSheavesCategory( IdentityMorphism( x ) ) );
    eps := UniversalMorphismFromDirectSumWithGivenDirectSum( P, List( components, Source ),
        diagonal, components, ApplyFunctor( Y, X[0] ) );
    if minimal then
        dec := MinimalComplexDecompositionOrFail( X );
        if IsIdenticalObj( dec, fail ) then
            return fail;
        fi;
        eps := PreCompose( ApplyFunctor( Y, dec[1][1][0] ), eps );
        X := MinimalComplex( X );
    fi;
    C := ExtendFunctorToComplexesCategoriesByCochains( Y )( X );
    return CreateComplex( CapCategory( C ), Concatenation(
        List( [ LowerBound( C ) .. -1 ], i -> C^i ), [ eps ] ), LowerBound( C ) );
end );

InstallMethod( AugmentedTensorBarComplexOrFail, [ IsFpAlgebroidFromDataTables ],
    A -> TENSOR_BAR_AUGMENT( A, false ) );
InstallMethod( AugmentedMinimalTensorBarComplexOrFail, [ IsFpAlgebroidFromDataTables ],
    A -> TENSOR_BAR_AUGMENT( A, true ) );

# Realize the *generic* signed faces in the same ambient category,
# retaining the inclusions computed by its own cancellation plan.
BindGlobal( "TENSOR_BAR_REALIZE", function( bar )
    local A, E, B, L, K, term, action, data;
    A := bar.category;
    E := EnvelopingAlgebroid( A );
    B := SetOfObjects( OppositeOfObjectFiniteCategory( A ) );
    L := AdditiveClosure( E );
    K := ComplexesCategoryByCochains( L );
    term := s -> AsAdditiveClosureObject(
        ElementaryTensor( B[Last( s.v )], bar.vertices[s.v[1]], E ) );
    action := function( face, S, T, s )
        if IsIdenticalObj( face, fail ) then
            return ZeroMorphism( S, T );
        elif face[1] = 0 then
            return face[2] * IdentityMorphism( S );
        elif face[1] = 1 then
            return AsAdditiveClosureMorphism( ElementaryTensor(
                IdentityMorphism( B[Last( s.v )] ), face[2], E ) );
        fi;
        return AsAdditiveClosureMorphism( ElementaryTensor( TENSOR_BAR_OP( face[2] ),
            IdentityMorphism( bar.vertices[s.v[1]] ), E ) );
    end;
    data := BAR_REALIZE( bar, L, term, action, false );
    if IsEmpty( data.maps ) then
        data.complex := StalkFunctor( K, 0 )( data.sums[1] );
    else
        data.complex := CreateComplex( K, Reversed( data.maps ), -Length( data.maps ) );
    fi;
    return data;
end );

InstallMethod( TensorBarComparisonOrFail, [ IsFpAlgebroidFromDataTables ], function( A )
    local specialized, bar, generic, reduced, X, Y, K, degrees, perm, raw, iso,
          dec, M, N, component, minimal;
    specialized := TENSOR_BAR_DATA( A );
    bar := BarResolutionOrFail( A );
    if IsIdenticalObj( specialized, fail ) or IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    generic := TENSOR_BAR_REALIZE( bar );
    X := generic.complex;
    Y := specialized.complex;
    K := CapCategory( Y );
    degrees := [ 1-Length( bar.levels ) .. 0 ];
    perm := function( i )
        local source, target, positions;
        source := ObjectList( X[i] );
        target := ObjectList( Y[i] );
        positions := List( bar.levels[1-i], p ->
            PositionProperty( specialized.paths[1-i], q -> q.v = p.v and q.e = p.e ) );
        return AdditiveClosureMorphism( X[i], List( [ 1 .. Length( source ) ], j ->
            List( [ 1 .. Length( target ) ], function( k )
                if positions[j] = k then
                    return IdentityMorphism( source[j] );
                fi;
                return ZeroMorphism( source[j], target[k] );
            end ) ), Y[i] );
    end;
    iso := function( S, T, entries )
        local f, g;
        f := CreateComplexMorphism( K, S, entries, degrees[1], T );
        if not IsWellDefined( f ) or not ForAll( entries, IsIsomorphism ) then
            return fail;
        fi;
        g := CreateComplexMorphism( K, T, List( entries, InverseForMorphisms ), degrees[1], S );
        if not IsWellDefined( g ) or not IsOne( PreCompose( f, g ) ) or not IsOne( PreCompose( g, f ) ) then
            return fail;
        fi;
        return [ f, g ];
    end;
    raw := iso( X, Y, List( degrees, perm ) );
    dec := MinimalComplexDecompositionOrFail( Y );
    if IsIdenticalObj( raw, fail ) or IsIdenticalObj( dec, fail ) then
        return fail;
    fi;
    reduced := TENSOR_BAR_REALIZE( MinimalBarResolutionOrFail( A ) );
    M := reduced.complex;
    N := MinimalComplex( Y );
    # The two algorithms can choose different pivots. Restrict the
    # permutation via inclusion and projection, then invert degreewise.
    component := function( i )
        local u;
        u := raw[1][i];
        if IsBound( reduced.split ) then
            u := PreCompose( reduced.split[1-i][1], u );
        fi;
        return PreCompose( u, dec[2][1][i] );
    end;
    minimal := iso( M, N, List( degrees, component ) );
    if IsIdenticalObj( minimal, fail ) then
        return fail;
    fi;
    return rec( raw := raw, minimal := minimal );
end );
