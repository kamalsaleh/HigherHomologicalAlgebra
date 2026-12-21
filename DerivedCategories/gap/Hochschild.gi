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
    projection := HH_BAR_STRING_PROJECTION( data, R );
    cycles := TensorProductOnMorphisms( CocyclesEmbeddingAt( C, p ), CocyclesEmbeddingAt( C, q ) );
    value := PreCompose( cycles, operation( data, R, projection, Range( cycles ) ) );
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
            TensorProductOnMorphisms( f, f ), HH_BAR_INSERTIONS( data, R,
                HH_BAR_STRING_PROJECTION( data, R ), 2, 2 ) ] );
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
