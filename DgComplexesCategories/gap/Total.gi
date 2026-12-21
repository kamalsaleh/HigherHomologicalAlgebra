# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "_DG_TOTAL_CATEGORY",
  function ( D )
    local C, zero, compare, A, scale, filter;

    filter := IsTotalDgMorphism;
    if IsDgFunctorCategory( D ) then
        filter := IsTotalDgNaturalTransformation;
    fi;
    C := CreateCapCategory( Concatenation( "TotalDgCategory( ", Name( D ), " )" ),
        IsTotalDgCategory, IsTotalDgObject, filter, IsCapCategoryTwoCell );
    SetUnderlyingCategory( C, D );
    SetIsDgCategory( C, true );

    AddObjectConstructor( C, function ( C, X )
        if not IsIdenticalObj( CapCategory( X ), D ) or
           ( IsDgCochainComplexCategory( D ) and not ( HasLowerBoundOfDgComplex( X ) and HasUpperBoundOfDgComplex( X ) ) ) then
            Error( "expected an object of the underlying DG category with bounded support" );
        fi;
        return CreateCapCategoryObjectWithAttributes( C, UnderlyingCell, X );
    end );
    if IsGeneratedDgSubcategory( D ) then
        SetIsObjectFiniteCategory( C, true );
        AddSetOfObjectsOfCategory( C, C -> List( SetOfObjects( D ), X -> ObjectConstructor( C, X ) ) );
    fi;
    AddObjectDatum( C, { C, X } -> UnderlyingCell( X ) );
    AddIsEqualForObjects( C, { C, X, Y } -> IsEqualForObjects( D, ObjectDatum( X ), ObjectDatum( Y ) ) );
    AddIsWellDefinedForObjects( C, { C, X } -> IsWellDefinedForObjects( D, ObjectDatum( X ) ) );

    zero := function ( X, Y, n )
        local U, H;
        if IsDgCochainComplexCategory( D ) then
            return DgCochainComplexMorphism( D, X, Y,
                Pair( n, AsZFunction( i -> ZeroMorphism( X[i], Y[i+n] ) ) ) );
        fi;
        U := DistinguishedObjectOfHomomorphismStructure( D );
        H := HomStructure( X, Y );
        return HomStructure( X, Y, DgCochainComplexMorphism( U, H, n, [ ZeroMorphism( U[0], H[n] ) ], 0 ) );
    end;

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
            DegreeHullOfTotalDgMorphism, hull,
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
    if IsDgFunctorCategory( D ) then
        A := UnderlyingCategory( A );
    fi;
    if HasIsLinearCategoryOverCommutativeRing( A ) and IsLinearCategoryOverCommutativeRing( A )
       and CanCompute( A, "MultiplyWithElementOfCommutativeSemiringForMorphisms" ) then
        SetIsLinearCategoryOverCommutativeRing( C, true );
        SetCommutativeSemiringOfLinearCategory( C, CommutativeSemiringOfLinearCategory( A ) );
        scale := { r, a } -> DgCochainComplexMorphism( D, Source( a ), Range( a ),
            Pair( DegreeOfDgComplexMorphism( a ), ApplyMap( Morphisms( a ),
                u -> MultiplyWithElementOfCommutativeSemiringForMorphisms( A, r, u ) ) ) );
        if not IsDgCochainComplexCategory( D ) then
            scale := function ( r, a )
                local v, n;
                v := HomStructure( a );
                n := DegreeOfDgComplexMorphism( a );
                return HomStructure( Source( a ), Range( a ),
                    DgCochainComplexMorphism( Source( v ), Range( v ), n, [ r * v[0] ], 0 ) );
            end;
        fi;
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( C,
            { C, r, f } -> MorphismConstructor( C, Source( f ),
                Pair( DegreeHullOfMorphism( f ), ApplyMap( HomogeneousComponentsOfMorphism( f ),
                    a -> scale( r, a ) ) ), Range( f ) ) );
    fi;

    AddDegreeHullOfMorphism( C, { C, f } -> DegreeHullOfTotalDgMorphism( f ) );
    AddHomogeneousComponentOfMorphism( C, { C, f, n } -> MorphismConstructor( C, Source( f ),
        Pair( Intersection( [ n ], DegreeHullOfMorphism( C, f ) ), HomogeneousComponentsOfMorphism( f ) ), Range( f ) ) );
    AddDifferentialOfMorphism( C, { C, f } -> MorphismConstructor( C, Source( f ),
        Pair( List( DegreeHullOfMorphism( C, f ), n -> n + 1 ),
            ApplyShift( ApplyMap( HomogeneousComponentsOfMorphism( f ), Differential ), -1 ) ), Range( f ) ) );
    # Testing the inner maps directly avoids a cycle through IsZeroForMorphisms.
    AddNonZeroDegreesOfMorphism( C, function ( C, f )
        local X;
        if not IsDgCochainComplexCategory( D ) then
            return Filtered( DegreeHullOfMorphism( C, f ), n ->
                not IsZeroForMorphisms( HomStructure( HomogeneousComponentsOfMorphism( f )[n] )[0] ) );
        fi;
        X := ObjectDatum( Source( f ) );
        return Filtered( DegreeHullOfMorphism( C, f ), n -> not ForAll(
            [ LowerBoundOfDgComplex( X ) .. UpperBoundOfDgComplex( X ) ],
            i -> IsZeroForMorphisms( HomogeneousComponentsOfMorphism( f )[n][i] ) ) );
    end );
    # Keep the sparse implementation lazy, even for large degree hulls.
    AddGradingInvolution( C, { C, f } -> MorphismConstructor( C, Source( f ),
        Pair( DegreeHullOfMorphism( C, f ), ApplyMap( HomogeneousComponentsOfMorphism( f ),
            a -> (-1)^DegreeOfDgComplexMorphism( a ) * a ) ), Range( f ) ) );

    _DG_INSTALL_TOTAL_HOM( C );
    Finalize( C );
    return C;
end );

InstallMethod( TotalDgCategory, [ IsDgCochainComplexCategory ], _DG_TOTAL_CATEGORY );
InstallMethod( TotalDgCategory, [ IsGeneratedDgSubcategory ], _DG_TOTAL_CATEGORY );
InstallMethod( TotalDgCategory, [ IsDgFunctorCategory ], _DG_TOTAL_CATEGORY );

InstallMethod( TotalDgMorphism, [ IsTotalDgObject, IsList, IsTotalDgObject ],
  function ( X, maps, Y )
    local C, terms, degree;
    C := CapCategory( X );
    if not IsIdenticalObj( C, CapCategory( Y ) ) or not ForAll( maps, f ->
        IsDgComplexMorphism( f ) and IsIdenticalObj( CapCategory( f ), UnderlyingCategory( C ) )
        and Source( f ) = ObjectDatum( X ) and Range( f ) = ObjectDatum( Y ) ) then
        Error( "expected parallel homogeneous maps between the underlying complexes" );
    fi;
    terms := ShallowCopy( maps );
    degree := DegreeOfDgComplexMorphism;
    return MorphismConstructor( C, X, Pair( Set( terms, degree ),
        AsZFunction( n -> Sum( Filtered( terms, f -> degree( f ) = n ) ) ) ), Y );
end );

InstallMethod( Differential, [ IsTotalDgMorphism ], f -> DifferentialOfMorphism( f ) );
