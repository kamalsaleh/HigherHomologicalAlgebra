# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Implementations
#
InstallMethod( LocalizationFunctor,
              [ IsHomotopyCategory ],
  function( homotopy_cat )
    local cat, derived_cat, name, L;
    
    cat := DefiningCategory( homotopy_cat );
    
    derived_cat := DerivedCategoryByCochains( cat );
    
    name := "Localization functor from homotopy category into derived category";
    
    L := CapFunctor( name, homotopy_cat, derived_cat );
    
    AddObjectFunction( L, C -> ObjectConstructor( derived_cat, C ) );
    
    AddMorphismFunction( L, { S, alpha, R } -> MorphismConstructor( S, [ IdentityMorphism( homotopy_cat, Source( alpha ) ), alpha ], R ) );
    
    return L;
    
end );

##
InstallMethod( UniversalFunctorFromDerivedCategory,
          [ IsCapFunctor ],
  
  function( F )
    local homotopy_cat, localization_cat, cat, derived_cat, name, U;
    
    homotopy_cat := SourceOfFunctor( F );
    
    localization_cat := RangeOfFunctor( F );
    
    if not IsHomotopyCategory( homotopy_cat ) then
      
      Error( "the argument must be a functor from a homotopy category of an abelian category!\n" );
      
    fi;
    
    cat := DefiningCategory( homotopy_cat );
    
    derived_cat := DerivedCategoryByCochains( cat );
    
    name := "Universal functor from derived category";
    
    U := CapFunctor( name, derived_cat, localization_cat );
    
    AddObjectFunction( U,
      function ( C )
        
        return ApplyFunctor( F, UnderlyingCell( C ) );
        
    end );
    
    AddMorphismFunction( U,
      function ( S, alpha, R )
        local pair;
        
        pair := DefiningPairOfMorphisms( alpha );
        
        return PreCompose( localization_cat, InverseForMorphisms( localization_cat, ApplyFunctor( F, pair[1] ) ), ApplyFunctor( F, pair[2] ) );
        
    end );
    
    return U;
    
end );


InstallMethodWithCache( CohomologyFunctor, [ IsDerivedCategoryByCochains, IsInt ],
    { C, i } -> UniversalFunctorFromDerivedCategory( CohomologyFunctor( UnderlyingCategory( C ), i ) ) );

InstallMethodWithCache( StalkFunctor, [ IsDerivedCategoryByCochains, IsInt ],
  function( D, i )
    local K;
    K := UnderlyingCategory( D );
    return PreCompose( StalkFunctor( K, i ), LocalizationFunctor( K ) );
end );

# A functor on homotopy categories preserving quasi-isomorphisms acts
# directly on both legs. This avoids computing inverses of denominators.
BindGlobal( "DERIVED_CATEGORIES_DESCEND", function( G )
    local D, E, H;
    D := DerivedCategoryByCochains( DefiningCategory( SourceOfFunctor( G ) ) );
    E := DerivedCategoryByCochains( DefiningCategory( RangeOfFunctor( G ) ) );
    H := CapFunctor( Name( G ), D, E );
    AddObjectFunction( H, X -> ObjectConstructor( E, ApplyFunctor( G, UnderlyingCell( X ) ) ) );
    AddMorphismFunction( H, { S, f, T } -> MorphismConstructor( S,
        List( DefiningPairOfMorphisms( f ), a -> ApplyFunctor( G, a ) ), T ) );
    return H;
end );

InstallMethod( ExtendExactFunctorToDerivedCategoriesByCochains, [ IsCapFunctor ],
    F -> DERIVED_CATEGORIES_DESCEND( ExtendFunctorToHomotopyCategoriesByCochains( F ) ) );

# A quasi-isomorphism between bounded projective (dually injective)
# complexes is a homotopy equivalence. After resolution any additive
# functor thus preserves the denominators of roofs.
BindGlobal( "DERIVED_CATEGORIES_RESOLVE", function( A, localization )
    local R, inclusion;
    R := localization( HomotopyCategoryByCochains( A ) );
    inclusion := InclusionFunctor( DefiningCategory( RangeOfFunctor( R ) ) );
    return PreCompose( R, ExtendFunctorToHomotopyCategoriesByCochains( inclusion ) );
end );

BindGlobal( "DERIVED_CATEGORIES_DERIVE", function( F, localization )
    return DERIVED_CATEGORIES_DESCEND( PreCompose(
        DERIVED_CATEGORIES_RESOLVE( SourceOfFunctor( F ), localization ),
        ExtendFunctorToHomotopyCategoriesByCochains( F ) ) );
end );

InstallMethod( LeftDerivedFunctorByCochains, [ IsCapFunctor ],
    F -> DERIVED_CATEGORIES_DERIVE( F, LocalizationFunctorByProjectiveObjects ) );

InstallMethod( RightDerivedFunctorByCochains, [ IsCapFunctor ],
    F -> DERIVED_CATEGORIES_DERIVE( F, LocalizationFunctorByInjectiveObjects ) );

InstallMethod( LeftDerivedBifunctorByCochains, [ IsCapFunctor ],
  function( F )
    local G, P, factors, R, E, H, resolve;
    G := ExtendBiadditiveFunctorToHomotopyCategoriesByCochains( F );
    P := SourceOfFunctor( G );
    factors := Components( SourceOfFunctor( F ) );
    R := List( factors, A -> DERIVED_CATEGORIES_RESOLVE( A, LocalizationFunctorByProjectiveObjects ) );
    resolve := cells -> List( [ 1, 2 ], j -> ApplyFunctor( R[j], cells[j] ) );
    E := DerivedCategoryByCochains( RangeOfFunctor( F ) );
    H := CapFunctor( "Total left derived bifunctor",
        List( factors, DerivedCategoryByCochains ), E );
    AddObjectFunction( H, { X, Y } -> ObjectConstructor( E, ApplyFunctor( G,
        ProductCategoryObject( P, resolve( List( [ X, Y ], UnderlyingCell ) ) ) ) ) );
    # Pair denominators with denominators and numerators with numerators.
    # Both maps then start at the same total complex.
    AddMorphismFunction( H, function( S, f, g, T )
        local roofs;
        roofs := List( [ f, g ], DefiningPairOfMorphisms );
        return MorphismConstructor( S, List( [ 1, 2 ], i -> ApplyFunctor( G,
            ProductCategoryMorphism( P, resolve( List( roofs, pair -> pair[i] ) ) ) ) ), T );
    end );
    return H;
end );

InstallMethod( DerivedTensorProductFunctor, [ IsCapCategory ],
  function( A )
    local F;
    F := CapFunctor( "Tensor product", [ A, A ], A );
    AddObjectFunction( F, { X, Y } -> TensorProductOnObjects( A, X, Y ) );
    AddMorphismFunction( F, { S, f, g, T } -> TensorProductOnMorphismsWithGivenTensorProducts(
        A, S, f, g, T ) );
    return LeftDerivedBifunctorByCochains( F );
end );

InstallMethodWithCache( TorFunctor, [ IsCapCategory, IsInt ],
  function( A, i )
    local L, D, S, H, T, apply;
    if i < 0 then
        Error( "the Tor index must be nonnegative" );
    fi;
    L := DerivedTensorProductFunctor( A );
    D := RangeOfFunctor( L );
    S := StalkFunctor( D, 0 );
    H := CohomologyFunctor( D, -i );
    T := CapFunctor( Concatenation( "Tor_", String( i ) ), [ A, A ], A );
    apply := { x, y } -> ApplyFunctor( H, ApplyFunctor( L, ApplyFunctor( S, x ), ApplyFunctor( S, y ) ) );
    AddObjectFunction( T, apply );
    AddMorphismFunction( T, { source, f, g, range } -> apply( f, g ) );
    return T;
end );
