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
    
    SetShiftComparisonByComponents( L, { s, X, t } -> IdentityMorphism( derived_cat, s ) );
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
    function( F )
        local H;
        H := DERIVED_CATEGORIES_DESCEND( ExtendFunctorToHomotopyCategoriesByCochains( F ) );
        SetShiftComparisonByComponents( H, { s, X, t } -> IdentityMorphism( s ) );
        return H;
    end );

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

BindGlobal( "DERIVED_CATEGORIES_AUGMENTATION", function( X )
    return QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( X ), true );
end );

# With bounded projective source, lifting through the denominator is
# unique up to homotopy. No inverse of a quasi-isomorphism in K is assumed.
BindGlobal( "DERIVED_CATEGORIES_ROOF_MAP", function( f, a )
    local pair;
    pair := DefiningPairOfMorphisms( f );
    if IsIdenticalObj( pair[1], IdentityMorphism( Source( pair[1] ) ) ) then
        return PreCompose( a, pair[2] );
    fi;
    return PreCompose( Lift( a, pair[1] ), pair[2] );
end );

InstallMethod( DerivedInternalHomFunctor, [ IsCapCategory ],
  function( A )
    local F, E, K, D, H, resolve, map;
    if not IsBoundGlobal( "ExtendContravariantCovariantFunctorToComplexesByCochains" ) then
        Error( "load Bicomplexes to compute derived internal Hom" );
    fi;
    F := CapFunctor( "Internal Hom", [ [ A, true ], A ], A );
    AddObjectFunction( F, { y, z } -> InternalHomOnObjects( A, y, z ) );
    AddMorphismFunction( F, { s, f, g, t } -> InternalHomOnMorphismsWithGivenInternalHoms(
        A, s, f, g, t ) );
    E := ValueGlobal( "ExtendContravariantCovariantFunctorToComplexesByCochains" )( F );
    D := DerivedCategoryByCochains( A );
    K := UnderlyingCategory( D );
    resolve := UniversalFunctorFromDerivedCategory( DERIVED_CATEGORIES_RESOLVE( A, LocalizationFunctorByProjectiveObjects ) );
    map := { f, g } -> ApplyFunctor( E, UnderlyingCell( f ), UnderlyingCell( g ) ) / K;
    H := CapFunctor( "Derived internal Hom", [ [ D, true ], D ], D );
    AddObjectFunction( H, { Y, Z } -> ObjectConstructor( D, map( ApplyFunctor( resolve, Y ), UnderlyingCell( Z ) ) ) );
    AddMorphismFunction( H, function( S, f, g, T )
        local u, pair;
        u := ApplyFunctor( resolve, f );
        pair := DefiningPairOfMorphisms( g );
        return MorphismConstructor( S, [ map( IdentityMorphism( Range( u ) ), pair[1] ), map( u, pair[2] ) ], T );
    end );
    return H;
end );

# A summand X^i tensor Y^j in degree k = i+j corresponds to
# Hom(Y^j,Z^k) in degree i. Totalization can pad diagonals by zero
# objects, so the two lists need not contain the same indices.
BindGlobal( "DERIVED_CATEGORIES_TRANSPOSE", function( A, X, Y, Z, tensor, hom, m, forward )
    local diagonal, curry, uncurry;
    diagonal := ValueGlobal( "TotalComplexDiagonal" );
    curry := function( i )
        local row, component;
        row := diagonal( UnderlyingCell( hom ), i );
        component := function( p )
            local j, k, col, pos, inc;
            j := -p[1];
            k := p[2];
            col := diagonal( UnderlyingCell( tensor ), k );
            pos := Position( col[1], [ i, j ] );
            if pos = fail then
                return ZeroMorphism( A, X[i], InternalHomOnObjects( A, Y[j], Z[k] ) );
            fi;
            inc := InjectionOfCofactorOfDirectSumWithGivenDirectSum( A, col[2], pos, tensor[k] );
            return TensorProductToInternalHomLeftAdjunctMorphism( A, X[i], Y[j], PreCompose( inc, m[k] ) );
        end;
        return UniversalMorphismIntoDirectSumWithGivenDirectSum( A, row[2], X[i],
            List( row[1], component ), hom[i] );
    end;
    uncurry := function( k )
        local col, component;
        col := diagonal( UnderlyingCell( tensor ), k );
        component := function( p )
            local i, j, row, pos, proj;
            i := p[1];
            j := p[2];
            row := diagonal( UnderlyingCell( hom ), i );
            pos := Position( row[1], [ -j, k ] );
            if pos = fail then
                return ZeroMorphism( A, TensorProductOnObjects( A, X[i], Y[j] ), Z[k] );
            fi;
            proj := ProjectionInFactorOfDirectSumWithGivenDirectSum( A, row[2], pos, hom[i] );
            return InternalHomToTensorProductLeftAdjunctMorphism( A, Y[j], Z[k], PreCompose( m[i], proj ) );
        end;
        return UniversalMorphismFromDirectSumWithGivenDirectSum( A, col[2], Z[k],
            List( col[1], component ), tensor[k] );
    end;
    if forward then
        return CreateComplexMorphism( CapCategory( X ), X, curry, hom );
    fi;
    return CreateComplexMorphism( CapCategory( X ), tensor, uncurry, Z );
end );

InstallMethod( DerivedTensorProductToInternalHomLeftAdjunctMorphism,
    [ IsDerivedCategoryByCochainsObject, IsDerivedCategoryByCochainsObject, IsDerivedCategoryByCochainsMorphism ],
  function( X, Y, f )
    local A, q, P, tensor, hom, m;
    A := DefiningCategory( CapCategory( X ) );
    q := DERIVED_CATEGORIES_AUGMENTATION( X );
    P := Source( DERIVED_CATEGORIES_AUGMENTATION( Y ) );
    tensor := ApplyFunctor( DerivedTensorProductFunctor( A ), X, Y );
    if not IsEqualForObjects( Source( f ), tensor ) then
        Error( "the source must be the derived tensor product of X and Y" );
    fi;
    hom := ApplyFunctor( DerivedInternalHomFunctor( A ), Y, Range( f ) );
    m := DERIVED_CATEGORIES_ROOF_MAP( f, IdentityMorphism( UnderlyingCell( tensor ) ) );
    return MorphismConstructor( X, [ q, DERIVED_CATEGORIES_TRANSPOSE( A, Source( q ), P,
        UnderlyingCell( Range( f ) ), UnderlyingCell( tensor ), UnderlyingCell( hom ), m, true ) ], hom );
end );

InstallMethod( DerivedInternalHomToTensorProductLeftAdjunctMorphism,
    [ IsDerivedCategoryByCochainsObject, IsDerivedCategoryByCochainsObject, IsDerivedCategoryByCochainsMorphism ],
  function( Y, Z, g )
    local A, q, P, tensor, hom, m;
    A := DefiningCategory( CapCategory( Y ) );
    q := DERIVED_CATEGORIES_AUGMENTATION( Source( g ) );
    P := Source( DERIVED_CATEGORIES_AUGMENTATION( Y ) );
    hom := ApplyFunctor( DerivedInternalHomFunctor( A ), Y, Z );
    if not IsEqualForObjects( Range( g ), hom ) then
        Error( "the range must be the derived internal Hom of Y and Z" );
    fi;
    tensor := ApplyFunctor( DerivedTensorProductFunctor( A ), Source( g ), Y );
    m := DERIVED_CATEGORIES_ROOF_MAP( g, q );
    return MorphismConstructor( tensor, [ IdentityMorphism( UnderlyingCell( tensor ) ),
        DERIVED_CATEGORIES_TRANSPOSE( A, Source( q ), P, UnderlyingCell( Z ),
            UnderlyingCell( tensor ), UnderlyingCell( hom ), m, false ) ], Z );
end );

InstallMethod( DerivedTensorProductFunctor, [ IsDerivedCategoryByCochainsObject ],
  function( Y )
    local D, L, T;
    D := CapCategory( Y );
    L := DerivedTensorProductFunctor( DefiningCategory( D ) );
    T := CapFunctor( "Derived tensor with a fixed complex", D, D );
    AddObjectFunction( T, X -> ApplyFunctor( L, X, Y ) );
    AddMorphismFunction( T, { s, f, t } -> ApplyFunctor( L, f, IdentityMorphism( Y ) ) );
    return T;
end );

InstallMethod( DerivedInternalHomFunctor, [ IsDerivedCategoryByCochainsObject ],
  function( Y )
    local D, R, H;
    D := CapCategory( Y );
    R := DerivedInternalHomFunctor( DefiningCategory( D ) );
    H := CapFunctor( "Derived internal Hom from a fixed complex", D, D );
    AddObjectFunction( H, Z -> ApplyFunctor( R, Y, Z ) );
    AddMorphismFunction( H, { s, g, t } -> ApplyFunctor( R, IdentityMorphism( Y ), g ) );
    return H;
end );

InstallMethod( UnitOfDerivedTensorHomAdjunction, [ IsDerivedCategoryByCochainsObject ],
  function( Y )
    local T, H, eta;
    T := DerivedTensorProductFunctor( Y );
    H := DerivedInternalHomFunctor( Y );
    eta := NaturalTransformation( "Derived tensor-Hom unit",
        IdentityFunctor( CapCategory( Y ) ), PreCompose( T, H ) );
    AddNaturalTransformationFunction( eta, { s, X, t } ->
        DerivedTensorProductToInternalHomLeftAdjunctMorphism( X, Y, IdentityMorphism( ApplyFunctor( T, X ) ) ) );
    return eta;
end );

InstallMethod( CounitOfDerivedTensorHomAdjunction, [ IsDerivedCategoryByCochainsObject ],
  function( Y )
    local T, H, epsilon;
    T := DerivedTensorProductFunctor( Y );
    H := DerivedInternalHomFunctor( Y );
    epsilon := NaturalTransformation( "Derived tensor-Hom counit",
        PreCompose( H, T ), IdentityFunctor( CapCategory( Y ) ) );
    AddNaturalTransformationFunction( epsilon, { s, Z, t } ->
        DerivedInternalHomToTensorProductLeftAdjunctMorphism( Y, Z, IdentityMorphism( ApplyFunctor( H, Z ) ) ) );
    return epsilon;
end );

# For an additive adjunction T : A -> B, H : B -> A, transpose the
# injective replacement T(PX) -> I(T(PX)) using the ordinary unit.
# The resulting roof starts at X with denominator PX -> X.
InstallMethodWithCache( UnitOfDerivedAdjunctionByCochains,
    [ IsCapFunctor, IsCapFunctor, IsCapNaturalTransformation ],
  function( T, H, eta )
    local L, R, kT, kH, unit, derived;
    L := LeftDerivedFunctorByCochains( T );
    R := RightDerivedFunctorByCochains( H );
    kT := ExtendFunctorToHomotopyCategoriesByCochains( T );
    kH := ExtendFunctorToHomotopyCategoriesByCochains( H );
    unit := ExtendNaturalTransformationToHomotopyCategoriesByCochains( eta );
    derived := NaturalTransformation( "Derived unit", IdentityFunctor( SourceOfFunctor( L ) ), PreCompose( L, R ) );
    AddNaturalTransformationFunction( derived, function( S, X, U )
        local q, i, m;
        q := DERIVED_CATEGORIES_AUGMENTATION( X );
        i := QuasiIsomorphismIntoInjectiveResolution( ApplyFunctor( kT, Source( q ) ), true );
        m := PreCompose( ApplyNaturalTransformation( unit, Source( q ) ), ApplyFunctor( kH, i ) );
        return MorphismConstructor( S, [ q, m ], U );
    end );
    return derived;
end );

# Dually transpose P(H(IY)) -> H(IY) and invert Y -> IY only after
# localization. An injective replacement need not be invertible in K.
InstallMethodWithCache( CounitOfDerivedAdjunctionByCochains,
    [ IsCapFunctor, IsCapFunctor, IsCapNaturalTransformation ],
  function( T, H, epsilon )
    local L, R, kT, kH, counit, derived, loc;
    L := LeftDerivedFunctorByCochains( T );
    R := RightDerivedFunctorByCochains( H );
    kT := ExtendFunctorToHomotopyCategoriesByCochains( T );
    kH := ExtendFunctorToHomotopyCategoriesByCochains( H );
    counit := ExtendNaturalTransformationToHomotopyCategoriesByCochains( epsilon );
    loc := LocalizationFunctor( RangeOfFunctor( kT ) );
    derived := NaturalTransformation( "Derived counit", PreCompose( R, L ), IdentityFunctor( RangeOfFunctor( L ) ) );
    AddNaturalTransformationFunction( derived, function( S, Y, U )
        local i, q, m;
        i := QuasiIsomorphismIntoInjectiveResolution( UnderlyingCell( Y ), true );
        q := QuasiIsomorphismFromProjectiveResolution( ApplyFunctor( kH, Range( i ) ), true );
        m := PreCompose( ApplyFunctor( kT, q ), ApplyNaturalTransformation( counit, Range( i ) ) );
        return PreCompose( ApplyFunctor( loc, m ), InverseForMorphisms( ApplyFunctor( loc, i ) ) );
    end );
    return derived;
end );
