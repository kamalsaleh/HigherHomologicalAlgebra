# SPDX-License-Identifier: GPL-2.0-or-later

# If sum v_i u_i = 1_X, naturality forces the value at X. Conversely,
# intertwining all endomorphisms of A implies naturality for every f:X->Y
# by applying it to u_j^Y f v_i^X. This also proves choice independence.
BindGlobal( "TRIANGULATED_CATEGORIES_EXTEND_COMPONENT", function ( F, G, A, a, X )
    local pairs;
    if IsIdenticalObj( A, X ) then
        return a;
    fi;
    pairs := IdentityFactorizationThroughObjectOrFail( X, A );
    if pairs = fail then
        Error( "the object is outside the additive closure of the supplied generator" );
    elif IsEmpty( pairs ) then
        return ZeroMorphism( ApplyFunctor( F, X ), ApplyFunctor( G, X ) );
    fi;
    return Sum( List( pairs, pair -> PreCompose( ApplyFunctor( F, pair[1] ),
        PreCompose( a, ApplyFunctor( G, pair[2] ) ) ) ) );
end );

# Try individual basis vectors first. If an isomorphism exists, the map
# End(U) -> Hom(U,V), b -> a b, has a nonzero determinant polynomial of
# degree d = dim End(U). A grid of d+1 distinct scalars detects it.
BindGlobal( "TRIANGULATED_CATEGORIES_FIND_UNIT", function ( U, V, basis )
    local a, d, one, grid, scalars, field;
    if IsEmpty( basis ) then
        return fail;
    fi;
    a := First( basis, IsIsomorphism );
    if a <> fail or Length( basis ) = 1 then
        return a;
    fi;
    d := Length( BasisOfExternalHom( U, U ) );
    one := One( CoefficientsOfMorphism( IdentityMorphism( U ) )[1] );
    grid := Set( List( [ 0 .. d ], i -> i * one ) );
    if Length( grid ) <= d then
        field := CommutativeSemiringOfLinearCategory( CapCategory( U ) );
        if not ( IsField( field ) and IsFinite( field ) ) then
            Error( "the determinant test needs more scalars or an enumerable finite field" );
        fi;
        grid := AsList( field );
    fi;
    for scalars in IteratorOfCartesianProduct( List( basis, b -> grid ) ) do
        a := LinearCombinationOfMorphisms( U, scalars, basis, V );
        if IsIsomorphism( a ) then
            return a;
        fi;
    od;
    return fail;
end );

BindGlobal( "TRIANGULATED_CATEGORIES_NATURAL_ISO", function ( F, G, A, extra )
    local C, U, V, basis, endos, equations, rows, a, b, eta, inv;
    C := CapCategory( A );
    if not ForAll( [ Source( F ), Range( F ), Source( G ), Range( G ) ],
                   D -> IsIdenticalObj( AsCapCategory( D ), C ) ) then
        Error( "expected two endofunctors of the generator's category" );
    fi;
    U := ApplyFunctor( F, A );
    V := ApplyFunctor( G, A );
    basis := BasisOfExternalHom( U, V );
    if Length( basis ) <> Length( BasisOfExternalHom( U, U ) ) or
       Length( basis ) <> Length( BasisOfExternalHom( V, V ) ) then
        return fail;
    fi;
    if IsEmpty( basis ) then
        if not ( IsZeroForObjects( U ) and IsZeroForObjects( V ) ) then
            return fail;
        fi;
        a := ZeroMorphism( U, V );
    else
        endos := BasisOfExternalHom( A, A );
        equations := h -> Concatenation( Concatenation( List( endos, f ->
            CoefficientsOfMorphism( PreCompose( ApplyFunctor( F, f ), h )
                - PreCompose( h, ApplyFunctor( G, f ) ) ) ) ), extra( h ) );
        rows := List( basis, equations );
        a := TRIANGULATED_CATEGORIES_FIND_UNIT( U, V, List( NullspaceMat( rows ),
            v -> LinearCombinationOfMorphisms( U, v, basis, V ) ) );
        if a = fail then
            return fail;
        fi;
    fi;
    b := InverseForMorphisms( a );
    if not IsCongruentForMorphisms( PreCompose( a, b ), IdentityMorphism( U ) )
       or not IsCongruentForMorphisms( PreCompose( b, a ), IdentityMorphism( V ) ) then
        Error( "invalid inverse on the additive generator" );
    fi;
    eta := NaturalTransformation( "Generator comparison", F, G );
    inv := NaturalTransformation( "Inverse generator comparison", G, F );
    AddNaturalTransformationFunction( eta, { s, X, t } ->
        TRIANGULATED_CATEGORIES_EXTEND_COMPONENT( F, G, A, a, X ) );
    AddNaturalTransformationFunction( inv, { s, X, t } ->
        TRIANGULATED_CATEGORIES_EXTEND_COMPONENT( G, F, A, b, X ) );
    return [ eta, inv ];
end );

##
InstallMethod( NaturalIsomorphismOnAdditiveGeneratorOrFail,
    [ IsCapFunctor, IsCapFunctor, IsCapCategoryObject ],
    { F, G, A } -> TRIANGULATED_CATEGORIES_NATURAL_ISO( F, G, A, h -> [ ] ) );

BindGlobal( "TRIANGULATED_CATEGORIES_SERRE_POWERS", function ( A, p, q )
    local C, power, T;
    C := CapCategory( A );
    power := function ( F, n )
        local H, i;
        if n = 0 then
            return IdentityFunctor( C );
        fi;
        H := F;
        for i in [ 2 .. n ] do
            H := PreCompose( H, F );
        od;
        return H;
    end;
    if q < 0 then
        T := InverseShiftFunctor( C );
    else
        T := ShiftFunctor( C );
    fi;
    return [ power( RightSerreFunctor( C ), p ), power( T, AbsInt( q ) ) ];
end );

##
InstallMethod( SerrePowerIsomorphismOrFail, [ IsCapCategoryObject, IsPosInt, IsInt ],
  function ( A, p, q )
    local powers;
    powers := TRIANGULATED_CATEGORIES_SERRE_POWERS( A, p, q );
    return NaturalIsomorphismOnAdditiveGeneratorOrFail( powers[1], powers[2], A );
end );

# For H^n the commutation is obtained by composing H(c_{n-1}) with
# c_{H^{n-1} X}. Start at the identity comparison of the zeroth power.
BindGlobal( "TRIANGULATED_CATEGORIES_POWER_COMPARISON", function ( H, n, c, X )
    local a, Y, i;
    a := IdentityMorphism( ShiftOfObject( X ) );
    Y := X;
    for i in [ 1 .. n ] do
        a := PreCompose( ApplyFunctor( H, a ), c( Y ) );
        Y := ApplyFunctor( H, Y );
    od;
    return a;
end );

##
InstallMethod( ExactSerrePowerIsomorphismOrFail, [ IsCapCategoryObject, IsPosInt, IsInt ],
  function ( A, p, q )
    local C, powers, F, G, T, cF, cG, shifted, extra, pair;
    C := CapCategory( A );
    powers := TRIANGULATED_CATEGORIES_SERRE_POWERS( A, p, q );
    F := powers[1];
    G := powers[2];
    T := ShiftFunctor( C );
    shifted := ApplyFunctor( T, A );
    if IdentityFactorizationThroughObjectOrFail( shifted, A ) = fail then
        Error( "the suspension of A must belong to add(A)" );
    fi;
    cF := TRIANGULATED_CATEGORIES_POWER_COMPARISON( RightSerreFunctor( C ), p,
        RightSerreShiftComparison( C ), A );
    if q < 0 then
        cG := TRIANGULATED_CATEGORIES_POWER_COMPARISON( InverseShiftFunctor( C ), -q,
            X -> -PreCompose( CounitOfShiftAdjunction( C )( X ), UnitOfShiftAdjunction( C )( X ) ), A );
    else
        cG := IdentityMorphism( ShiftOfObject( ApplyFunctor( G, A ) ) );
        if q mod 2 = 1 then
            cG := -cG;
        fi;
    fi;

    # Both sides of the square are natural, so equality on A suffices.
    # Impose this equation during the solve, before choosing a unit.
    extra := a -> CoefficientsOfMorphism(
        PreCompose( cF, ApplyFunctor( T, a ) ) -
        PreCompose( TRIANGULATED_CATEGORIES_EXTEND_COMPONENT( F, G, A, a, shifted ), cG ) );
    pair := TRIANGULATED_CATEGORIES_NATURAL_ISO( F, G, A, extra );
    if pair <> fail and not ForAll( extra( pair[1]( A ) ), IsZero ) then
        Error( "invalid suspension comparison" );
    fi;
    return pair;
end );
