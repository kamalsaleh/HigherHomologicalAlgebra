# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Implementations
#





# Pull a denominator t back along a in the homotopy category.
# The projections p,q satisfy p a = q t up to homotopy and p is
# a quasi-isomorphism. Keep both projections for the cone comparisons.
BindGlobal( "DERIVED_ROOF_REFINEMENT", function( a, t )
    local summands, h, p;
    if IsIdenticalObj( t, IdentityMorphism( Source( t ) ) ) then
        return [ IdentityMorphism( Source( a ) ), a ];
    fi;
    if IsIdenticalObj( a, IdentityMorphism( Source( a ) ) ) then
        return [ t, IdentityMorphism( Source( t ) ) ];
    fi;
    if IsIdenticalObj( a, t ) then
        return [ IdentityMorphism( Source( a ) ), IdentityMorphism( Source( a ) ) ];
    fi;
    summands := [ Source( a ), Source( t ) ];
    h := UniversalMorphismFromDirectSum( summands, Range( a ), [ a, -t ] );
    p := DomainMorphismByInverseRotationAxiom( h );
    return List( [ 1, 2 ], i -> PreCompose( p, ProjectionInFactorOfDirectSum( summands, i ) ) );
end );

##
InstallMethod( DerivedCategoryByCochains,
          [ IsCapCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
  ],
  function ( CAP_NAMED_ARGUMENTS, cat )
    local name, homotopy_cat, derived_cat;
    
    name := Concatenation( "Derived category by cochains( ", Name( cat ), " )" );
    
    homotopy_cat := HomotopyCategoryByCochains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    derived_cat := CreateCapCategory( name, IsDerivedCategoryByCochains, IsDerivedCategoryByCochainsObject, IsDerivedCategoryByCochainsMorphism, IsCapCategoryTwoCell : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    derived_cat!.category_as_first_argument := true;
    
    SetDefiningCategory( derived_cat, cat );
    
    SetUnderlyingCategory( derived_cat, HomotopyCategoryByCochains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead ) );
    
    INSTALL_DERIVED_TRIANGLES( derived_cat );
    
    AddObjectConstructor( derived_cat, { derived_cat, object_in_homotopy_category } -> CreateCapCategoryObjectWithAttributes( derived_cat, UnderlyingCell, object_in_homotopy_category ) );
    
    AddMorphismConstructor( derived_cat, { derived_cat, S, pair, R } ->  CreateCapCategoryMorphismWithAttributes( derived_cat, S, R, DefiningPairOfMorphisms, pair ) );

    AddIsEqualForObjects( derived_cat, { derived_cat, C1, C2 } -> IsEqualForObjects( UnderlyingCell( C1 ), UnderlyingCell( C2 ) ) );
    
    ##
    AddIsEqualForMorphisms( derived_cat,
      function( derived_cat, alpha, beta )
        local pair_alpha, pair_beta;
        
        pair_alpha := DefiningPairOfMorphisms( alpha );
        pair_beta := DefiningPairOfMorphisms( beta );
        
        return IsEqualForMorphisms( pair_alpha[1], pair_beta[1] ) and IsEqualForMorphisms( pair_alpha[2], pair_beta[2] );
        
    end );
    
    ##
    AddIsZeroForObjects( derived_cat, { derived_cat, C } -> IsExact( UnderlyingCell( UnderlyingCell( C ) ) ) );
    
    ##
    AddIdentityMorphism( derived_cat, { derived_cat, C } -> MorphismConstructor( C, [ IdentityMorphism( UnderlyingCell( C ) ), IdentityMorphism( UnderlyingCell( C ) ) ], C ) );
    
    ##
    AddZeroObject( derived_cat, derived_cat  -> ObjectConstructor( derived_cat, ZeroObject( UnderlyingCategory( derived_cat ) ) ) );
    
    ##
    AddZeroMorphism( derived_cat, { derived_cat, C1, C2 } -> MorphismConstructor( C1, [ IdentityMorphism( UnderlyingCell( C1 ) ), ZeroMorphism( UnderlyingCell( C1 ), UnderlyingCell( C2 ) ) ], C2 ) );
    
    ##
    AddIsIsomorphism( derived_cat, { derived_cat, alpha } -> IsQuasiIsomorphism( UnderlyingCell( DefiningPairOfMorphisms( alpha )[2] ) ) );
    
    ##
    AddInverseForMorphisms( derived_cat, { derived_cat, alpha } -> MorphismConstructor( Range( alpha ), Reversed( DefiningPairOfMorphisms( alpha ) ), Source( alpha ) ) );
    
    ##
    AddIsWellDefinedForObjects( derived_cat,  { derived_cat, C } -> IsWellDefined( UnderlyingCell( C ) ) );
    
    ##
    AddIsWellDefinedForMorphisms( derived_cat,
      function( derived_cat, alpha )
        local pair;
        
        pair := DefiningPairOfMorphisms( alpha );
        
        return IsEqualForObjects( Source( pair[1] ), Source( pair[2] ) ) and
               IsEqualForObjects( Range( pair[1] ), UnderlyingCell( Source( alpha ) ) ) and
               IsEqualForObjects( Range( pair[2] ), UnderlyingCell( Range( alpha ) ) ) and
               ForAll( pair, IsWellDefined ) and IsQuasiIsomorphism( UnderlyingCell( pair[1] ) );
        
    end );
    
    ##
    AddAdditiveInverseForMorphisms( derived_cat, { derived_cat, alpha } -> MorphismConstructor( Source( alpha ), [ DefiningPairOfMorphisms( alpha )[1], -DefiningPairOfMorphisms( alpha )[2] ], Range( alpha ) ) );
    
    AddPreCompose( derived_cat,
      function( D, f, g )
        local u, v, r;
        u := DefiningPairOfMorphisms( f );
        v := DefiningPairOfMorphisms( g );
        if IsIdenticalObj( v[1], IdentityMorphism( Source( v[1] ) ) ) then
            return MorphismConstructor( Source( f ), [ u[1], PreCompose( u[2], v[2] ) ], Range( g ) );
        fi;
        r := DERIVED_ROOF_REFINEMENT( u[2], v[1] );
        return MorphismConstructor( Source( f ),
            [ PreCompose( r[1], u[1] ), PreCompose( r[2], v[2] ) ], Range( g ) );
    end );

    ##
    if HasIsLinearCategoryOverCommutativeRing( cat ) and IsLinearCategoryOverCommutativeRing( cat ) then
        SetIsLinearCategoryOverCommutativeRing( derived_cat, true );
        SetCommutativeSemiringOfLinearCategory( derived_cat, CommutativeSemiringOfLinearCategory( cat ) );
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( derived_cat,
          function( derived_cat, r, alpha )
            local pair;
            
            pair := DefiningPairOfMorphisms( alpha );
            
            return MorphismConstructor( Source( alpha ), [ pair[1], r * pair[2] ], Range( alpha ) );
            
          end );
          
    fi;

    derived_cat!.is_computable := false;
    
    if HasIsAbelianCategoryWithEnoughProjectives( cat ) and IsAbelianCategoryWithEnoughProjectives( cat ) then
      
      ADD_EXTRA_FUNCTIONS_TO_DERIVED_CATEGORY_VIA_LOCALIZATION_BY_PROJECTIVE_OBJECTS( derived_cat );
      
    elif HasIsAbelianCategoryWithEnoughInjectives( cat ) and IsAbelianCategoryWithEnoughInjectives( cat ) then
      
      #ADD_EXTRA_FUNCTIONS_TO_DERIVED_CATEGORY_VIA_LOCALIZATION_BY_INJECTIVE_OBJECTS( derived_cat );
      
    fi;
    
    Finalize( derived_cat );
    
    return derived_cat;
    
end ) );

##
InstallGlobalFunction( ADD_EXTRA_FUNCTIONS_TO_DERIVED_CATEGORY_VIA_LOCALIZATION_BY_PROJECTIVE_OBJECTS,
  function ( derived_cat )
    local homotopy_cat, LP, cat, range_cat;
    
    derived_cat!.is_computable := true;
    
    cat := DefiningCategory( derived_cat );

    homotopy_cat := UnderlyingCategory( derived_cat );
    
    LP := LocalizationFunctorByProjectiveObjects( homotopy_cat );
    
    AddIsCongruentForMorphisms( derived_cat,
      
      function( derived_cat, alpha, beta )
        local U;
        
        U := UniversalFunctorFromDerivedCategory( LP );
        
        return IsCongruentForMorphisms( RangeOfFunctor( U ), ApplyFunctor( U, alpha ), ApplyFunctor( U, beta ) );
        
    end );
    
    AddIsZeroForMorphisms( derived_cat,
      function( derived_cat, alpha )
        local U;
        
        U := UniversalFunctorFromDerivedCategory( LP );
        
        return IsZeroForMorphisms( RangeOfFunctor( U ), ApplyFunctor( U, alpha ) );
        
    end );
    
    AddAdditionForMorphisms( derived_cat,
      function( derived_cat, alpha, beta )
        local qS, qR, U, U_alpha, U_beta, localization_cat_by_projs, projs_cat, m, I;
        
        qS := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( Source( alpha ) ), true );
        
        qR := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( Range( alpha ) ), true );
        
        U := UniversalFunctorFromDerivedCategory( LP );
        
        U_alpha := CallFuncListAtRuntime( ApplyFunctor, [ U, alpha ] );
        
        U_beta := CallFuncListAtRuntime( ApplyFunctor, [ U, beta ] );
        
        localization_cat_by_projs := RangeOfFunctor( U );
        
        projs_cat := DefiningCategory( localization_cat_by_projs );
        
        m := AdditionForMorphisms( localization_cat_by_projs, U_alpha, U_beta );
        
        I := InclusionFunctor( projs_cat );
        
        I := ExtendFunctorToHomotopyCategoriesByCochains( I );
        
        m := CallFuncListAtRuntime( ApplyFunctor, [ I, m ] );
        
        return MorphismConstructor( derived_cat,
                    Source( alpha ),
                    [ qS, PreCompose( homotopy_cat, m, qR ) ],
                    Range( alpha ) );
        
    end );
    
    if HasRangeCategoryOfHomomorphismStructure( homotopy_cat ) then
      
      range_cat := RangeCategoryOfHomomorphismStructure( homotopy_cat );
      
      if HasIsAbelianCategory( range_cat ) and IsAbelianCategory( range_cat ) then
        
        SetIsEquippedWithHomomorphismStructure( derived_cat, true );
        
        SetRangeCategoryOfHomomorphismStructure( derived_cat, range_cat );
        
        AddDistinguishedObjectOfHomomorphismStructure( derived_cat,
          derived_cat -> DistinguishedObjectOfHomomorphismStructure( homotopy_cat )
        );
        
        AddHomomorphismStructureOnObjects( derived_cat,
          function( derived_cat, B, C )
            local PB, PC;
            
            PB := ProjectiveResolution( UnderlyingCell( B ), true );
            PC := ProjectiveResolution( UnderlyingCell( C ), true );
            
            return HomomorphismStructureOnObjects( homotopy_cat, PB, PC );
            
        end );
        
        AddHomomorphismStructureOnMorphismsWithGivenObjects( derived_cat,
          function( derived_cat, S, phi, psi, R )
            local pair_1, pair_2;
            
            pair_1 := List( DefiningPairOfMorphisms( phi ), m -> MorphismBetweenProjectiveResolutions( m, true ) );
            pair_2 := List( DefiningPairOfMorphisms( psi ), m -> MorphismBetweenProjectiveResolutions( m, true ) );
            
            phi := PreCompose( homotopy_cat, InverseForMorphisms( homotopy_cat, pair_1[1] ), pair_1[2] );
            psi := PreCompose( homotopy_cat, InverseForMorphisms( homotopy_cat, pair_2[1] ), pair_2[2] );
            
            return HomomorphismStructureOnMorphismsWithGivenObjects( homotopy_cat, S, phi, psi, R );
            
        end );
        
        AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( derived_cat,
          function( derived_cat, distinguished_object, phi, hom_BC )
            local pair;
            
            pair := List( DefiningPairOfMorphisms( phi ), m -> MorphismBetweenProjectiveResolutions( m, true ) );
            
            phi := PreCompose( homotopy_cat, InverseForMorphisms( homotopy_cat, pair[1] ), pair[2] );
            
            return InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( homotopy_cat, distinguished_object, phi, hom_BC );
            
        end );
        
        AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( derived_cat,
          function( derived_cat, B, C, eta )
            local qB, qC, phi;
            
            qB := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( B ), true );
            qC := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( C ), true );
            
            phi := InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( homotopy_cat, Source( qB ), Source( qC ), eta );
            
            return MorphismConstructor( derived_cat, B, [ qB, PreCompose( homotopy_cat, phi, qC  ) ], C );
            
        end );
       
     fi;
      
    fi;
    
    if CanCompute( homotopy_cat, "BasisOfExternalHom" ) and CanCompute( homotopy_cat, "CoefficientsOfMorphism" )
          and HasRangeCategoryOfHomomorphismStructure( homotopy_cat ) then
        
        SetIsEquippedWithHomomorphismStructure( derived_cat, true );
        
        SetRangeCategoryOfHomomorphismStructure( derived_cat, RangeCategoryOfHomomorphismStructure( homotopy_cat ) );
        
        SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( derived_cat, true );
        
        AddBasisOfExternalHom( derived_cat,
          function( derived_cat, B, C )
            local qB, qC, basis;
            
            qB := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( B ), true );
            qC := QuasiIsomorphismFromProjectiveResolution( UnderlyingCell( C ), true );
            
            basis := BasisOfExternalHom( homotopy_cat, Source( qB ), Source( qC ) );
            
            return List( basis, m -> MorphismConstructor( B, [ qB, PreCompose( homotopy_cat, m, qC ) ], C ) );
            
        end );
        
        AddCoefficientsOfMorphism( derived_cat,
          function( derived_cat, phi )
            local pair;
            
            pair := List( DefiningPairOfMorphisms( phi ), m -> MorphismBetweenProjectiveResolutions( m, true ) );
            phi := PreCompose( homotopy_cat, InverseForMorphisms( homotopy_cat, pair[1] ), pair[2] );
            
            return CoefficientsOfMorphism( homotopy_cat, phi );
            
        end );
        
    fi;
    
end );


