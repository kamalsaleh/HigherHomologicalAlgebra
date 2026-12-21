# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "_DG_MODULE_TARGET", function ( )
    return TotalDgCategory( DgCochainComplexCategory( _dgcomplexes_PresentationRows ) );
end );

BindGlobal( "_DG_MODULE_ARROWS", vertices ->
    Concatenation( List( Cartesian( vertices, vertices ), p -> BasisOfExternalHom( p[1], p[2] ) ) ) );

InstallMethod( DgModuleAt, [ IsRightDgModule, IsCapCategoryCell ],
    { M, X } -> ApplyFunctor( ObjectDatum( M ), DgOpposite( X ) ) );

InstallMethod( DgComponentAt, [ IsRightDgModuleMorphism, IsCapCategoryObject ],
  function ( t, X )
    local C;
    C := UnderlyingCategory( CapCategory( t ) );
    if not IsIdenticalObj( C, CapCategory( X ) ) then
        Error( "expected a vertex of the module source category" );
    fi;
    return MorphismDatum( t )[Position( SetOfObjectsOfCategory( C ), X )];
end );

BindGlobal( "_DG_MODULE_FLATTEN", t -> Concatenation( List( MorphismDatum( t ), CoefficientsOfMorphism ) ) );

# Each column of the signed naturality equations is evaluated on one
# pointwise basis vector. GAP stores these vectors as rows.
InstallMethodWithCache( DgModuleHomCoordinates, [ IsRightDgModule, IsRightDgModule ],
  function ( M, N )
    local R, vertices, zeros, vectors, arrows, defect, rows, kernel, basis;
    R := CapCategory( M );
    vertices := SetOfObjectsOfCategory( UnderlyingCategory( R ) );
    zeros := MorphismDatum( ZeroMorphism( M, N ) );
    vectors := Concatenation( List( [1..Length( vertices )], i ->
        List( BasisOfExternalHom( Source( zeros[i] ), Range( zeros[i] ) ), function ( b )
            local parts;
            parts := ShallowCopy( zeros );
            parts[i] := b;
            return parts;
        end ) ) );
    if IsEmpty( vectors ) then
        return Pair( [], [] );
    fi;
    arrows := _DG_MODULE_ARROWS( vertices );
    defect := function ( parts, a )
        local u, v, g;
        u := parts[Position( vertices, Range( a ) )];
        v := parts[Position( vertices, Source( a ) )];
        g := DgModuleAt( N, a );
        if IsOddInt( DegreeOfHomogeneousMorphismOrFail( a ) ) then
            u := GradingInvolution( u );
        fi;
        return CoefficientsOfMorphism( PreCompose( DgModuleAt( M, a ), v ) - PreCompose( u, g ) );
    end;
    rows := List( vectors, parts -> Concatenation( List( arrows, a -> defect( parts, a ) ) ) );
    if IsEmpty( rows[1] ) then
        kernel := IdentityMat( Length( vectors ) );
    else
        kernel := NullspaceMat( rows );
    fi;
    basis := List( kernel, row -> MorphismConstructor( R, M,
        List( [1..Length( vertices )], i -> LinearCombinationOfMorphisms( CapCategory( zeros[i] ),
            Source( zeros[i] ), row, List( vectors, parts -> parts[i] ), Range( zeros[i] ) ) ), N ) );
    return Pair( basis, List( basis, _DG_MODULE_FLATTEN ) );
end );

InstallMethod( RightDgModules, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local R, vertices, arrows, T, unary, binary;
    if not ForAll( [ "SetOfObjectsOfCategory", "BasisOfExternalHom", "CoefficientsOfMorphism" ],
        op -> CanCompute( C, op ) ) or not IsIdenticalObj(
        CommutativeSemiringOfLinearCategory( C ), _dgcomplexes_PresentationField ) then
        Error( "expected a finite DG category over the presentation field" );
    fi;
    vertices := SetOfObjectsOfCategory( C );
    arrows := _DG_MODULE_ARROWS( vertices );
    if not ForAll( arrows, IsHomogeneousMorphism ) then
        Error( "expected homogeneous external bases" );
    fi;
    T := _DG_MODULE_TARGET( );
    R := CreateCapCategory( Concatenation( "Right DG modules over ", Name( C ) ),
        IsRightDgModuleCategory, IsRightDgModule, IsRightDgModuleMorphism, IsCapCategoryTwoCell );
    SetUnderlyingCategory( R, C );
    SetDgModuleValueCategory( R, T );
    SetIsDgCategory( R, true );
    SetCommutativeSemiringOfLinearCategory( R, _dgcomplexes_PresentationField );
    SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( R, true );
    AddObjectConstructor( R, function ( R, F )
        if not IsIdenticalObj( SourceOfFunctor( F ), DgOpposite( C ) ) or
           not IsIdenticalObj( RangeOfFunctor( F ), T ) or not IsDgFunctor( F ) then
            Error( "expected a DG functor from the signed opposite to total row complexes" );
        fi;
        return CreateCapCategoryObjectWithAttributes( R, DgModuleAction, F );
    end );
    AddObjectDatum( R, { R, M } -> DgModuleAction( M ) );
    AddIsEqualForObjects( R, { R, M, N } ->
        ForAll( Concatenation( vertices, arrows ), x -> DgModuleAt( M, x ) = DgModuleAt( N, x ) ) );
    AddIsWellDefinedForObjects( R, { R, M } -> ForAll( vertices, X ->
        IsWellDefinedForObjects( DgModuleAt( M, X ) ) ) and ForAll( arrows, a ->
        RespectsDgStructureOnMorphism( ObjectDatum( M ), DgOpposite( a ) ) ) );
    AddMorphismConstructor( R, { R, M, parts, N } ->
        CreateCapCategoryMorphismWithAttributes( R, M, N, DgModuleComponents, Immutable( parts ) ) );
    AddMorphismDatum( R, { R, t } -> DgModuleComponents( t ) );
    AddIsWellDefinedForMorphisms( R, function ( R, t )
        local M, N;
        M := Source( t );
        N := Range( t );
        return Length( MorphismDatum( t ) ) = Length( vertices ) and
            ForAll( vertices, X -> Source( DgComponentAt( t, X ) ) = DgModuleAt( M, X ) and
                Range( DgComponentAt( t, X ) ) = DgModuleAt( N, X ) and
                IsWellDefinedForMorphisms( DgComponentAt( t, X ) ) ) and
            ForAll( arrows, a -> IsDgNaturalOnMorphism( ObjectDatum( M ), ObjectDatum( N ),
                DgOpposite( a ), DgComponentAt( t, Range( a ) ), DgComponentAt( t, Source( a ) ) ) );
    end );
    AddIsEqualForMorphisms( R, { R, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddIsCongruentForMorphisms( R, { R, f, g } -> IsEqualForMorphisms( R, f, g ) );
    AddZeroMorphism( R, { R, M, N } -> MorphismConstructor( R, M, List( vertices, X ->
        ZeroMorphism( DgModuleAt( M, X ), DgModuleAt( N, X ) ) ), N ) );
    AddIdentityMorphism( R, { R, M } -> MorphismConstructor( R, M, List( vertices, X ->
        IdentityMorphism( DgModuleAt( M, X ) ) ), M ) );
    unary := { f, op } -> MorphismConstructor( R, Source( f ), List( MorphismDatum( f ), op ), Range( f ) );
    binary := { f, g, op } -> MorphismConstructor( R, Source( f ),
        ListN( MorphismDatum( f ), MorphismDatum( g ), op ), Range( g ) );
    AddPreCompose( R, { R, f, g } -> binary( f, g, PreCompose ) );
    AddAdditionForMorphisms( R, { R, f, g } -> binary( f, g, AdditionForMorphisms ) );
    AddAdditiveInverseForMorphisms( R, { R, f } -> unary( f, AdditiveInverseForMorphisms ) );
    AddMultiplyWithElementOfCommutativeSemiringForMorphisms( R,
        { R, r, f } -> unary( f, u -> r * u ) );
    AddDegreeHullOfMorphism( R, { R, f } -> Union( List( MorphismDatum( f ), DegreeHullOfMorphism ) ) );
    AddHomogeneousComponentOfMorphism( R, { R, f, n } ->
        unary( f, u -> HomogeneousComponentOfMorphism( u, n ) ) );
    AddDifferentialOfMorphism( R, { R, f } -> unary( f, DifferentialOfMorphism ) );
    AddBasisOfExternalHom( R, { R, M, N } -> DgModuleHomCoordinates( M, N )[1] );
    AddCoefficientsOfMorphism( R, function ( R, t )
        local rows;
        rows := DgModuleHomCoordinates( Source( t ), Range( t ) )[2];
        if IsEmpty( rows ) then
            return [];
        fi;
        return SolutionMat( rows, _DG_MODULE_FLATTEN( t ) );
    end );
    # Solve inside the natural transformations, since independent lifts
    # at the vertices need not commute with the action.
    AddWitnessForExactnessOfDgMorphismOrFail( R, function ( R, t )
        local B, c;
        if IsZeroForMorphisms( t ) then
            return ZeroMorphism( Source( t ), Range( t ) );
        fi;
        B := BasisOfExternalHom( Source( t ), Range( t ) );
        c := SolutionMat( List( B, b -> _DG_MODULE_FLATTEN( DifferentialOfMorphism( b ) ) ),
            _DG_MODULE_FLATTEN( t ) );
        if c = fail then
            return fail;
        fi;
        return LinearCombinationOfMorphisms( R, Source( t ), c, B, Range( t ) );
    end );
    AddIsExactDgMorphism( R, { R, t } -> WitnessForExactnessOfDgMorphismOrFail( R, t ) <> fail );
    Finalize( R );
    return R;
end );

InstallMethod( RightDgModuleOrFail, [ IsCapCategory and IsDgCategory, IsList, IsFunction ],
  function ( C, values, action )
    local R, T, vertices, arrows, images, value, F, a, b, i;
    R := RightDgModules( C );
    T := _DG_MODULE_TARGET( );
    vertices := SetOfObjectsOfCategory( C );
    if Length( values ) <> Length( vertices ) or not ForAll( values, X ->
        IsCapCategoryObject( X ) and IsIdenticalObj( CapCategory( X ), T ) and IsWellDefinedForObjects( X ) ) then
        return fail;
    fi;
    values := Immutable( values );
    value := X -> values[Position( vertices, X )];
    arrows := _DG_MODULE_ARROWS( vertices );
    images := List( arrows, action );
    for i in [1..Length( arrows )] do
        a := arrows[i];
        b := images[i];
        if not IsCapCategoryMorphism( b ) or not IsIdenticalObj( CapCategory( b ), T )
           or Source( b ) <> value( Range( a ) ) or Range( b ) <> value( Source( a ) )
           or not IsWellDefinedForMorphisms( b ) then
            return fail;
        fi;
    od;
    F := CapFunctor( "Right DG action", DgOpposite( C ), T );
    AddObjectFunction( F, X -> value( DgOpposite( X ) ) );
    AddMorphismFunction( F, { U, f, V } -> LinearCombinationOfMorphisms( T, U,
        CoefficientsOfMorphism( f ), List( BasisOfExternalHom( DgOpposite( Range( f ) ),
            DgOpposite( Source( f ) ) ), g -> images[Position( arrows, g )] ), V ) );
    if not ForAll( vertices, X -> ApplyFunctor( F, DgOpposite( IdentityMorphism( X ) ) ) =
        IdentityMorphism( value( X ) ) ) then
        return fail;
    fi;
    for a in List( arrows, DgOpposite ) do
        if not RespectsDgStructureOnMorphism( F, a ) then
            return fail;
        fi;
        for b in Filtered( List( arrows, DgOpposite ), g -> Source( g ) = Range( a ) ) do
            if ApplyFunctor( F, PreCompose( a, b ) ) <>
                PreCompose( ApplyFunctor( F, a ), ApplyFunctor( F, b ) ) then
                return fail;
            fi;
        od;
    od;
    SetIsDgFunctor( F, true );
    return ObjectConstructor( R, F );
end );

# Coordinates in a homogeneous slice of the external basis.
BindGlobal( "_DG_YONEDA_INDICES", function ( X, Y, n )
    local B;
    B := BasisOfExternalHom( X, Y );
    return Filtered( [1..Length( B )], i -> DegreeOfHomogeneousMorphismOrFail( B[i] ) = n );
end );

BindGlobal( "_DG_YONEDA_ROWS", function ( X, A, Y, B, q, n, action )
    local V, unit, basis, indices, target, row;
    V := _dgcomplexes_PresentationRows;
    unit := CategoryOfRowsObject( V, 1 );
    basis := BasisOfExternalHom( X, A ){_DG_YONEDA_INDICES( X, A, q )};
    indices := _DG_YONEDA_INDICES( Y, B, q+n );
    target := CategoryOfRowsObject( V, Length( indices ) );
    if IsEmpty( basis ) or IsEmpty( indices ) then
        return ZeroMorphism( CategoryOfRowsObject( V, Length( basis ) ), target );
    fi;
    row := z -> LinearCombinationOfMorphisms( V, unit, CoefficientsOfMorphism( action( z ) ){indices},
        BasisOfExternalHom( unit, target ), target );
    return UniversalMorphismFromDirectSum( List( basis, row ) );
end );

BindGlobal( "_DG_YONEDA_VALUE", function ( X, A )
    local T, degrees, d;
    T := _DG_MODULE_TARGET( );
    degrees := Concatenation( [ 0 ], List( BasisOfExternalHom( X, A ), DegreeOfHomogeneousMorphismOrFail ) );
    # D(f) = d_source f - (-1)^|f| f d_target in diagrammatic order.
    d := AsZFunction( q -> _DG_YONEDA_ROWS( X, A, X, A, q, 1,
        z -> (-1)^(q+1) * DifferentialOfMorphism( z ) ) );
    return ObjectConstructor( T, DgCochainComplex( UnderlyingCategory( T ), d,
        Minimum( degrees ), Maximum( degrees ) ) );
end );

BindGlobal( "_DG_YONEDA_MAP", function ( U, V, X, A, Y, B, f, action )
    local part;
    part := function ( n )
        local g;
        g := HomogeneousComponentOfMorphism( f, n );
        return DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), n,
            AsZFunction( q -> _DG_YONEDA_ROWS( X, A, Y, B, q, n, z -> action( g, z, n, q ) ) ) );
    end;
    return TotalDgMorphism( U, List( NonZeroDegreesOfMorphism( f ), part ), V );
end );

InstallMethod( DgYonedaEmbedding, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local R, vertices, T, Y, represent;
    R := RightDgModules( C );
    vertices := SetOfObjectsOfCategory( C );
    T := _DG_MODULE_TARGET( );
    represent := function ( A )
        local F, M;
        F := CapFunctor( "Representable right DG module", DgOpposite( C ), T );
        AddObjectFunction( F, X -> _DG_YONEDA_VALUE( DgOpposite( X ), A ) );
        AddMorphismFunction( F, { U, f, V } -> _DG_YONEDA_MAP( U, V,
            DgOpposite( Source( f ) ), A, DgOpposite( Range( f ) ), A, DgOpposite( f ),
            { g, z, n, q } -> (-1)^(n*q) * PreCompose( g, z ) ) );
        SetIsDgFunctor( F, true );
        M := ObjectConstructor( R, F );
        SetDgRepresentingObject( M, A );
        return M;
    end;
    Y := CapFunctor( "Enriched Yoneda embedding", C, R );
    AddObjectFunction( Y, represent );
    AddMorphismFunction( Y, { M, f, N } -> MorphismConstructor( R, M, List( vertices, X ->
        _DG_YONEDA_MAP( DgModuleAt( M, X ), DgModuleAt( N, X ), X, Source( f ), X, Range( f ), f,
            { g, z, n, q } -> PreCompose( z, g ) ) ), N ) );
    SetIsDgFunctor( Y, true );
    return Y;
end );

InstallMethod( DgYonedaEvaluation, [ IsRightDgModuleMorphism ],
  function ( t )
    local A, H, U, target, row;
    A := DgRepresentingObject( Source( t ) );
    H := DgModuleAt( Source( t ), A );
    U := DistinguishedObjectOfHomomorphismStructure( CapCategory( H ) );
    target := ObjectDatum( H )[0];
    row := LinearCombinationOfMorphisms( _dgcomplexes_PresentationRows, ObjectDatum( U )[0],
        CoefficientsOfMorphism( IdentityMorphism( A ) ){_DG_YONEDA_INDICES( A, A, 0 )},
        BasisOfExternalHom( ObjectDatum( U )[0], target ), target );
    return PreCompose( DgHomCoordinateMorphism( U, H, 0, row ), DgComponentAt( t, A ) );
end );

InstallMethod( DgYonedaPreimage, [ IsRightDgModuleMorphism ],
  function ( t )
    local A, B, v, part;
    A := DgRepresentingObject( Source( t ) );
    B := DgRepresentingObject( Range( t ) );
    v := DgYonedaEvaluation( t );
    part := n -> LinearCombinationOfMorphisms( CapCategory( A ), A,
        CoefficientsOfMorphism( DgHomCoordinateAt( v, n ) ),
        BasisOfExternalHom( A, B ){_DG_YONEDA_INDICES( A, B, n )}, B );
    return SumOfMorphisms( CapCategory( A ), A, List( NonZeroDegreesOfMorphism( v ), part ), B );
end );

InstallMethod( DgYonedaExtension, [ IsCapCategoryObject, IsRightDgModule, IsTotalDgMorphism ],
  function ( A, M, v )
    local C, H, component;
    C := UnderlyingCategory( CapCategory( M ) );
    if not IsIdenticalObj( C, CapCategory( A ) ) or not IsIdenticalObj( CapCategory( v ), _DG_MODULE_TARGET( ) )
       or Source( v ) <> DistinguishedObjectOfHomomorphismStructure( CapCategory( v ) )
       or Range( v ) <> DgModuleAt( M, A ) then
        Error( "expected an element of M(A) from the distinguished unit" );
    fi;
    H := ApplyFunctor( DgYonedaEmbedding( C ), A );
    component := function ( X )
        local U, V, term;
        U := DgModuleAt( H, X );
        V := DgModuleAt( M, X );
        term := function ( n )
            local block;
            block := function ( q )
                local basis;
                basis := BasisOfExternalHom( X, A ){_DG_YONEDA_INDICES( X, A, q )};
                if IsEmpty( basis ) then
                    return ZeroMorphism( ObjectDatum( U )[q], ObjectDatum( V )[q+n] );
                fi;
                return UniversalMorphismFromDirectSum( List( basis, z -> (-1)^(n*q) *
                    PreCompose( DgHomCoordinateAt( v, n ),
                        HomogeneousComponentsOfMorphism( DgModuleAt( M, z ) )[q][n] ) ) );
            end;
            return DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( V ), n, AsZFunction( block ) );
        end;
        return TotalDgMorphism( U, List( NonZeroDegreesOfMorphism( v ), term ), V );
    end;
    return MorphismConstructor( H, List( SetOfObjectsOfCategory( C ), component ), M );
end );
