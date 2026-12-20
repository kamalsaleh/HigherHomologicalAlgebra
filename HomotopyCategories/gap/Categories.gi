# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Implementations
#
#
#####################################################################

########################
##
## Declarations
##
########################
# The projection onto the minimal part is invertible only modulo homotopy.
# One positive simplification pass cancels every invertible component.
BindGlobal( "HOMOTOPY_CATEGORIES_INSTALL_MINIMAL_REPRESENTATIVES", function( K, A )
    if not ( CanCompute( A, "KrullSchmidtDecompositionOfObjectOrFail" ) or
             CanCompute( A, "KrullSchmidtDecompositionOfObject" ) ) or
       not CanCompute( A, "IsIsomorphism" ) or not CanCompute( A, "InverseForMorphisms" ) then
        return;
    fi;
    AddSimplifyObject( K, function( cat, X, n )
        local M;
        M := MinimalComplexOrFail( X );
        if M = fail then
            return X;
        fi;
        return M;
    end );
    AddSimplifyObject_IsoFromInputObject( K, function( cat, X, n )
        local M;
        M := SimplifyObject( cat, X, n );
        if IsIdenticalObj( M, X ) then
            return IdentityMorphism( cat, X );
        fi;
        return MorphismConstructor( cat, X,
            MinimalComplexDecompositionOrFail( UnderlyingCell( X ) )[2][1], M );
    end );
    AddSimplifyObject_IsoToInputObject( K, function( cat, X, n )
        local M;
        M := SimplifyObject( cat, X, n );
        if IsIdenticalObj( M, X ) then
            return IdentityMorphism( cat, X );
        fi;
        return MorphismConstructor( cat, M,
            MinimalComplexDecompositionOrFail( UnderlyingCell( X ) )[1][1], X );
    end );
end );


##
InstallMethod( HomotopyCategoryByChains,
          [ IsCapCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, cat )
    local coch_homotopy_cat, ch_cat, object_constructor, object_datum, morphism_constructor, morphism_datum,
          modeling_tower_object_constructor, modeling_tower_object_datum,
          modeling_tower_morphism_constructor, modeling_tower_morphism_datum,
          ch_homotopy_cat;
    
    coch_homotopy_cat := HomotopyCategoryByCochains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead );
    ch_cat := ComplexesCategoryByChains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    ##
    object_constructor := { ch_homotopy_cat, datum } ->
        CreateCapCategoryObjectWithAttributes( ch_homotopy_cat, UnderlyingCell, datum );
    
    ##
    object_datum := { ch_homotopy_cat, obj } -> UnderlyingCell( obj );
    
    ##
    morphism_constructor := { ch_homotopy_cat, S, datum, R } ->
        CreateCapCategoryMorphismWithAttributes( ch_homotopy_cat, S, R, UnderlyingCell, datum );
    
    ##
    morphism_datum := { ch_homotopy_cat, mor } -> UnderlyingCell( mor );
    
    ## from the raw object datum (a chain complex) to the object in the modeling category
    modeling_tower_object_constructor :=
      function( ch_homotopy_cat, datum )
        local coch_homotopy_cat, coch_cat;
        
        coch_homotopy_cat := ModelingCategory( ch_homotopy_cat );
        coch_cat := AmbientCategory( coch_homotopy_cat );
        
        return ObjectConstructor( coch_homotopy_cat,
                   CreateComplex( coch_cat,
                       Reflection( Objects( datum ) ),
                       Reflection( Differentials( datum ) ),
                       -UpperBound( datum ),
                       -LowerBound( datum ) ) );
        
    end;
    
    ## from the object in the modeling category to the raw object datum
    modeling_tower_object_datum :=
      function( ch_homotopy_cat, obj )
        local coch_complex;
        
        coch_complex := ObjectDatum( ModelingCategory( ch_homotopy_cat ), obj );
        
        return CreateComplex( ch_cat,
                   Reflection( Objects( coch_complex ) ),
                   Reflection( Differentials( coch_complex ) ),
                   -UpperBound( coch_complex ),
                   -LowerBound( coch_complex ) );
        
    end;
    
    ## from the raw morphism datum (a chain morphism) to the morphism in the modeling category
    modeling_tower_morphism_constructor :=
      function( ch_homotopy_cat, source, datum, range )
        local coch_homotopy_cat, coch_cat;
        
        coch_homotopy_cat := ModelingCategory( ch_homotopy_cat );
        coch_cat := AmbientCategory( coch_homotopy_cat );
        
        return MorphismConstructor( coch_homotopy_cat, source,
                   CreateComplexMorphism( coch_cat,
                       ObjectDatum( coch_homotopy_cat, source ),
                       Reflection( Morphisms( datum ) ),
                       ObjectDatum( coch_homotopy_cat, range ) ),
                   range );
        
    end;
    
    ## from the morphism in the modeling category to the raw morphism datum
    modeling_tower_morphism_datum :=
      function( ch_homotopy_cat, mor )
        local coch_homotopy_cat, coch_morphism;
        
        coch_homotopy_cat := ModelingCategory( ch_homotopy_cat );
        coch_morphism := MorphismDatum( coch_homotopy_cat, mor );
        
        return CreateComplexMorphism( ch_cat,
                   modeling_tower_object_datum( ch_homotopy_cat, Source( mor ) ),
                   Reflection( Morphisms( coch_morphism ) ),
                   modeling_tower_object_datum( ch_homotopy_cat, Range( mor ) ) );
        
    end;
    
    ##
    ch_homotopy_cat :=
      ReinterpretationOfCategory( coch_homotopy_cat,
              rec( name := Concatenation( "Homotopy category by chains( ", Name( cat ), " )" ),
                   category_filter := IsHomotopyCategoryByChains,
                   category_object_filter := IsHomotopyCategoryByChainsObject,
                   category_morphism_filter := IsHomotopyCategoryByChainsMorphism,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_constructor := morphism_constructor,
                   morphism_datum := morphism_datum,
                   modeling_tower_object_constructor := modeling_tower_object_constructor,
                   modeling_tower_object_datum := modeling_tower_object_datum,
                   modeling_tower_morphism_constructor := modeling_tower_morphism_constructor,
                   modeling_tower_morphism_datum := modeling_tower_morphism_datum,
                   only_primitive_operations := true ) : FinalizeCategory := false, overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    SetDefiningCategory( ch_homotopy_cat, cat );
    
    SetAmbientCategory( ch_homotopy_cat, ch_cat );
    # Degree reversal transports the triangulated structure from the cochain model.
    SetIsTriangulatedCategory( ch_homotopy_cat, true );
    
    Finalize( ch_homotopy_cat );
    
    return ch_homotopy_cat;
    
end ) );

##
InstallMethod( HomotopyCategoryByCochains,
          [ IsCapCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, cat )
    local name, homotopy_category;
    
    name := Concatenation( "Homotopy category by cochains( ", Name( cat ), " )" );
    
    homotopy_category := QuotientCategory(
                           rec( name := name,
                                nr_arguments_of_congruence_func := 1,
                                congruence_func := IsHomotopicToZeroMorphism,
                                underlying_category := ComplexesCategoryByCochains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead ),
                                category_filter := IsHomotopyCategoryByCochains,
                                category_object_filter := IsHomotopyCategoryByCochainsObject,
                                category_morphism_filter := IsHomotopyCategoryByCochainsMorphism ) : FinalizeCategory := false, overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    SetDefiningCategory( homotopy_category, cat );
    
    ADD_FUNCTIONS_OF_HOMOMORPHISM_STRUCTURE_TO_HOMOTOPY_CATEGORY_BY_COCHAINS( homotopy_category );
    ADD_FUNCTIONS_OF_TRIANGULATED_STRUCTURE_TO_HOMOTOPY_CATEGORY( homotopy_category );
    
    HOMOTOPY_CATEGORIES_INSTALL_MINIMAL_REPRESENTATIVES( homotopy_category, cat );
    Finalize( homotopy_category );
    
    return homotopy_category;
    
end ) );
