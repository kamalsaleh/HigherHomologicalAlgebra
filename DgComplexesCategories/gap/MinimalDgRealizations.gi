# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgPresentationSupport, [ IsGeneratedDgSubcategory ],
  function ( S )
    local objects, support;
    objects := SetOfObjects( S );
    support := function ( X, Y )
        local C;
        C := Source( DgRealizationOnHom( X, Y ) );
        return Filtered( [ LowerBound( C ) .. UpperBound( C ) ], n -> not IsZeroForObjects( C[n] ) );
    end;
    return List( objects, X -> List( objects, Y -> support( X, Y ) ) );
end );

InstallMethod( DgRealizationBounds, [ IsGeneratedDgSubcategory ],
    S -> List( SetOfObjects( S ), X -> [ LowerBoundOfDgComplex( UnderlyingCell( X ) ),
        UpperBoundOfDgComplex( UnderlyingCell( X ) ) ] ) );

InstallMethod( SufficientBoundsForDgRealization, [ IsGeneratedDgSubcategory ],
  function ( S )
    local support;
    support := DgPresentationSupport( S );
    return List( [1..Length( support )], function ( j )
        local degrees;
        degrees := Union( List( support, row -> row[j] ) );
        return [ Minimum( degrees ), Maximum( degrees ) ];
    end );
end );

InstallMethod( DgRealizationWithBounds, [ IsGeneratedDgSubcategory, IsList ],
  function ( S, bounds )
    local m, names, data, objects, arrows, T;
    m := Length( SetOfObjects( S ) );
    if not HasDgPresentationData( S ) or Length( bounds ) <> m then
        Error( "expected one interval per vertex of a presentation" );
    fi;
    names := NamesOfDgGenerators( S );
    data := DgPresentationData( S );
    objects := List( [1..m], i -> [ names[i], bounds[i] ] );
    arrows := List( [1..Length( data[1] )], i ->
        [ names[m+i], data[1][i]{[1,2]}, data[1][i][3], fail ] );
    T := DgCochainComplexCategoryFromGeneratorsAndRelations( objects, arrows, data[2] );
    SetDgPathModel( T, DgPathModel( S ) );
    return T;
end );

# For a map i -> j of degree d, [l_i+d,u_i+d] must meet [l_j,u_j].
# Process one connected component at a time. Only its first vertex has
# a free translation, so all subsequent starts lie in finite intervals.
InstallMethod( MinimalFaithfulDgRealization, [ IsGeneratedDgSubcategory ],
  function ( S )
    local support, vertices, shifts, widths, total, limit, search, cost, result;

    support := DgPresentationSupport( S );
    vertices := [1..Length( support )];
    shifts := List( vertices, i -> List( vertices, j ->
        Union( support[i][j], List( support[j][i], n -> -n ) ) ) );
    widths := List( vertices, i -> 1 + Maximum( shifts[i][i] ) );
    total := bounds -> Sum( bounds, b -> b[2]-b[1]+1 );
    limit := total( SufficientBoundsForDgRealization( S ) );
    if total( DgRealizationBounds( S ) ) < limit and IsFaithfulDgRealization( S ) then
        limit := total( DgRealizationBounds( S ) );
    fi;

    search := function ( placed, bounds, extra )
        local remaining, j, neighbors, add, width, lo, hi, l, next, T;
        remaining := Difference( vertices, placed );
        if IsEmpty( remaining ) then
            T := DgRealizationWithBounds( S, bounds );
            if IsFaithfulDgRealization( T ) then
                return T;
            fi;
            return fail;
        fi;
        j := First( remaining, v -> ForAny( placed, i -> not IsEmpty( shifts[i][v] ) ) );
        if j = fail then
            j := remaining[1];
        fi;
        neighbors := Filtered( placed, i -> not IsEmpty( shifts[i][j] ) );
        for add in [0..extra] do
            if Length( remaining ) = 1 and add <> extra then
                continue;
            fi;
            width := widths[j]+add;
            if IsEmpty( neighbors ) then
                lo := 0;
                hi := 0;
            else
                lo := Maximum( List( neighbors, i -> bounds[i][1]+Maximum( shifts[i][j] )-width+1 ) );
                hi := Minimum( List( neighbors, i -> bounds[i][2]+Minimum( shifts[i][j] ) ) );
            fi;
            for l in [lo..hi] do
                next := ShallowCopy( bounds );
                next[j] := [ l, l+width-1 ];
                T := search( Concatenation( placed, [ j ] ), next, extra-add );
                if T <> fail then
                    return T;
                fi;
            od;
        od;
        return fail;
    end;
    for cost in [Sum( widths )..limit] do
        result := search( [], [], cost-Sum( widths ) );
        if result <> fail then
            return result;
        fi;
    od;
    Error( "no faithful realization found within the regular representation bound" );
end );

InstallMethod( ObstructionToFaithfulDgRealization, [ IsGeneratedDgSubcategory ],
  function ( S )
    local T, F, objects, unit, X, Y, f, n, k, v, eta, witness;
    if IsFaithfulDgRealization( S ) then
        return fail;
    fi;
    if HasMinimalFaithfulDgRealization( S ) then
        T := MinimalFaithfulDgRealization( S );
    else
        T := DgRealizationWithBounds( S, SufficientBoundsForDgRealization( S ) );
        if not IsFaithfulDgRealization( T ) then
            Error( "the regular support bound failed the DG comparison" );
        fi;
    fi;
    F := DgFunctorByImages( T, S, SetOfObjects( S ), GeneratingDgMorphisms( S ) );
    objects := SetOfObjects( T );
    unit := DistinguishedObjectOfHomomorphismStructure( T );
    for X in objects do
        for Y in objects do
            f := DgFunctorOnHom( F, X, Y );
            for n in [LowerBound( Source( f ) )..UpperBound( Source( f ) )] do
                k := KernelEmbedding( f[n] );
                if not IsZeroForObjects( Source( k ) ) then
                    v := PreCompose( BasisOfExternalHom( unit[0], Source( k ) )[1], k );
                    eta := DgCochainComplexMorphism( unit, HomStructure( X, Y ), n, [ v ], 0 );
                    witness := HomStructure( X, Y, eta );
                    return rec( morphism := witness, evaluation := F );
                fi;
            od;
        od;
    od;
    Error( "expected a nonzero evaluation kernel" );
end );

InstallMethod( MinimalFaithfulDgRealizationFromGeneratorsAndRelations, [ IsList, IsList, IsList ],
  function ( names, arrows, relations )
    local seed;
    # A small evaluation target suffices to obtain the abstract source
    # of each comparison, even if every positive-length path disappears.
    seed := _dgcomplexes_WithPathModelOrFail( names, arrows, relations,
      function ( names, arrows, relations, model )
        local S;
        S := DgCochainComplexCategoryFromGeneratorsAndRelations(
            List( names, name -> [ name, [ 0, 0 ] ] ),
            List( arrows, a -> [ a[1], a[2], a[3], fail ] ), relations );
        SetDgPathModel( S, model );
        return S;
    end );
    if seed = fail then
        Error( "no finite normal path basis for this DG presentation" );
    fi;
    return MinimalFaithfulDgRealization( seed );
end );
