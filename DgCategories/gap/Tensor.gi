# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgTensorProduct, [ IsCapCategoryObject, IsCapCategoryObject ],
    { X, Y } -> ObjectConstructor( DgTensorProduct( CapCategory( X ), CapCategory( Y ) ), Pair( X, Y ) ) );

InstallMethod( DgTensorProduct, [ IsCapCategoryMorphism, IsCapCategoryMorphism ],
  function ( f, g )
    local X, Y, a, b;
    X := DgTensorProduct( Source( f ), Source( g ) );
    Y := DgTensorProduct( Range( f ), Range( g ) );
    a := CoefficientsOfMorphism( f );
    b := CoefficientsOfMorphism( g );
    return MorphismConstructor( X, Concatenation( List( a, r -> List( b, s -> r * s ) ) ), Y );
end );

# Decode only the nonzero coordinates without materializing a Cartesian
# product of the bases. The right index varies fastest.
BindGlobal( "_DG_TENSOR_TERMS", function ( f )
    local s, t, left, right, c, indices;
    s := ObjectDatum( Source( f ) );
    t := ObjectDatum( Range( f ) );
    left := BasisOfExternalHom( s[1], t[1] );
    right := BasisOfExternalHom( s[2], t[2] );
    c := MorphismDatum( f );
    indices := Filtered( [ 1 .. Length( c ) ], i -> not IsZero( c[i] ) );
    return List( indices, i -> Triple( c[i], left[1 + QuoInt( i-1, Length( right ) )],
        right[1 + ( ( i-1 ) mod Length( right ) )] ) );
end );

BindGlobal( "_DG_TENSOR_EXTEND", function ( X, Y, f, action )
    local terms;
    terms := _DG_TENSOR_TERMS( f );
    return LinearCombinationOfMorphisms( CapCategory( X ), X, List( terms, t -> t[1] ),
        List( terms, t -> action( t[2], t[3] ) ), Y );
end );

# Crossing f past g contributes the sign (-1)^(|f||g|).
BindGlobal( "_DG_TENSOR_CROSS", function ( X, Y, f, g, action )
    local term;
    term := function ( n )
        local p;
        p := HomogeneousComponentOfMorphism( f, n );
        if IsOddInt( n ) then
            return action( p, GradingInvolution( g ) );
        fi;
        return action( p, g );
    end;
    return SumOfMorphisms( CapCategory( X ), X, List( NonZeroDegreesOfMorphism( f ), term ), Y );
end );

BindGlobal( "_DG_TENSOR_COMPOSE", function ( T, a, b )
    local X, Y, product, pairs;
    X := Source( a );
    Y := Range( b );
    product := function ( pair )
        local f, g;
        f := pair[1];
        g := pair[2];
        return _DG_TENSOR_CROSS( X, Y, f[3], g[2], { p, q } ->
            DgTensorProduct( PreCompose( f[2], q ), PreCompose( p, g[3] ) ) );
    end;
    pairs := Cartesian( _DG_TENSOR_TERMS( a ), _DG_TENSOR_TERMS( b ) );
    return LinearCombinationOfMorphisms( T, X, List( pairs, p -> p[1][1] * p[2][1] ),
        List( pairs, product ), Y );
end );

InstallMethodWithCache( DgTensorProduct, [ IsCapCategory, IsCapCategory ],
  function ( A, B )
    local T, R, factors, rank, one, zero, hull;
    factors := [ A, B ];
    if not ForAll( factors, C -> HasIsDgCategory( C ) and IsDgCategory( C ) and
        HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C ) and
        IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C ) and
        CanCompute( C, "BasisOfExternalHom" ) and CanCompute( C, "CoefficientsOfMorphism" ) ) then
        Error( "expected DG categories with computable finite free external Homs" );
    fi;
    R := CommutativeSemiringOfLinearCategory( A );
    if not IsIdenticalObj( R, CommutativeSemiringOfLinearCategory( B ) ) then
        Error( "the DG tensor factors must use the same coefficient ring" );
    fi;
    T := CreateCapCategory( Concatenation( "DgTensorProduct( ", Name( A ), ", ", Name( B ), " )" ),
        IsDgTensorProductCategory, IsDgTensorObject, IsDgTensorMorphism, IsCapCategoryTwoCell );
    SetDgTensorFactors( T, factors );
    SetIsDgCategory( T, true );
    SetCommutativeSemiringOfLinearCategory( T, R );
    SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( T, true );
    if ForAll( factors, C -> HasIsHomFiniteLinearCategory( C ) and IsHomFiniteLinearCategory( C ) ) then
        SetIsHomFiniteLinearCategory( T, true );
    fi;
    AddObjectConstructor( T, function ( T, pair )
        if Length( pair ) <> 2 or not ForAll( [ 1, 2 ], i -> IsCapCategoryObject( pair[i] )
            and IsIdenticalObj( CapCategory( pair[i] ), factors[i] ) ) then
            Error( "expected a pair of objects in factor order" );
        fi;
        return CreateCapCategoryObjectWithAttributes( T, DgTensorFactors, Immutable( pair ) );
    end );
    AddObjectDatum( T, { T, X } -> DgTensorFactors( X ) );
    AddIsEqualForObjects( T, { T, X, Y } -> ObjectDatum( X ) = ObjectDatum( Y ) );
    if ForAll( factors, C -> CanCompute( C, "IsWellDefinedForObjects" ) ) then
        AddIsWellDefinedForObjects( T, { T, X } -> ForAll( ObjectDatum( X ), IsWellDefinedForObjects ) );
    fi;
    if ForAll( factors, C -> CanCompute( C, "SetOfObjectsOfCategory" ) ) then
        SetIsObjectFiniteCategory( T, true );
        AddSetOfObjectsOfCategory( T, T -> List( Cartesian( SetOfObjectsOfCategory( A ), SetOfObjectsOfCategory( B ) ),
            pair -> ObjectConstructor( T, pair ) ) );
    fi;

    rank := { X, Y } -> Product( [ 1, 2 ],
        i -> Length( BasisOfExternalHom( ObjectDatum( X )[i], ObjectDatum( Y )[i] ) ) );
    one := One( R );
    zero := Zero( R );
    AddMorphismConstructor( T, function ( T, X, v, Y )
        if not IsDenseList( v ) or Length( v ) <> rank( X, Y ) or not ForAll( v, r -> r in R ) then
            Error( "expected one scalar per tensor basis pair" );
        fi;
        return CreateCapCategoryMorphismWithAttributes( T, X, Y, DgTensorCoordinates, Immutable( v ) );
    end );
    AddMorphismDatum( T, { T, f } -> DgTensorCoordinates( f ) );
    AddIsWellDefinedForMorphisms( T, { T, f } -> Length( MorphismDatum( f ) ) = rank( Source( f ), Range( f ) ) );
    AddIsEqualForMorphisms( T, { T, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddIsCongruentForMorphisms( T, { T, f, g } -> MorphismDatum( f ) = MorphismDatum( g ) );
    AddCoefficientsOfMorphism( T, { T, f } -> MorphismDatum( f ) );
    AddBasisOfExternalHom( T, function ( T, X, Y )
        local indices, entry;
        indices := [ 1 .. rank( X, Y ) ];
        entry := function ( i, j )
            if i = j then
                return one;
            fi;
            return zero;
        end;
        return List( indices, i -> MorphismConstructor( T, X, List( indices, j -> entry( i, j ) ), Y ) );
    end );
    AddZeroMorphism( T, { T, X, Y } -> MorphismConstructor( T, X, ListWithIdenticalEntries( rank( X, Y ), zero ), Y ) );
    AddIsZeroForMorphisms( T, { T, f } -> ForAll( MorphismDatum( f ), IsZero ) );
    AddAdditionForMorphisms( T, { T, f, g } -> MorphismConstructor( T, Source( f ),
        ListN( MorphismDatum( f ), MorphismDatum( g ), \+ ), Range( f ) ) );
    AddAdditiveInverseForMorphisms( T, { T, f } -> MorphismConstructor( T, Source( f ),
        List( MorphismDatum( f ), AdditiveInverse ), Range( f ) ) );
    AddMultiplyWithElementOfCommutativeSemiringForMorphisms( T, { T, r, f } ->
        MorphismConstructor( T, Source( f ), List( MorphismDatum( f ), s -> r * s ), Range( f ) ) );
    AddIdentityMorphism( T, { T, X } -> DgTensorProduct( IdentityMorphism( ObjectDatum( X )[1] ),
        IdentityMorphism( ObjectDatum( X )[2] ) ) );
    AddPreCompose( T, _DG_TENSOR_COMPOSE );
    hull := t -> Set( Cartesian( DegreeHullOfMorphism( t[2] ), DegreeHullOfMorphism( t[3] ) ), Sum );
    AddDegreeHullOfMorphism( T, { T, f } -> Set( Concatenation( List( _DG_TENSOR_TERMS( f ), hull ) ) ) );
    AddHomogeneousComponentOfMorphism( T, { T, f, n } ->
        _DG_TENSOR_EXTEND( Source( f ), Range( f ), f, { a, b } ->
            SumOfMorphisms( T, Source( f ), List( DegreeHullOfMorphism( a ), p ->
                DgTensorProduct( HomogeneousComponentOfMorphism( a, p ),
                    HomogeneousComponentOfMorphism( b, n-p ) ) ), Range( f ) ) ) );
    AddDifferentialOfMorphism( T, { T, f } ->
        _DG_TENSOR_EXTEND( Source( f ), Range( f ), f, { a, b } ->
            DgTensorProduct( DifferentialOfMorphism( a ), b ) +
            DgTensorProduct( GradingInvolution( a ), DifferentialOfMorphism( b ) ) ) );
    Finalize( T );
    return T;
end );

InstallMethod( DgTensorSwap, [ IsDgTensorProductCategory ],
  function ( T )
    local factors, F;
    factors := DgTensorFactors( T );
    F := CapFunctor( "Koszul symmetry", T, DgTensorProduct( factors[2], factors[1] ) );
    AddObjectFunction( F, X -> DgTensorProduct( ObjectDatum( X )[2], ObjectDatum( X )[1] ) );
    AddMorphismFunction( F, { X, f, Y } -> _DG_TENSOR_EXTEND( X, Y, f, { a, b } ->
        _DG_TENSOR_CROSS( X, Y, a, b, { p, q } -> DgTensorProduct( q, p ) ) ) );
    SetIsDgFunctor( F, true );
    return F;
end );

InstallMethod( DgEnvelopingCategory, [ IsCapCategory and IsDgCategory ],
    C -> DgTensorProduct( DgOpposite( C ), C ) );
