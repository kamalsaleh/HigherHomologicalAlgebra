# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( CubicGradedCategory, [ IsBool ],
  function ( with_differential )
    local C, mul, project, arrow;
    C := CreateCapCategory( "Cubic algebra" );
    if with_differential then
        SetIsDgCategory( C, true );
    else
        SetIsZGradedCategory( C, true );
    fi;
    AddObjectConstructor( C, function ( C, i )
        if i <> 1 then
            Error( "the cubic category has only object 1" );
        fi;
        return CreateCapCategoryObjectWithAttributes( C );
    end );
    AddObjectDatum( C, { C, a } -> 1 );
    AddIsWellDefinedForObjects( C, { C, a } -> true );
    AddIsEqualForObjects( C, { C, a, b } -> true );
    AddMorphismConstructor( C, { C, a, v, b } ->
        CreateCapCategoryMorphismWithAttributes( C, a, b, CubicExampleCoordinates, v ) );
    AddMorphismDatum( C, { C, f } -> CubicExampleCoordinates( f ) );
    AddIsWellDefinedForMorphisms( C, { C, f } ->
        Length( MorphismDatum( f ) ) = 3 and ForAll( MorphismDatum( f ), IsRat ) );
    AddIsEqualForMorphisms( C, { C, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddIsCongruentForMorphisms( C, { C, f, g } -> IsEqualForMorphisms( C, f, g ) );
    arrow := { a, v } -> MorphismConstructor( C, a, v, a );
    AddZeroMorphism( C, { C, a, b } -> arrow( a, [ 0, 0, 0 ] ) );
    AddIdentityMorphism( C, { C, a } -> arrow( a, [ 1, 0, 0 ] ) );
    AddAdditionForMorphisms( C, { C, f, g } ->
        arrow( Source( f ), MorphismDatum( f ) + MorphismDatum( g ) ) );
    AddAdditiveInverseForMorphisms( C, { C, f } -> arrow( Source( f ), -MorphismDatum( f ) ) );
    mul := { v, w } -> List( [ 1 .. 3 ], i -> Sum( [ 1 .. i ], j -> v[j] * w[i-j+1] ) );
    AddPreCompose( C, { C, f, g } ->
        arrow( Source( f ), mul( MorphismDatum( f ), MorphismDatum( g ) ) ) );
    AddDegreeHullOfMorphism( C, { C, f } -> [ 0, 1, 2 ] );
    project := function ( v, n )
        if n < 0 or n > 2 then
            return [ 0, 0, 0 ];
        fi;
        return v[n+1] * IdentityMat( 3 )[n+1];
    end;
    AddHomogeneousComponentOfMorphism( C, { C, f, n } ->
        arrow( Source( f ), project( MorphismDatum( f ), n ) ) );
    if with_differential then
        AddDifferentialOfMorphism( C, { C, f } ->
            arrow( Source( f ), [ 0, 0, MorphismDatum( f )[2] ] ) );
    fi;
    Finalize( C );
    return C;
end );
