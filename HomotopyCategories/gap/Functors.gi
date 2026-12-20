# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Implementations
#


##
# The extension is defined for additive functors. Applying the functor
# degreewise commutes with the signed differential of the shift.
BindGlobal( "HOMOTOPY_CATEGORIES_EXTEND_FUNCTOR", function( F, category, extend )
    local K, L, G, E;
    K := category( SourceOfFunctor( F ) );
    L := category( RangeOfFunctor( F ) );
    E := extend( F );
    G := CapFunctor( Concatenation( "Extension of ( ", Name( F ), " ) to homotopy categories" ), K, L );
    AddObjectFunction( G, X -> ObjectConstructor( L, ApplyFunctor( E, UnderlyingCell( X ) ) ) );
    AddMorphismFunction( G, { S, f, T } ->
        MorphismConstructor( S, ApplyFunctor( E, UnderlyingCell( f ) ), T ) );
    SetShiftComparisonByComponents( G, { s, X, t } -> IdentityMorphism( L, s ) );
    return G;
end );

InstallMethod( ExtendFunctorToHomotopyCategoriesByCochains, [ IsCapFunctor ],
    F -> HOMOTOPY_CATEGORIES_EXTEND_FUNCTOR( F, HomotopyCategoryByCochains,
        ExtendFunctorToComplexesCategoriesByCochains ) );

InstallMethod( ExtendFunctorToHomotopyCategoriesByChains, [ IsCapFunctor ],
    F -> HOMOTOPY_CATEGORIES_EXTEND_FUNCTOR( F, HomotopyCategoryByChains,
        ExtendFunctorToComplexesCategoriesByChains ) );

InstallMethodWithCache( StalkFunctor, [ IsHomotopyCategory, IsInt ],
    { K, i } -> COMPLEXES_STALK_FUNCTOR( K, DefiningCategory( K ), i ) );

InstallMethodWithCache( StalkEquivalence, [ IsHomotopyCategory, IsInt ],
  function( K, i )
    local full;
    full := FullSubcategoryByObjectMembershipFunction( K,
        { cat, X } -> LowerBound( X ) >= i and UpperBound( X ) <= i
        : name_of_full_subcategory := Concatenation( "Stalks in degree ", String( i ) ) );
    return RestrictFunctorToFullSubcategoryOfRange( StalkFunctor( K, i ), full );
end );

InstallMethodWithCache( InverseStalkEquivalence, [ IsHomotopyCategory, IsInt ],
  function( K, i )
    local F;
    F := CapFunctor( "Evaluation on stalks", RangeOfFunctor( StalkEquivalence( K, i ) ), DefiningCategory( K ) );
    AddObjectFunction( F, X -> UnderlyingCell( X )[i] );
    AddMorphismFunction( F, { S, f, T } -> UnderlyingCell( f )[i] );
    return F;
end );

InstallMethod( EquivalenceToCochainCategory, [ IsHomotopyCategoryByChains ], COMPLEXES_DEGREE_REVERSAL );

InstallMethod( ProjectiveResolutionFunctor, [ IsCapCategory ],
  function( A )
    local K;
    K := HomotopyCategoryByCochains( A );
    return PreCompose( StalkFunctor( K, 0 ), LocalizationFunctorByProjectiveObjects( K ) );
end );

InstallMethod( InjectiveResolutionFunctor, [ IsCapCategory ],
  function( A )
    local K;
    K := HomotopyCategoryByCochains( A );
    return PreCompose( StalkFunctor( K, 0 ), LocalizationFunctorByInjectiveObjects( K ) );
end );

# The resolution algorithms act on cochains. Transport chains through
# the existing reinterpretation rather than changing signs a second time.
BindGlobal( "HOMOTOPY_CATEGORIES_RESOLUTION", function( K, subcategory, resolve, compare, name )
    local A, L, F, source;
    source := K;
    if IsHomotopyCategoryByChains( K ) then
        K := ModelingCategory( K );
    fi;
    A := subcategory( DefiningCategory( K ) );
    L := HomotopyCategoryByCochains( A );
    F := CapFunctor( name, K, L );
    AddObjectFunction( F, function( X )
        local R;
        R := resolve( UnderlyingCell( X ), true );
        return CreateComplex( L, [ AsZFunction( i -> AsSubcategoryCell( A, R[i] ) ),
            AsZFunction( i -> AsSubcategoryCell( A, R^i ) ), LowerBound( R ), UpperBound( R ) ] );
    end );
    AddMorphismFunction( F, function( S, f, T )
        local g;
        g := compare( UnderlyingCell( f ), true );
        return CreateComplexMorphism( L, S, AsZFunction( i -> AsSubcategoryCell( A, g[i] ) ), T );
    end );
    if IsHomotopyCategoryByChains( source ) then
        return PreCompose( PreCompose( EquivalenceToCochainCategory( source ), F ),
            ReinterpretationFunctor( HomotopyCategoryByChains( A ) ) );
    fi;
    return F;
end );

InstallMethod( LocalizationFunctorByProjectiveObjects, [ IsHomotopyCategory ],
    K -> HOMOTOPY_CATEGORIES_RESOLUTION( K, FullSubcategoryOfProjectiveObjects,
        ProjectiveResolution, MorphismBetweenProjectiveResolutions, "Localization functor via projective objects" ) );

InstallMethod( LocalizationFunctorByInjectiveObjects, [ IsHomotopyCategory ],
    K -> HOMOTOPY_CATEGORIES_RESOLUTION( K, FullSubcategoryOfInjectiveObjects,
        InjectiveResolution, MorphismBetweenInjectiveResolutions, "Localization functor via injective objects" ) );

InstallMethodWithCache( HomologyFunctor, [ IsHomotopyCategoryByChains, IsInt ],
    { C, i } -> COMPLEXES_HOMOLOGY_FUNCTOR( C, DefiningCategory( C ), i, HomologyAt, HomologyFunctorialAt ) );

InstallMethodWithCache( CohomologyFunctor, [ IsHomotopyCategoryByCochains, IsInt ],
    { C, i } -> COMPLEXES_HOMOLOGY_FUNCTOR( C, DefiningCategory( C ), i, CohomologyAt, CohomologyFunctorialAt ) );

BindGlobal( "HOMOTOPY_CATEGORIES_EXTEND_BIADDITIVE_FUNCTOR", function( F, category, extension )
    local E, P, K, G;
    if not IsBoundGlobal( extension ) then
        Error( "load Bicomplexes to totalize a biadditive functor" );
    fi;
    E := ValueGlobal( extension )( F );
    P := SourceOfFunctor( E );
    K := category( RangeOfFunctor( F ) );
    G := CapFunctor( "Totalization on homotopy classes",
        ProductCategory( List( Components( SourceOfFunctor( F ) ), category ) ), K );
    AddObjectFunction( G, pair -> ObjectConstructor( K, ApplyFunctor( E,
        ProductCategoryObject( P, List( Components( pair ), UnderlyingCell ) ) ) ) );
    AddMorphismFunction( G, { S, pair, T } -> MorphismConstructor( S, ApplyFunctor( E,
        ProductCategoryMorphism( P, List( Components( pair ), UnderlyingCell ) ) ), T ) );
    return G;
end );

InstallMethod( ExtendBiadditiveFunctorToHomotopyCategoriesByCochains, [ IsCapFunctor ],
    F -> HOMOTOPY_CATEGORIES_EXTEND_BIADDITIVE_FUNCTOR( F, HomotopyCategoryByCochains,
        "ExtendBiadditiveFunctorToComplexesByCochains" ) );

InstallMethod( ExtendBiadditiveFunctorToHomotopyCategoriesByChains, [ IsCapFunctor ],
    F -> HOMOTOPY_CATEGORIES_EXTEND_BIADDITIVE_FUNCTOR( F, HomotopyCategoryByChains,
        "ExtendBiadditiveFunctorToComplexesByChains" ) );
