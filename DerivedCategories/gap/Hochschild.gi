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

BindGlobal( "HH_BAR_STRING_PROJECTION", function( data, R )
    return function( s, a, b )
        local i;
        i := PositionProperty( data.paths[b-a+1], t ->
            t.v = s.v{[ a .. b ]} and t.e = s.e{[ a .. b-1 ]} );
        return ProjectionInFactorOfDirectSum( R, data.terms[b-a+1], i );
    end;
end );

# Restrict a bilinear cochain operation to cocycles, then check its
# factorization through the tensor product of the two quotients.
BindGlobal( "HH_BAR_DESCEND", function( A, p, q, n, operation )
    local data, C, R, H, projection, value, quotient, result;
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
    projection := HH_BAR_STRING_PROJECTION( data, R );
    # Restrict before tensoring. In particular the braiding now swaps
    # cocycles and never builds the permutation of all cochain pairs.
    value := operation( data, R, projection, CocyclesEmbeddingAt( C, p ), CocyclesEmbeddingAt( C, q ) );
    value := HochschildCohomologyClassOrFail( A, n, value );
    if IsIdenticalObj( value, fail ) then
        return fail;
    fi;
    quotient := TensorProductOnMorphisms( HH_BAR_PROJECTION( C, p ), HH_BAR_PROJECTION( C, q ) );
    result := Colift( quotient, value );
    if not IsCongruentForMorphisms( PreCompose( quotient, result ), value ) then
        return fail;
    fi;
    return result;
end );

InstallMethod( HochschildCupProductOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsInt ], function( A, p, q )
    return HH_BAR_DESCEND( A, p, q, p+q, function( data, R, projection, left, right )
        local V, k, n, component;
        n := p + q;
        V := SetOfObjects( A );
        k := CommutativeSemiringOfLinearCategory( A );
        # Alexander-Whitney splits a string at vertex p+1. Compose the
        # two values in the basis order of the tensor product of rows.
        component := function( s )
            local f, X, Y, Z, rows, T;
            f := TensorProductOnMorphisms( PreCompose( left, projection( s, 1, p+1 ) ),
                PreCompose( right, projection( s, p+1, n+1 ) ) );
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
            TensorProductOnObjects( Source( left ), Source( right ) ), List( data.paths[n+1], component ) );
    end );
end );

# Insert the value of the inner cochain into slot i. Each coordinate
# selects the corresponding basis arrow in the shortened outer string.
BindGlobal( "HH_BAR_INSERTIONS", function( data, R, projection, p, q, left, right )
    local n, source, component;
    n := p + q - 1;
    source := TensorProductOnObjects( Source( left ), Source( right ) );
    component := function( s, T )
        local total, i, inner, units, j, vertices, edges, index, outer, coordinate;
        total := ZeroMorphism( source, T );
        for i in [ 1 .. p ] do
            inner := PreCompose( right, projection( s, i, i+q ) );
            units := ListWithIdenticalEntries( RankOfObject( Range( inner ) ), TensorUnit( R ) );
            vertices := Concatenation( s.v{[ 1 .. i ]}, s.v{[ i+q .. n+1 ]} );
            for j in [ 1 .. Length( units ) ] do
                edges := Concatenation( s.e{[ 1 .. i-1 ]}, [ j ], s.e{[ i+q .. n ]} );
                index := PositionProperty( data.paths[p+1], t -> t.v = vertices and t.e = edges );
                outer := PreCompose( left, ProjectionInFactorOfDirectSum( R, data.terms[p+1], index ) );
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
    return HH_BAR_DESCEND( A, p, q, p+q-1, function( data, R, projection, left, right )
        local f, g, C;
        C := data.complex;
        # Degree-zero values are scalar identities at the vertices.
        # They vanish in the normalized input of any positive arity.
        if p = 0 or q = 0 then
            return ZeroMorphism( TensorProductOnObjects( Source( left ), Source( right ) ), C[p+q-1] );
        fi;
        f := HH_BAR_INSERTIONS( data, R, projection, p, q, left, right );
        if p = q then
            g := f;
        else
            g := HH_BAR_INSERTIONS( data, R, projection, q, p, right, left );
        fi;
        return f - (-1)^((p-1)*(q-1)) * PreCompose( Braiding( Source( left ), Source( right ) ), g );
    end );
end );

# Choose the section once so evaluating a parameter family commutes
# with taking representatives, independently of the solver's pivots.
BindGlobal( "HH_BAR_SECTION", FunctionWithCache( function( C, n )
    return PreCompose( Lift( IdentityMorphism( CohomologyAt( C, n ) ),
        HH_BAR_PROJECTION( C, n ) ), CocyclesEmbeddingAt( C, n ) );
end ) );

InstallMethod( HochschildCocycleRepresentativeOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsCapCategoryMorphism ], function( A, n, f )
    local C;
    C := HochschildCochainComplexOrFail( A );
    if IsIdenticalObj( C, fail ) or not IsIdenticalObj( CapCategory( f ), CapCategory( C[n] ) )
        or not IsEqualForObjects( Range( f ), CohomologyAt( C, n ) ) then
        return fail;
    fi;
    return PreCompose( f, HH_BAR_SECTION( C, n ) );
end );

InstallMethod( HochschildCohomologyClassOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsCapCategoryMorphism ], function( A, n, f )
    local C;
    C := HochschildCochainComplexOrFail( A );
    if IsIdenticalObj( C, fail ) or not IsIdenticalObj( CapCategory( f ), CapCategory( C[n] ) )
        or not IsEqualForObjects( Range( f ), C[n] ) or not IsZero( PreCompose( f, C^n ) ) then
        return fail;
    fi;
    return PreCompose( KernelLift( C^n, f ), HH_BAR_PROJECTION( C, n ) );
end );

# Tensor rows are ordered with the second index varying fastest.
BindGlobal( "HH_ACTION_ROWS", FunctionWithCache( function( A, n )
    local action;
    action := GerstenhaberBracketOrFail( A, 1, n );
    if IsIdenticalObj( action, fail ) then
        return fail;
    fi;
    return EntriesOfHomalgMatrixAsListList( UnderlyingMatrix( action ) );
end ) );

InstallMethod( HochschildCohomologyLieAlgebraOrFail, [ IsFpAlgebroidFromDataTables ], function( A )
    local F, rows, d, table, i, j, row;
    if not FP_LINEAR_HAS_ENDOMORPHISM_FIELD( A ) then
        return fail;
    fi;
    F := FP_LINEAR_ENDOMORPHISM_FIELD( A );
    rows := HH_ACTION_ROWS( A, 1 );
    if IsIdenticalObj( rows, fail ) then
        return fail;
    fi;
    d := RankOfObject( HochschildCohomologyOrFail( A, 1 ) );
    table := EmptySCTable( d, Zero( F ), "antisymmetric" );
    for i in [ 1 .. d ] do
        for j in [ i+1 .. d ] do
            row := rows[(i-1)*d+j];
            SetEntrySCTable( table, i, j, Concatenation( List(
                Filtered( [ 1 .. d ], r -> not IsZero( row[r] ) ), r -> [ row[r], r ] ) ) );
        od;
    od;
    return LieAlgebraByStructureConstants( F, table );
end );

InstallMethod( HochschildCohomologyModuleOrFail, [ IsFpAlgebroidFromDataTables, IsInt ], function( A, n )
    local L, rows, m, V, matrices;
    L := HochschildCohomologyLieAlgebraOrFail( A );
    if IsIdenticalObj( L, fail ) then
        return fail;
    fi;
    m := RankOfObject( HochschildCohomologyOrFail( A, n ) );
    V := FullRowSpace( LeftActingDomain( L ), m );
    # Give GAP the coordinate basis also for the zero module.
    Basis( V );
    if m = 0 or Dimension( L ) = 0 then
        return LeftAlgebraModule( L, { a, v } -> Zero( V ), V );
    fi;
    rows := HH_ACTION_ROWS( A, n );
    if IsIdenticalObj( rows, fail ) then
        return fail;
    fi;
    matrices := List( [ 1 .. Dimension( L ) ], i -> rows{[ (i-1)*m+1 .. i*m ]} );
    return LeftAlgebraModule( L, { a, v } ->
        v * LinearCombination( matrices, Coefficients( Basis( L ), a ) ), V );
end );

InstallMethod( InfinitesimalDeformationOrFail,
    [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ], function( A, classes )
    local correction, data, pairs, R;
    correction := HochschildCocycleRepresentativeOrFail( A, 2, classes );
    if IsIdenticalObj( correction, fail ) then
        return fail;
    fi;
    data := HH_BAR_DATA( A );
    R := CapCategory( correction );
    pairs := [ ];
    if Length( data.paths ) >= 3 then
        pairs := data.paths[3];
    fi;
    return rec( correction := correction, pairs := pairs,
        constantTerms := List( pairs, s ->
            InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure(
                A, PreCompose( s.maps[1], s.maps[2] ) ) ),
        linearTerms := List( [ 1 .. Length( pairs ) ], i -> PreCompose(
            correction, ProjectionInFactorOfDirectSum( R, data.terms[3], i ) ) ) );
end );

# Compute the insertion square itself. Dividing the bracket by two
# would lose characteristic two and projecting too early would hide
# a nonzero associator that happens to be a coboundary.
BindGlobal( "HH_LINEAR_DEFORMATION", function( A, point )
    local family, data, R, f;
    family := InfinitesimalDeformationOrFail( A, point );
    if IsIdenticalObj( family, fail ) then
        return fail;
    fi;
    f := family.correction;
    R := CapCategory( f );
    if not IsEqualForObjects( Source( f ), TensorUnit( R ) ) then
        return fail;
    fi;
    data := HH_BAR_DATA( A );
    if IsZero( data.complex[3] ) then
        family.square := ZeroMorphism( Source( f ), data.complex[3] );
    else
        family.square := PreCompose( [ LeftUnitorInverse( Source( f ) ),
            HH_BAR_INSERTIONS( data, R,
                HH_BAR_STRING_PROJECTION( data, R ), 2, 2, f, f ) ] );
    fi;
    return family;
end );

InstallMethod( SecondOrderDeformationObstructionOrFail,
    [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ], function( A, point )
    local family;
    family := HH_LINEAR_DEFORMATION( A, point );
    if IsIdenticalObj( family, fail ) then
        return fail;
    fi;
    return HochschildCohomologyClassOrFail( A, 3, family.square );
end );

InstallMethod( LinearDeformationAlgebroidOrFail,
    [ IsFpAlgebroidFromDataTables, IsCapCategoryMorphism ], function( A, point )
    local family, V, homs, product;
    family := HH_LINEAR_DEFORMATION( A, point );
    if IsIdenticalObj( family, fail ) or not IsZero( family.square ) then
        return fail;
    fi;
    V := SetOfObjects( A );
    homs := List( V, a -> List( V, function( b )
        if IsEqualForObjects( a, b ) then
            return rec( basis := [ IdentityMorphism( a ) ], pivot := 1 );
        fi;
        return rec( basis := BasisOfExternalHom( a, b ), pivot := fail );
    end ) );
    product := function( i, f, g, j )
        local h, pos;
        h := ObjectIndex( Range( f ) );
        if i = h then
            return CoefficientsOfMorphism( g );
        elif h = j then
            return CoefficientsOfMorphism( f );
        fi;
        pos := PositionProperty( family.pairs, s -> s.v = [ i, h, j ] and
            IsCongruentForMorphisms( f, s.maps[1] ) and IsCongruentForMorphisms( g, s.maps[2] ) );
        return EntriesOfHomalgMatrixAsListList( UnderlyingMatrix(
            family.constantTerms[pos] + family.linearTerms[pos] ) )[1];
    end;
    return AlgebroidFromDataTables( FP_LINEAR_TABLES_FOR_HOMS( A, homs, product ) );
end );

# Pull back each input along F and transport the output along the
# inverse Hom map. A basis arrow can map to a linear combination.
BindGlobal( "HH_RESTRICT_FROM_BAR", function( F, big )
    local A, B, small, R, k, V, W, indices, block, blocks, degree, maps, phi;
    A := SourceOfFunctor( F );
    B := RangeOfFunctor( F );
    if not IsFpAlgebroidFromDataTables( A ) or not IsFpAlgebroidFromDataTables( B ) then
        return fail;
    fi;
    R := RangeCategoryOfHomomorphismStructure( A );
    if not IsIdenticalObj( R, RangeCategoryOfHomomorphismStructure( B ) ) then
        return fail;
    fi;
    small := HH_BAR_DATA( A );
    if IsIdenticalObj( small, fail ) or IsIdenticalObj( big, fail ) then
        return fail;
    fi;
    k := CommutativeSemiringOfLinearCategory( A );
    V := SetOfObjects( A );
    W := List( V, x -> ApplyFunctor( F, x ) );
    indices := List( W, ObjectIndex );
    if Length( Set( indices ) ) <> Length( V ) then
        return fail;
    fi;
    block := function( i, j )
        local S, T, rows, f;
        S := HomomorphismStructureOnObjects( V[i], V[j] );
        T := HomomorphismStructureOnObjects( W[i], W[j] );
        if not IsEqualForObjects( S, T ) then
            return fail;
        fi;
        rows := List( BasisOfExternalHom( V[i], V[j] ), a ->
            CoefficientsOfMorphism( ApplyFunctor( F, a ) ) );
        if IsEmpty( rows ) then
            f := ZeroMorphism( S, T );
        else
            f := MorphismConstructor( R, S, HomalgMatrix( rows, k ), T );
        fi;
        if not IsIsomorphism( f ) then
            return fail;
        fi;
        return rec( rows := rows, inverse := InverseForMorphisms( f ) );
    end;
    blocks := List( [ 1 .. Length( V ) ], i -> List( [ 1 .. Length( V ) ], j -> block( i, j ) ) );
    if ForAny( blocks, row -> fail in row ) then
        return fail;
    fi;
    degree := function( n )
        local component;
        if n >= Length( small.paths ) then
            return ZeroMorphism( big.complex[n], small.complex[n] );
        fi;
        component := function( s )
            local v, output, total, j, t, c, r;
            v := indices{s.v};
            output := blocks[s.v[1]][Last( s.v )].inverse;
            total := ZeroMorphism( big.complex[n], Range( output ) );
            for j in [ 1 .. Length( big.paths[n+1] ) ] do
                t := big.paths[n+1][j];
                if t.v = v then
                    c := One( k );
                    for r in [ 1 .. n ] do
                        c := c * blocks[s.v[r]][s.v[r+1]].rows[s.e[r]][t.e[r]];
                    od;
                    if not IsZero( c ) then
                        total := total + c * PreCompose(
                            ProjectionInFactorOfDirectSum( R, big.terms[n+1], j ), output );
                    fi;
                fi;
            od;
            return total;
        end;
        return UniversalMorphismIntoDirectSum( R, small.terms[n+1], big.complex[n],
            List( small.paths[n+1], component ) );
    end;
    maps := List( [ 0 .. UpperBound( big.complex ) ], degree );
    phi := CreateComplexMorphism( CapCategory( big.complex ), big.complex, maps, 0, small.complex );
    if not IsWellDefined( phi ) then
        return fail;
    fi;
    return phi;
end );

InstallMethod( HochschildRestrictionOrFail, [ IsCapFunctor ], function( F )
    if not IsFpAlgebroidFromDataTables( RangeOfFunctor( F ) ) then
        return fail;
    fi;
    return HH_RESTRICT_FROM_BAR( F, HH_BAR_DATA( RangeOfFunctor( F ) ) );
end );

BindGlobal( "HH_COMPARE_RESTRICTIONS", function( f, g )
    local degrees;
    if IsIdenticalObj( f, fail ) or IsIdenticalObj( g, fail )
        or not IsQuasiIsomorphism( f ) or not IsQuasiIsomorphism( g ) then
        return fail;
    fi;
    degrees := [ 0 .. UpperBound( Source( f ) ) ];
    return rec( left := f, right := g, maps := List( degrees, i ->
        PreCompose( InverseForMorphisms( CohomologyFunctorialAt( f, i ) ), CohomologyFunctorialAt( g, i ) ) ) );
end );

InstallMethod( HochschildComparisonOrFail, [ IsCapFunctor, IsCapFunctor ], function( F, G )
    if not IsIdenticalObj( RangeOfFunctor( F ), RangeOfFunctor( G ) ) then
        return fail;
    fi;
    return HH_COMPARE_RESTRICTIONS( HochschildRestrictionOrFail( F ), HochschildRestrictionOrFail( G ) );
end );

# Use the full subcategory on the union of the two collections. The
# cross Homs from projectives to the tilted objects are the tilting
# bimodule. Require its projective presentation to be injective so
# that taking degree-zero cross Homs loses no shifted terms there.
InstallMethod( HochschildComparisonForLeftTiltingMutationOrFail,
    [ IsFpAlgebroidFromDataTables, IsPosInt ], function( A, index )
    local D, H, stalk, P, mutation, objects, tables, ambient, B, realize,
          embedding, left, right, comparison;
    if index > Length( SetOfObjects( A ) ) or IsIdenticalObj( TENSOR_BAR_DATA( A ), fail ) then
        return fail;
    fi;
    D := AdditiveClosure( A );
    H := HomotopyCategoryByCochains( D );
    stalk := StalkFunctor( H, 0 );
    P := List( SetOfObjects( A ), x -> ApplyFunctor( stalk, x / D ) );
    if not IsStrongExceptionalSequenceOfObjects( P ) then
        return fail;
    fi;
    mutation := LeftTiltingMutation( P, index );
    if not IsIdenticalObj( mutation.is_tilting, true ) or IsIdenticalObj( mutation.sequence, fail )
        or not ForAll( P, x -> IsMonomorphism( HomomorphismStructureOnMorphisms(
            IdentityMorphism( x ), mutation.approximation ) ) ) then
        return fail;
    fi;
    objects := Concatenation( P, [ mutation.replacement ] );
    tables := DataTablesOfLinearCategory( H, objects );
    ambient := AlgebroidFromDataTables( tables{[ 1 .. 7 ]} :
        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( A ) );
    B := AbstractionAlgebroid( mutation.sequence );
    realize := IsomorphismFromAbstractionAlgebroid( mutation.sequence );
    embedding := function( T, positions, lift )
        local F;
        F := CapFunctor( "Embedding into the union of the two collections", T, ambient );
        AddObjectFunction( F, x -> SetOfObjects( ambient )[positions[ObjectIndex( x )]] );
        AddMorphismFunction( F, { s, f, t } -> MorphismConstructor( ambient, s,
            tables[8].inverse_on_morphisms( ObjectIndex( s ), lift( f ), ObjectIndex( t ) ), t ) );
        return F;
    end;
    left := embedding( A, [ 1 .. Length( P ) ],
        f -> ApplyFunctor( stalk, AsAdditiveClosureMorphism( f ) ) );
    right := embedding( B, List( SetOfObjects( mutation.sequence ), x ->
        tables[8].inverse_on_objects( UnderlyingCell( x ) ) ),
        f -> UnderlyingCell( ApplyFunctor( realize, f ) ) );
    comparison := HochschildComparisonOrFail( left, right );
    if IsIdenticalObj( comparison, fail ) then
        return fail;
    fi;
    comparison.mutation := mutation;
    comparison.target := B;
    comparison.ambient := ambient;
    comparison.embeddings := [ left, right ];
    return comparison;
end );

# For the disjoint union evaluate the generic bar faces directly in
# Hom spaces. This avoids forming the enveloping category of the union.
BindGlobal( "HH_TRIANGULAR_BAR", function( T )
    local bar, V, R, terms, face, maps;
    bar := BarResolutionOrFail( T );
    if IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    V := bar.vertices;
    R := RangeCategoryOfHomomorphismStructure( T );
    terms := List( bar.levels, level -> List( level, s ->
        HomomorphismStructureOnObjects( V[s.v[1]], V[Last( s.v )] ) ) );
    face := function( n, i, j )
        local entry, s;
        entry := bar.faces[n][j][i];
        s := bar.levels[n+1][j];
        if IsIdenticalObj( entry, fail ) then
            return ZeroMorphism( terms[n][i], terms[n+1][j] );
        elif entry[1] = 0 then
            return entry[2] * IdentityMorphism( terms[n][i] );
        elif entry[1] = 1 then
            return HomomorphismStructureOnMorphisms( entry[2], IdentityMorphism( V[Last( s.v )] ) );
        fi;
        return HomomorphismStructureOnMorphisms( IdentityMorphism( V[s.v[1]] ), entry[2] );
    end;
    maps := List( [ 1 .. Length( bar.faces ) ], n -> MorphismBetweenDirectSums( R, terms[n],
        List( [ 1 .. Length( terms[n] ) ], i -> List( [ 1 .. Length( terms[n+1] ) ], j ->
            face( n, i, j ) ) ), terms[n+1] ) );
    if IsEmpty( maps ) then
        return fail;
    fi;
    return rec( complex := CreateComplex( ComplexesCategoryByCochains( R ), maps, 0 ),
        paths := bar.levels, terms := terms );
end );

# Forget copy labels on a composable string. A mixed arrow between
# copies of the same object becomes a scalar identity, on which a
# normalized cochain vanishes. All other basis indices stay unchanged.
BindGlobal( "HH_TRIANGULAR_PULLBACK", function( C, small, labels )
    local big, R, degree, maps, phi;
    big := HH_BAR_DATA( C );
    R := RangeCategoryOfHomomorphismStructure( C );
    degree := function( n )
        local component;
        if n >= Length( small.paths ) then
            return ZeroMorphism( big.complex[n], small.complex[n] );
        fi;
        component := function( s, target )
            local v, j;
            v := labels{s.v};
            if Length( Set( v ) ) < Length( v ) then
                return ZeroMorphism( big.complex[n], target );
            fi;
            j := PositionProperty( big.paths[n+1], t -> t.v = v and t.e = s.e );
            return ProjectionInFactorOfDirectSum( R, big.terms[n+1], j );
        end;
        return UniversalMorphismIntoDirectSum( R, small.terms[n+1], big.complex[n],
            ListN( small.paths[n+1], small.terms[n+1], component ) );
    end;
    maps := List( [ 0 .. Maximum( UpperBound( big.complex ), UpperBound( small.complex ) ) ], degree );
    phi := CreateComplexMorphism( CapCategory( big.complex ), big.complex, maps, 0, small.complex );
    if not IsWellDefined( phi ) then
        return fail;
    fi;
    return phi;
end );

# Keller, Derived invariance of higher structures on the Hochschild
# complex, Sections 4.5-4.6. Our first block is the projective side,
# so the order of the letters A and B in Keller is reversed here.
InstallMethod( HochschildTriangularComparisonOrFail, [ IsCapFunctor, IsCapFunctor ], function( F, G )
    local C, images, first, m, V, indices, homs, tables, T, inclusion, bar, result;
    C := RangeOfFunctor( F );
    if not IsIdenticalObj( C, RangeOfFunctor( G ) )
        or not IsFpAlgebroidFromDataTables( C ) or IsIdenticalObj( HH_BAR_DATA( C ), fail ) then
        return fail;
    fi;
    images := H -> List( SetOfObjects( SourceOfFunctor( H ) ), x -> ApplyFunctor( H, x ) );
    first := images( F );
    m := Length( first );
    V := Concatenation( first, images( G ) );
    indices := [ 1 .. Length( V ) ];
    homs := List( indices, i -> List( indices, function( j )
        if i > m and j <= m then
            return rec( basis := [ ], pivot := fail );
        elif i = j then
            return rec( basis := [ IdentityMorphism( V[i] ) ], pivot := 1 );
        fi;
        return rec( basis := BasisOfExternalHom( V[i], V[j] ), pivot := fail );
    end ) );
    tables := FP_LINEAR_TABLES_FOR_HOMS( C, homs,
        { i, f, g, j } -> CoefficientsOfMorphism( PreCompose( f, g ) ) );
    T := AlgebroidFromDataTables( tables :
        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( C ) );
    inclusion := function( H, offset )
        local I;
        I := CapFunctor( "Inclusion of a diagonal block", SourceOfFunctor( H ), T );
        AddObjectFunction( I, x -> SetOfObjects( T )[offset + ObjectIndex( x )] );
        AddMorphismFunction( I, { s, f, t } -> MorphismConstructor( T, s,
            CoefficientsOfMorphism( ApplyFunctor( H, f ) ), t ) );
        return I;
    end;
    bar := HH_TRIANGULAR_BAR( T );
    if IsIdenticalObj( bar, fail ) then
        return fail;
    fi;
    result := HH_COMPARE_RESTRICTIONS( HH_RESTRICT_FROM_BAR( inclusion( F, 0 ), bar ),
        HH_RESTRICT_FROM_BAR( inclusion( G, m ), bar ) );
    if IsIdenticalObj( result, fail ) then
        return fail;
    fi;
    result.triangular := T;
    result.pullback := HH_TRIANGULAR_PULLBACK( C, bar, List( V, ObjectIndex ) );
    if IsIdenticalObj( result.pullback, fail ) then
        return fail;
    fi;
    return result;
end );
