# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( TotalDgCategory, [ IsDgCochainComplexCategory ],
  function ( D )
    local C, zero, compare, A, scale;

    C := CreateCapCategory( Concatenation( "TotalDgCategory( ", Name( D ), " )" ),
        IsTotalDgCategory, IsTotalDgObject, IsTotalDgMorphism, IsCapCategoryTwoCell );
    SetUnderlyingCategory( C, D );
    SetIsAbCategory( C, true );

    AddObjectConstructor( C, function ( C, X )
        if not IsIdenticalObj( CapCategory( X ), D ) or
           not HasLowerBoundOfDgComplex( X ) or not HasUpperBoundOfDgComplex( X ) then
            Error( "expected a bounded complex in the underlying DG category" );
        fi;
        return CreateCapCategoryObjectWithAttributes( C, UnderlyingCell, X );
    end );
    AddObjectDatum( C, { C, X } -> UnderlyingCell( X ) );
    AddIsEqualForObjects( C, { C, X, Y } -> IsEqualForObjects( D, ObjectDatum( X ), ObjectDatum( Y ) ) );
    AddIsWellDefinedForObjects( C, { C, X } -> IsWellDefinedForObjects( D, ObjectDatum( X ) ) );

    zero := { X, Y, n } -> DgCochainComplexMorphism( D, X, Y,
        Pair( n, AsZFunction( i -> ZeroMorphism( X[i], Y[i+n] ) ) ) );

    AddMorphismConstructor( C, function ( C, X, data, Y )
        local S, T, hull, z;
        S := ObjectDatum( X );
        T := ObjectDatum( Y );
        hull := Immutable( Set( data[1] ) );
        if not ForAll( hull, IsInt ) or not IsZFunction( data[2] ) then
            Error( "expected integer degrees and a Z-function" );
        fi;
        z := data[2];
        return CreateCapCategoryMorphismWithAttributes( C, X, Y,
            DegreeHullOfMorphism, hull,
            HomogeneousComponentsOfMorphism, AsZFunction( function ( n )
                if n in hull then
                    return z[n];
                fi;
                return zero( S, T, n );
            end ) );
    end );
    AddMorphismDatum( C, { C, f } -> Pair( DegreeHullOfMorphism( f ), HomogeneousComponentsOfMorphism( f ) ) );
    AddIsWellDefinedForMorphisms( C, function ( C, f )
        local z;
        z := HomogeneousComponentsOfMorphism( f );
        return ForAll( DegreeHullOfMorphism( f ), n ->
            IsIdenticalObj( CapCategory( z[n] ), D ) and DegreeOfDgComplexMorphism( z[n] ) = n
            and Source( z[n] ) = ObjectDatum( Source( f ) ) and Range( z[n] ) = ObjectDatum( Range( f ) )
            and IsWellDefinedForMorphisms( D, z[n] ) );
    end );

    compare := { f, g, test } -> ForAll( Union( DegreeHullOfMorphism( f ), DegreeHullOfMorphism( g ) ),
        n -> test( D, HomogeneousComponentsOfMorphism( f )[n], HomogeneousComponentsOfMorphism( g )[n] ) );
    AddIsEqualForMorphisms( C, { C, f, g } -> compare( f, g, IsEqualForMorphisms ) );
    AddIsCongruentForMorphisms( C, { C, f, g } -> compare( f, g, IsCongruentForMorphisms ) );
    AddIdentityMorphism( C, { C, X } -> TotalDgMorphism( X, [ IdentityMorphism( D, ObjectDatum( X ) ) ], X ) );
    AddZeroMorphism( C, { C, X, Y } -> TotalDgMorphism( X, [ ], Y ) );
    AddIsZeroForMorphisms( C, { C, f } -> IsEmpty( NonZeroDegreesOfMorphism( f ) ) );
    AddAdditionForMorphisms( C, { C, f, g } -> MorphismConstructor( C, Source( f ),
        Pair( Union( DegreeHullOfMorphism( f ), DegreeHullOfMorphism( g ) ),
            ApplyMap( [ HomogeneousComponentsOfMorphism( f ), HomogeneousComponentsOfMorphism( g ) ], { a, b } -> a + b ) ), Range( f ) ) );
    AddAdditiveInverseForMorphisms( C, { C, f } -> MorphismConstructor( C, Source( f ),
        Pair( DegreeHullOfMorphism( f ), ApplyMap( HomogeneousComponentsOfMorphism( f ), AdditiveInverse ) ), Range( f ) ) );

    AddPreCompose( C, function ( C, f, g )
        local S, T, a, b, z;
        S := DegreeHullOfMorphism( f );
        T := DegreeHullOfMorphism( g );
        a := HomogeneousComponentsOfMorphism( f );
        b := HomogeneousComponentsOfMorphism( g );
        # Only evaluate pairs on the requested diagonal.
        z := AsZFunction( n -> Sum( Filtered( S, p -> n-p in T ),
            p -> PreCompose( D, a[p], b[n-p] ) ) );
        return MorphismConstructor( C, Source( f ),
            Pair( Set( Cartesian( S, T ), Sum ), z ), Range( g ) );
    end );

    A := UnderlyingCategory( D );
    if HasIsLinearCategoryOverCommutativeRing( A ) and IsLinearCategoryOverCommutativeRing( A )
       and CanCompute( A, "MultiplyWithElementOfCommutativeSemiringForMorphisms" ) then
        SetIsLinearCategoryOverCommutativeRing( C, true );
        SetCommutativeSemiringOfLinearCategory( C, CommutativeSemiringOfLinearCategory( A ) );
        scale := { r, a } -> DgCochainComplexMorphism( D, Source( a ), Range( a ),
            Pair( DegreeOfDgComplexMorphism( a ), ApplyMap( Morphisms( a ),
                u -> MultiplyWithElementOfCommutativeSemiringForMorphisms( A, r, u ) ) ) );
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( C,
            { C, r, f } -> MorphismConstructor( C, Source( f ),
                Pair( DegreeHullOfMorphism( f ), ApplyMap( HomogeneousComponentsOfMorphism( f ),
                    a -> scale( r, a ) ) ), Range( f ) ) );
    fi;

    Finalize( C );
    return C;
end );

InstallMethod( TotalDgMorphism, [ IsTotalDgObject, IsList, IsTotalDgObject ],
  function ( X, maps, Y )
    local C, terms, degree;
    C := CapCategory( X );
    if not IsIdenticalObj( C, CapCategory( Y ) ) or not ForAll( maps, f ->
        IsDgCochainComplexMorphism( f ) and IsIdenticalObj( CapCategory( f ), UnderlyingCategory( C ) )
        and Source( f ) = ObjectDatum( X ) and Range( f ) = ObjectDatum( Y ) ) then
        Error( "expected parallel homogeneous maps between the underlying complexes" );
    fi;
    terms := ShallowCopy( maps );
    degree := DegreeOfDgComplexMorphism;
    return MorphismConstructor( C, X, Pair( Set( terms, degree ),
        AsZFunction( n -> Sum( Filtered( terms, f -> degree( f ) = n ) ) ) ), Y );
end );

InstallMethod( NonZeroDegreesOfMorphism, [ IsTotalDgMorphism ],
  function ( f )
    local X;
    X := ObjectDatum( Source( f ) );
    return Filtered( DegreeHullOfMorphism( f ), n -> not ForAll(
        [ LowerBoundOfDgComplex( X ) .. UpperBoundOfDgComplex( X ) ],
        i -> IsZeroForMorphisms( HomogeneousComponentsOfMorphism( f )[n][i] ) ) );
end );

InstallMethod( IsHomogeneousMorphism, [ IsTotalDgMorphism ], f -> Length( NonZeroDegreesOfMorphism( f ) ) <= 1 );
InstallMethod( DegreeOfHomogeneousMorphismOrFail, [ IsTotalDgMorphism ],
  function ( f )
    if Length( NonZeroDegreesOfMorphism( f ) ) = 1 then
        return NonZeroDegreesOfMorphism( f )[1];
    fi;
    return fail;
end );

InstallMethod( HomogeneousComponentOfMorphism, [ IsTotalDgMorphism, IsInt ],
    { f, n } -> MorphismConstructor( CapCategory( f ), Source( f ),
        Pair( Intersection( [ n ], DegreeHullOfMorphism( f ) ), HomogeneousComponentsOfMorphism( f ) ), Range( f ) ) );

InstallMethod( Differential, [ IsTotalDgMorphism ],
    f -> MorphismConstructor( CapCategory( f ), Source( f ),
        Pair( List( DegreeHullOfMorphism( f ), n -> n + 1 ),
            ApplyShift( ApplyMap( HomogeneousComponentsOfMorphism( f ), Differential ), -1 ) ), Range( f ) ) );

InstallMethod( GradingInvolution, [ IsTotalDgMorphism ],
    f -> MorphismConstructor( CapCategory( f ), Source( f ),
        Pair( DegreeHullOfMorphism( f ), ApplyMap( HomogeneousComponentsOfMorphism( f ),
            a -> (-1)^DegreeOfDgComplexMorphism( a ) * a ) ), Range( f ) ) );
