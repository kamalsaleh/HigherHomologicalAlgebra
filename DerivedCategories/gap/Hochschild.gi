# SPDX-License-Identifier: GPL-2.0-or-later

# By Yoneda, Hom from a representable into the diagonal is evaluation.
# Contravariance transposes the blocks and reverses the bar degrees.
BindGlobal( "HH_BAR_DATA", FunctionWithCache( function( A )
    local bar, D, R, K, terms, maps, C;
    bar := TENSOR_BAR_DATA( A );
    if IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    D := AlgebroidAsObjectInPreSheavesCategory( A );
    R := RangeCategoryOfHomomorphismStructure( A );
    K := ComplexesCategoryByCochains( R );
    terms := List( [ 1 .. Length( bar.paths ) ], i ->
        List( ObjectList( bar.complex[1-i] ), x -> D( x ) ) );
    maps := List( [ 1 .. Length( terms )-1 ], i ->
        MorphismBetweenDirectSums( R, terms[i],
            List( TransposedMat( MorphismMatrix( bar.complex^(-i) ) ),
                row -> List( row, f -> D( f ) ) ), terms[i+1] ) );
    if IsEmpty( maps ) then
        C := StalkFunctor( K, 0 )( DirectSum( R, terms[1] ) );
    else
        C := CreateComplex( K, maps, 0 );
    fi;
    return rec( complex := C, terms := terms, paths := bar.paths );
end ) );

InstallMethod( HochschildCochainComplexOrFail, [ IsFpAlgebroidFromDataTables ], function( A )
    local data;
    data := HH_BAR_DATA( A );
    if IsIdenticalObj( data, fail ) then
        return fail;
    fi;
    return data.complex;
end );

InstallMethod( HochschildCohomologyOrFail, [ IsFpAlgebroidFromDataTables, IsInt ], function( A, n )
    local C;
    C := HochschildCochainComplexOrFail( A );
    if IsIdenticalObj( C, fail ) then
        return fail;
    fi;
    return CohomologyAt( C, n );
end );

# Use the same quotient as CohomologyAt, retaining the projection.
BindGlobal( "HH_BAR_PROJECTION", function( C, i )
    return CokernelProjectionWithGivenCokernelObject(
        KernelLiftWithGivenKernelObject( C^i, CoboundariesEmbeddingAt( C, i ),
            CocyclesAt( C, i ) ), CohomologyAt( C, i ) );
end );

# Restrict a bilinear cochain operation to cocycles, then check its
# factorization through the tensor product of the two quotients.
BindGlobal( "HH_BAR_DESCEND", function( A, p, q, n, operation )
    local data, C, R, H, projection, cycles, value, quotient, result;
    data := HH_BAR_DATA( A );
    if IsIdenticalObj( data, fail ) then
        return fail;
    fi;
    C := data.complex;
    R := RangeCategoryOfHomomorphismStructure( A );
    H := TensorProductOnObjects( CohomologyAt( C, p ), CohomologyAt( C, q ) );
    if IsZero( H ) or IsZero( CohomologyAt( C, n ) ) then
        return ZeroMorphism( H, CohomologyAt( C, n ) );
    fi;
    projection := function( s, a, b )
        local i;
        i := PositionProperty( data.paths[b-a+1], t ->
            t.v = s.v{[ a .. b ]} and t.e = s.e{[ a .. b-1 ]} );
        return ProjectionInFactorOfDirectSum( R, data.terms[b-a+1], i );
    end;
    cycles := TensorProductOnMorphisms( CocyclesEmbeddingAt( C, p ), CocyclesEmbeddingAt( C, q ) );
    value := PreCompose( cycles, operation( data, R, projection, Range( cycles ) ) );
    if not IsZero( PreCompose( value, C^n ) ) then
        return fail;
    fi;
    value := PreCompose( KernelLift( C^n, value ), HH_BAR_PROJECTION( C, n ) );
    quotient := TensorProductOnMorphisms( HH_BAR_PROJECTION( C, p ), HH_BAR_PROJECTION( C, q ) );
    result := Colift( quotient, value );
    if not IsCongruentForMorphisms( PreCompose( quotient, result ), value ) then
        return fail;
    fi;
    return result;
end );

InstallMethod( HochschildCupProductOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsInt ], function( A, p, q )
    return HH_BAR_DESCEND( A, p, q, p+q, function( data, R, projection, source )
        local V, k, n, component;
        n := p + q;
        V := SetOfObjects( A );
        k := CommutativeSemiringOfLinearCategory( A );
        # Alexander-Whitney splits a string at vertex p+1. Compose the
        # two values in the basis order of the tensor product of rows.
        component := function( s )
            local f, X, Y, Z, rows, T;
            f := TensorProductOnMorphisms( projection( s, 1, p+1 ), projection( s, p+1, n+1 ) );
            X := V[s.v[1]];
            Y := V[s.v[p+1]];
            Z := V[Last( s.v )];
            T := HomomorphismStructureOnObjects( X, Z );
            if IsZero( Range( f ) ) or IsZero( T ) then
                return ZeroMorphism( Source( f ), T );
            fi;
            rows := Concatenation( List( BasisOfExternalHom( X, Y ), u ->
                List( BasisOfExternalHom( Y, Z ), v -> CoefficientsOfMorphism( PreCompose( u, v ) ) ) ) );
            return PreCompose( f, MorphismConstructor( R, Range( f ),
                HomalgMatrix( rows, Length( rows ), DimensionOfExternalHom( X, Z ), k ), T ) );
        end;
        return UniversalMorphismIntoDirectSum( R, data.terms[n+1],
            source, List( data.paths[n+1], component ) );
    end );
end );

# Insert the value of the inner cochain into slot i. Each coordinate
# selects the corresponding basis arrow in the shortened outer string.
BindGlobal( "HH_BAR_INSERTIONS", function( data, R, projection, p, q )
    local C, n, source, component;
    C := data.complex;
    n := p + q - 1;
    source := TensorProductOnObjects( C[p], C[q] );
    component := function( s, T )
        local total, i, inner, units, j, vertices, edges, index, outer, coordinate;
        total := ZeroMorphism( source, T );
        for i in [ 1 .. p ] do
            inner := projection( s, i, i+q );
            units := ListWithIdenticalEntries( RankOfObject( Range( inner ) ), TensorUnit( R ) );
            vertices := Concatenation( s.v{[ 1 .. i ]}, s.v{[ i+q .. n+1 ]} );
            for j in [ 1 .. Length( units ) ] do
                edges := Concatenation( s.e{[ 1 .. i-1 ]}, [ j ], s.e{[ i+q .. n ]} );
                index := PositionProperty( data.paths[p+1], t -> t.v = vertices and t.e = edges );
                outer := ProjectionInFactorOfDirectSum( R, data.terms[p+1], index );
                coordinate := PreCompose( inner, ProjectionInFactorOfDirectSum( R, units, j ) );
                total := total + (-1)^((i-1)*(q-1)) * PreCompose(
                    TensorProductOnMorphisms( outer, coordinate ), RightUnitor( T ) );
            od;
        od;
        return total;
    end;
    return UniversalMorphismIntoDirectSum( R, data.terms[n+1], source,
        ListN( data.paths[n+1], data.terms[n+1], component ) );
end );

InstallMethod( GerstenhaberBracketOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsInt ], function( A, p, q )
    return HH_BAR_DESCEND( A, p, q, p+q-1, function( data, R, projection, source )
        local f, g, C;
        C := data.complex;
        # Degree-zero values are scalar identities at the vertices.
        # They vanish in the normalized input of any positive arity.
        if p = 0 or q = 0 then
            return ZeroMorphism( source, C[p+q-1] );
        fi;
        f := HH_BAR_INSERTIONS( data, R, projection, p, q );
        if p = q then
            g := f;
        else
            g := HH_BAR_INSERTIONS( data, R, projection, q, p );
        fi;
        return f - (-1)^((p-1)*(q-1)) * PreCompose( Braiding( C[p], C[q] ), g );
    end );
end );
