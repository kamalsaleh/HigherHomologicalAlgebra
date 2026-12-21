# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgFullEmbeddingByBasisOrFail, [ IsCapCategory, IsCapCategory, IsList ],
  function ( A, C, images )
    local vertices, obj, F, a, b, arrows;
    vertices := SetOfObjectsOfCategory( A );
    if Length( images ) <> Length( vertices ) or not ForAll( images, X ->
        IsCapCategoryObject( X ) and IsIdenticalObj( CapCategory( X ), C ) )
       or not IsDuplicateFreeList( images ) then
        return fail;
    fi;
    images := Immutable( images );
    obj := X -> images[Position( vertices, X )];
    if not ForAll( Cartesian( vertices, vertices ), t ->
        Length( BasisOfExternalHom( t[1], t[2] ) ) =
        Length( BasisOfExternalHom( obj( t[1] ), obj( t[2] ) ) ) ) then
        return fail;
    fi;
    F := CapFunctor( "Full DG embedding by basis", A, C );
    AddObjectFunction( F, obj );
    AddMorphismFunction( F, { X, f, Y } -> LinearCombinationOfMorphisms( C, X,
        CoefficientsOfMorphism( f ), BasisOfExternalHom( X, Y ), Y ) );
    if not ForAll( vertices, X -> ApplyFunctor( F, IdentityMorphism( X ) ) = IdentityMorphism( obj( X ) ) ) then
        return fail;
    fi;
    arrows := _DG_MODULE_ARROWS( vertices );
    for a in arrows do
        if not RespectsDgStructureOnMorphism( F, a ) then
            return fail;
        fi;
        for b in Filtered( arrows, g -> Source( g ) = Range( a ) ) do
            if ApplyFunctor( F, PreCompose( a, b ) ) <>
                PreCompose( ApplyFunctor( F, a ), ApplyFunctor( F, b ) ) then
                return fail;
            fi;
        od;
    od;
    SetIsDgFunctor( F, true );
    return F;
end );

InstallMethodWithCache( DgHochschildRestrictionOrFail, [ IsCapFunctor, IsInt ],
  function ( F, p )
    local A, C, vertices, images, inverse, i, j, B, D, matrix, K, L, component;
    if not HasIsDgFunctor( F ) or not IsDgFunctor( F ) then
        return fail;
    fi;
    A := SourceOfFunctor( F );
    C := RangeOfFunctor( F );
    vertices := SetOfObjectsOfCategory( A );
    images := List( vertices, X -> ApplyFunctor( F, X ) );
    if not IsDuplicateFreeList( images ) then
        return fail;
    fi;
    inverse := List( vertices, X -> [] );
    for i in [1..Length( vertices )] do
        for j in [1..Length( vertices )] do
            B := BasisOfExternalHom( vertices[i], vertices[j] );
            D := BasisOfExternalHom( images[i], images[j] );
            if Length( B ) <> Length( D ) then
                return fail;
            fi;
            if not IsEmpty( B ) then
                matrix := List( B, b -> CoefficientsOfMorphism( ApplyFunctor( F, b ) ) );
                if RankMat( matrix ) <> Length( B ) then
                    return fail;
                fi;
                inverse[i][j] := Inverse( matrix );
            fi;
        od;
    od;
    K := DgHochschildCochains( C, p );
    L := DgHochschildCochains( A, p );
    component := function ( n )
        local rows, cols, restrict;
        rows := DgHochschildBasisLabels( C, p, n );
        cols := DgHochschildBasisLabels( A, p, n );
        # Evaluate an elementary cochain on the images of the input
        # letters, then pull the output back through the inverse Hom map.
        restrict := function ( t )
            local s, r, k, output, terms, label, c, l, index, b;
            s := Position( images, t[1] );
            r := Position( images, Range( t[3] ) );
            if s = fail or r = fail then
                return [];
            fi;
            k := Position( BasisOfExternalHom( t[1], Range( t[3] ) ), t[3] );
            output := inverse[s][r][k];
            terms := [];
            for label in cols do
                b := label[3];
                if label[1] = vertices[s] and Range( b ) = vertices[r] and Length( label[2] ) = Length( t[2] ) then
                    c := output[Position( BasisOfExternalHom( vertices[s], vertices[r] ), b )];
                    for l in [1..Length( t[2] )] do
                        if IsZero( c ) then
                            break;
                        fi;
                        index := Position( BasisOfExternalHom( ApplyFunctor( F, Source( label[2][l] ) ),
                            ApplyFunctor( F, Range( label[2][l] ) ) ), t[2][l] );
                        if index = fail then
                            c := 0;
                            break;
                        fi;
                        c := c * CoefficientsOfMorphism( ApplyFunctor( F, label[2][l] ) )[index];
                    od;
                    if not IsZero( c ) then
                        Add( terms, [ c, label ] );
                    fi;
                fi;
            od;
            return terms;
        end;
        return _DG_BAR_MATRIX( rows, cols, restrict );
    end;
    return CreateComplexMorphism( CapCategory( K ), K, AsZFunction( component ), L );
end );

InstallMethodWithCache( DgHochschildRestrictionAtOrFail, [ IsCapFunctor, IsInt, IsInt ],
  function ( F, p, n )
    local restriction;
    if ForAny( [ SourceOfFunctor( F ), RangeOfFunctor( F ) ],
        C -> DgHochschildCohomologyAtOrFail( C, p, n ) = fail ) then
        return fail;
    fi;
    restriction := DgHochschildRestrictionOrFail( F, p );
    if restriction = fail then
        return fail;
    fi;
    return CohomologyFunctorialAt( restriction, n );
end );

InstallMethod( DgMoritaComparisonAtOrFail, [ IsCapFunctor, IsCapFunctor, IsInt, IsInt ],
  function ( F, G, p, n )
    local left, right;
    if not IsIdenticalObj( RangeOfFunctor( F ), RangeOfFunctor( G ) ) then
        return fail;
    fi;
    left := DgHochschildRestrictionAtOrFail( F, p, n );
    right := DgHochschildRestrictionAtOrFail( G, p, n );
    if left = fail or right = fail or not IsIsomorphism( left ) or not IsIsomorphism( right ) then
        return fail;
    fi;
    return PreCompose( InverseForMorphisms( left ), right );
end );

InstallMethod( DgHochschildCocycleLiftOrFail, [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism ],
  function ( F, p, n, f )
    local r, z, lift;
    r := DgHochschildRestrictionOrFail( F, p );
    if r = fail then
        return fail;
    fi;
    z := LiftOrFail( f, CocyclesEmbeddingAt( Range( r ), n ) );
    if z = fail then
        return fail;
    fi;
    lift := LiftOrFail( z, CocyclesFunctorialAt( r, n ) );
    if lift = fail then
        return fail;
    fi;
    return PreCompose( lift, CocyclesEmbeddingAt( Source( r ), n ) );
end );

InstallMethod( DgHochschildSliceInverseOrFail, [ IsCapFunctor, IsCapFunctor, IsInt ],
  function ( F, G, p )
    local maps, restriction;
    if not IsIdenticalObj( RangeOfFunctor( F ), RangeOfFunctor( G ) ) then
        return fail;
    fi;
    maps := List( [ F, G ], f -> DgHochschildRestrictionAtOrFail( f, p, 1 ) );
    if fail in maps then
        return fail;
    fi;
    restriction := UniversalMorphismIntoDirectSum( maps );
    if not IsIsomorphism( restriction ) then
        return fail;
    fi;
    return InverseForMorphisms( restriction );
end );

InstallMethod( DgHochschildMixedCupIsomorphismOrFail, [ IsCapFunctor, IsCapFunctor, IsInt ],
  function ( F, G, p )
    local C, inverse, H, objects, U, bases, products, map;
    C := RangeOfFunctor( F );
    inverse := DgHochschildSliceInverseOrFail( F, G, p );
    H := DgHochschildCohomologyAtOrFail( C, p, 2 );
    if inverse = fail or H = fail then
        return fail;
    fi;
    objects := List( [ F, G ], f -> DgHochschildCohomologyAtOrFail( SourceOfFunctor( f ), p, 1 ) );
    U := CategoryOfRowsObject( CapCategory( H ), 1 );
    bases := List( [1,2], i -> List( BasisOfExternalHom( U, objects[i] ), x ->
        PreCompose( PreCompose( x, InjectionOfCofactorOfDirectSum( objects, i ) ), inverse ) ) );
    products := List( Cartesian( bases[1], bases[2] ), t ->
        DgHochschildCupProductOnCohomologyOrFail( C, p, 1, t[1], 1, t[2] ) );
    if fail in products then
        return fail;
    elif IsEmpty( products ) then
        map := UniversalMorphismFromZeroObject( H );
    else
        map := UniversalMorphismFromDirectSum( products );
    fi;
    if not IsIsomorphism( map ) then
        return fail;
    fi;
    return map;
end );
