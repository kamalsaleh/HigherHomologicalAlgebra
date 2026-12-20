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

InstallMethod( HochschildCupProductOrFail,
    [ IsFpAlgebroidFromDataTables, IsInt, IsInt ], function( A, p, q )
    local data, C, R, V, k, n, H, projection, component, cycles, cup, quotient, result;
    data := HH_BAR_DATA( A );
    if IsIdenticalObj( data, fail ) then
        return fail;
    fi;
    C := data.complex;
    R := RangeCategoryOfHomomorphismStructure( A );
    n := p + q;
    H := TensorProductOnObjects( CohomologyAt( C, p ), CohomologyAt( C, q ) );
    if IsZero( H ) or IsZero( CohomologyAt( C, n ) ) then
        return ZeroMorphism( H, CohomologyAt( C, n ) );
    fi;
    V := SetOfObjects( A );
    k := CommutativeSemiringOfLinearCategory( A );
    projection := function( s, a, b )
        local i;
        i := PositionProperty( data.paths[b-a+1], t ->
            t.v = s.v{[ a .. b ]} and t.e = s.e{[ a .. b-1 ]} );
        return ProjectionInFactorOfDirectSum( R, data.terms[b-a+1], i );
    end;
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
    cycles := TensorProductOnMorphisms( CocyclesEmbeddingAt( C, p ), CocyclesEmbeddingAt( C, q ) );
    cup := PreCompose( cycles, UniversalMorphismIntoDirectSum( R, data.terms[n+1],
        Range( cycles ), List( data.paths[n+1], component ) ) );
    if not IsZero( PreCompose( cup, C^n ) ) then
        return fail;
    fi;
    cup := PreCompose( KernelLift( C^n, cup ), HH_BAR_PROJECTION( C, n ) );
    quotient := TensorProductOnMorphisms( HH_BAR_PROJECTION( C, p ), HH_BAR_PROJECTION( C, q ) );
    result := Colift( quotient, cup );
    if not IsCongruentForMorphisms( PreCompose( quotient, result ), cup ) then
        return fail;
    fi;
    return result;
end );
