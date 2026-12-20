# SPDX-License-Identifier: GPL-2.0-or-later

# A successful certificate is a quasi-isomorphism from a bounded
# projective complex. Never cache failure at a particular depth.
BindGlobal( "DERIVED_PROJECTIVE_CERTIFICATE", function( X, depth )
    local K, C, l, u, q;
    K := CapCategory( X );
    C := DefiningCategory( K );
    l := LowerBound( X );
    u := UpperBound( X );
    if l > u then
        return IdentityMorphism( X );
    fi;
    if not IsInt( l ) or not IsInt( u ) then
        return fail;
    fi;
    if ForAll( [ l .. u ], i -> IsProjective( C, X[i] ) ) then
        return IdentityMorphism( X );
    fi;
    q := DERIVED_FINITE_AUGMENTATION( X, l - depth );
    if IsProjective( C, Source( q )[l-depth] ) then
        return q;
    fi;
    return fail;
end );

BindGlobal( "DERIVED_CERTIFY_PERFECT", function( X, depth )
    local q;
    if HasPerfectAugmentation( X ) then
        return true;
    fi;
    q := DERIVED_PROJECTIVE_CERTIFICATE( UnderlyingCell( X ), depth );
    if IsIdenticalObj( q, fail ) then
        return false;
    fi;
    SetPerfectAugmentation( X, q );
    return true;
end );

InstallMethod( PerfectAugmentation, [ IsDerivedCategoryObject ], function( X )
    local q, P;
    P := PerfectDerivedCategory( DefiningCategory( CapCategory( X ) ) );
    q := DERIVED_PROJECTIVE_CERTIFICATE( UnderlyingCell( X ), P!.perfectDepth );
    if IsIdenticalObj( q, fail ) then
        Error( "certify the object with PerfectObjectOrFail first" );
    fi;
    return q;
end );

InstallMethod( PerfectObjectOrFail, [ IsDerivedCategoryByCochainsObject, IsPosInt ],
  function( X, depth )
    local P;
    P := PerfectDerivedCategory( DefiningCategory( CapCategory( X ) ) );
    if DERIVED_CERTIFY_PERFECT( X, depth ) then
        # Sums and shifts built by the full-subcategory constructor can
        # require the same cutoff as their inputs.
        P!.perfectDepth := Maximum( P!.perfectDepth, depth );
        return AsSubcategoryCell( P, X );
    fi;
    return fail;
end );

InstallMethod( PerfectDerivedCategory, [ IsCapCategory ], function( C )
    local D, K, P, ops, lift, F, closed;
    D := DerivedCategoryByCochains( C );
    K := UnderlyingCategory( D );
    if not D!.is_computable or not CanCompute( C, "IsProjective" ) or not CanCompute( K, "Lift" ) then
        Error( "computable projective approximations and lifts required" );
    fi;
    ops := Difference( RecNames( TRIANGULATED_CATEGORIES_METHOD_NAME_RECORD ),
        [ "AuslanderReitenTriangleEndingInOrFail", "AuslanderReitenTriangleStartingInOrFail",
          "MorphismBetweenStandardConeObjectsWithGivenObjects", "StandardConeObject" ] );
    P := FullSubcategoryByObjectMembershipFunction( D,
        { cat, X } -> DERIVED_CERTIFY_PERFECT( X, P!.perfectDepth )
        : name_of_full_subcategory := Concatenation( "Perfect complexes over ", Name( C ) ),
          is_additive := true, additional_operations_to_install := ops, FinalizeCategory := false );
    P!.perfectDepth := 1;
    SetIsTriangulatedCategory( P, true );
    if HasIsKrullSchmidtCategory( D ) and IsKrullSchmidtCategory( D ) then
        SetIsKrullSchmidtCategory( P, true );
    fi;
    if HasIsHomFiniteLinearCategory( D ) and IsHomFiniteLinearCategory( D ) then
        SetIsHomFiniteLinearCategory( P, true );
    fi;
    # A projective cone starts no lower than min(l_X - 1,l_Y).
    AddStandardConeObject( P, function( cat, f )
        local g, Z, l;
        g := UnderlyingCell( f );
        Z := StandardConeObject( D, g );
        l := Minimum( LowerBound( Source( PerfectAugmentation( Source( g ) ) ) ) - 1,
                      LowerBound( Source( PerfectAugmentation( Range( g ) ) ) ) );
        if LowerBound( UnderlyingCell( Z ) ) = infinity or l = infinity then
            return PerfectObjectOrFail( Z, 1 );
        fi;
        return PerfectObjectOrFail( Z, Maximum( 1, LowerBound( UnderlyingCell( Z ) ) - l + 1 ) );
    end );
    AddMorphismBetweenStandardConeObjectsWithGivenObjects( P, { cat, S, square, T } ->
        AsSubcategoryCell( S, MorphismBetweenStandardConeObjectsWithGivenObjects( D,
            UnderlyingCell( S ), List( square, UnderlyingCell ), UnderlyingCell( T ) ), T ) );
    lift := function( op, a )
        local result;
        result := op( D, UnderlyingCell( a ) );
        if IsIdenticalObj( result, fail ) then
            return fail;
        fi;
        return List( result, f -> AsSubcategoryCell( P, f ) );
    end;
    if CanCompute( D, "IdempotentSplitting" ) then
        AddIdempotentSplitting( P, { cat, e } -> lift( IdempotentSplitting, e ) );
    elif CanCompute( D, "IdempotentSplittingOrFail" ) then
        AddIdempotentSplittingOrFail( P, { cat, e } -> lift( IdempotentSplittingOrFail, e ) );
    fi;
    if CanCompute( D, "AuslanderReitenTriangleEndingInOrFail" ) then
        closed := ( HasIsCategoryWithRightSerreDuality( D ) and IsCategoryWithRightSerreDuality( D ) )
            or ForAll( CallFuncList( ValueGlobal( "SimpleObjects" ), [ C ] ), x -> IsInjective( C, Source( EpimorphismFromProjectiveCoverObject( C, x ) ) ) );
        if closed then
            AddAuslanderReitenTriangleEndingInOrFail( P, { cat, X } -> lift( AuslanderReitenTriangleEndingInOrFail, X ) );
            AddAuslanderReitenTriangleStartingInOrFail( P, { cat, X } -> lift( AuslanderReitenTriangleStartingInOrFail, X ) );
            SetIsCategoryWithRightSerreDuality( P, true );
            SetIsCategoryWithLeftSerreDuality( P, true );
        fi;
    fi;
    Finalize( P );
    F := InclusionFunctor( P );
    SetShiftComparisonByComponents( F, { s, X, t } -> IdentityMorphism( s ) );
    return P;
end );

InstallMethod( PerfectDerivedEquivalence, [ IsCapCategory ], function( C )
    local P, A, F, K;
    P := PerfectDerivedCategory( C );
    A := FullSubcategoryOfProjectiveObjects( C : is_additive := true );
    if not ( HasIsAdditiveCategory( A ) and IsAdditiveCategory( A ) ) then
        A := FullSubcategoryByObjectMembershipFunction( C, IsProjective : is_additive := true );
    fi;
    K := UnderlyingCategory( AmbientCategory( P ) );
    F := PreCompose( ExtendFunctorToHomotopyCategoriesByCochains( InclusionFunctor( A ) ), LocalizationFunctor( K ) );
    F := RestrictFunctorToFullSubcategoryOfRange( F, P );
    SetShiftComparisonByComponents( F, { s, X, t } -> IdentityMorphism( s ) );
    return F;
end );

InstallMethod( InversePerfectDerivedEquivalence, [ IsCapCategory ], function( C )
    local F, G, P, H, A, q, wrap;
    F := PerfectDerivedEquivalence( C );
    P := RangeOfFunctor( F );
    H := SourceOfFunctor( F );
    A := DefiningCategory( H );
    q := X -> PerfectAugmentation( UnderlyingCell( X ) );
    wrap := { S, f, T } -> CreateComplexMorphism( H, S, AsZFunction( i -> AsSubcategoryCell( A, f[i] ) ), T );
    G := CapFunctor( "Bounded projective representative", P, H );
    AddObjectFunction( G, function( X )
        local R;
        R := Source( q( X ) );
        return CreateComplex( H, [ AsZFunction( i -> AsSubcategoryCell( A, R[i] ) ),
            AsZFunction( i -> AsSubcategoryCell( A, R^i ) ), LowerBound( R ), UpperBound( R ) ] );
    end );
    AddMorphismFunction( G, { S, f, T } -> wrap( S,
        Lift( DERIVED_CATEGORIES_ROOF_MAP( UnderlyingCell( f ), q( Source( f ) ) ), q( Range( f ) ) ), T ) );
    SetShiftComparisonByComponents( G, { S, X, T } -> wrap( S,
        Lift( q( ShiftOfObject( X ) ), ShiftOfMorphism( q( X ) ) ), T ) );
    return G;
end );

InstallMethod( UnitOfPerfectDerivedEquivalence, [ IsCapCategory ], function( C )
    local F, G, eta;
    F := PerfectDerivedEquivalence( C );
    G := InversePerfectDerivedEquivalence( C );
    eta := NaturalTransformation( "Projective unit", IdentityFunctor( SourceOfFunctor( F ) ), PreCompose( F, G ) );
    AddNaturalTransformationFunction( eta, { S, X, T } -> IdentityMorphism( S ) );
    SetIsIsomorphism( eta, true );
    return eta;
end );

InstallMethod( CounitOfPerfectDerivedEquivalence, [ IsCapCategory ], function( C )
    local F, G, eps, L;
    F := PerfectDerivedEquivalence( C );
    G := InversePerfectDerivedEquivalence( C );
    L := LocalizationFunctor( UnderlyingCategory( DerivedCategoryByCochains( C ) ) );
    eps := NaturalTransformation( "Projective augmentation", PreCompose( G, F ), IdentityFunctor( RangeOfFunctor( F ) ) );
    AddNaturalTransformationFunction( eps, { S, X, T } ->
        AsSubcategoryCell( S, ApplyFunctor( L, PerfectAugmentation( UnderlyingCell( X ) ) ), T ) );
    SetIsIsomorphism( eps, true );
    return eps;
end );

InstallMethod( MinimalProjectiveRepresentativeOrFail, [ IsDerivedCategoryByCochainsObject, IsPosInt ],
  function( X, depth )
    if not DERIVED_CERTIFY_PERFECT( X, depth ) then
        return fail;
    fi;
    return MinimalComplexOrFail( Source( PerfectAugmentation( X ) ) );
end );
