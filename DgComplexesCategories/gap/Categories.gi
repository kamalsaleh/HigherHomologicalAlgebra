# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# Implementations
#

##
InstallMethod( DgCochainComplexCategory,
               [ IsCapCategory ],

  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
    [ "FinalizeCategory", true ],
  ],
  function ( CAP_NAMED_ARGUMENTS, cat )
    local name, dgCh_cat;
    
    name := Concatenation( "DgCochainComplexCategory( ", Name( cat ), " )" );
    
    dgCh_cat := CreateCapCategory( name, IsDgCochainComplexCategory, IsDgCochainComplex, IsDgCochainComplexMorphism, IsCapCategoryTwoCell
        : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    SetUnderlyingCategory( dgCh_cat, cat );
    
    dgCh_cat!.compiler_hints := rec( category_attribute_names := [ "UnderlyingCategory" ] );
    
    ADD_BASIC_FUNCTIONS_TO_DG_COCHAIN_COMPLEX_CATEGORY( dgCh_cat );
    
    ADD_FUNCTIONS_OF_HOMOMORPHISM_STRUCTURE_TO_DG_COCHAIN_COMPLEX_CATEGORY( dgCh_cat );
    
    if CAP_NAMED_ARGUMENTS.FinalizeCategory then
        Finalize( dgCh_cat );
    fi;
    
    return dgCh_cat;
    
end ) );

##
InstallGlobalFunction( ADD_BASIC_FUNCTIONS_TO_DG_COCHAIN_COMPLEX_CATEGORY,
  function ( dgCh_cat )
    
    # The second entry is a pair of bounds, or fail for unspecified support.
    AddObjectConstructor( dgCh_cat,
      function ( dgCh_cat, datum )
        local C;

        C := CreateCapCategoryObjectWithAttributes( dgCh_cat,
            Differentials, datum[1], Objects, ApplyMap( datum[1], Source ) );

        if datum[2] <> fail then
            SetLowerBoundOfDgComplex( C, datum[2][1] );
            SetUpperBoundOfDgComplex( C, datum[2][2] );
        fi;

        return C;
    end );

    AddObjectDatum( dgCh_cat,
      function ( dgCh_cat, C )
        if HasLowerBoundOfDgComplex( C ) and HasUpperBoundOfDgComplex( C ) then
            return Pair( Differentials( C ), Pair( LowerBoundOfDgComplex( C ), UpperBoundOfDgComplex( C ) ) );
        fi;

        return Pair( Differentials( C ), fail );
    end );

    AddMorphismConstructor( dgCh_cat,
      { dgCh_cat, S, datum, R } -> CreateCapCategoryMorphismWithAttributes( dgCh_cat, S, R,
          DegreeOfDgComplexMorphism, datum[1], Morphisms, datum[2],
          LowerBoundOfDgComplexMorphism, datum[3], UpperBoundOfDgComplexMorphism, datum[4] ) );

    AddMorphismDatum( dgCh_cat,
      { dgCh_cat, phi } -> NTuple( 4, DegreeOfDgComplexMorphism( phi ), Morphisms( phi ),
          LowerBoundOfDgComplexMorphism( phi ), UpperBoundOfDgComplexMorphism( phi ) ) );

    AddIsEqualForObjects( dgCh_cat,
      function( dgCh_cat, S, R )
      
        return ForAll(
                [ Minimum( LowerBoundOfDgComplex( S ), LowerBoundOfDgComplex( R ) ) .. Maximum( UpperBoundOfDgComplex( S ), UpperBoundOfDgComplex( R ) ) ],
                i -> IsEqualForMorphismsOnMor( UnderlyingCategory( dgCh_cat ), S^i, R^i )
        );
        
    end );
    
    AddIsEqualForMorphisms( dgCh_cat,
      function( dgCh_cat, phi, psi )
      
        return DegreeOfDgComplexMorphism( phi ) = DegreeOfDgComplexMorphism( psi )
                    and ForAll(
                            [ Minimum( LowerBoundOfDgComplexMorphism( phi ), LowerBoundOfDgComplexMorphism( psi ) ) .. Maximum( UpperBoundOfDgComplexMorphism( phi ), UpperBoundOfDgComplexMorphism( psi ) ) ],
                            i -> IsEqualForMorphisms( UnderlyingCategory( dgCh_cat ), phi[i], psi[i] )
                        );
        
    end );
    
    AddIsCongruentForMorphisms( dgCh_cat,
      function( dgCh_cat, phi, psi )
      
        return DegreeOfDgComplexMorphism( phi ) = DegreeOfDgComplexMorphism( psi )
                    and ForAll(
                            [ Minimum( LowerBoundOfDgComplexMorphism( phi ), LowerBoundOfDgComplexMorphism( psi ) ) .. Maximum( UpperBoundOfDgComplexMorphism( phi ), UpperBoundOfDgComplexMorphism( psi ) ) ],
                            i -> IsCongruentForMorphisms( UnderlyingCategory( dgCh_cat ), phi[i], psi[i] )
                        );
        
    end );
    
    AddIsWellDefinedForObjects( dgCh_cat,
      function ( dgCh_cat, C )
        
        return ForAll( [ LowerBoundOfDgComplex( C ) .. UpperBoundOfDgComplex( C ) ],
                        i -> IsWellDefinedForMorphisms( UnderlyingCategory( dgCh_cat ), C^i )
                                and IsZeroForMorphisms( UnderlyingCategory( dgCh_cat ), PreCompose( UnderlyingCategory( dgCh_cat ), C^i, C^(i+1) ) )
                    );
    end );
    
    AddIsWellDefinedForMorphisms( dgCh_cat,
      function ( dgCh_cat, phi )
        
        return ForAll( [ Minimum( LowerBoundOfDgComplex( Source( phi ) ), LowerBoundOfDgComplex( Range( phi ) ) ) .. Maximum( UpperBoundOfDgComplex( Source( phi ) ), UpperBoundOfDgComplex( Range( phi ) ) ) ],
                        i -> IsWellDefinedForMorphisms( UnderlyingCategory( dgCh_cat ), phi[i] )
                                and IsEqualForObjects( UnderlyingCategory( dgCh_cat ), Source( phi[i] ), Source( phi )[i] )
                                    and IsEqualForObjects( UnderlyingCategory( dgCh_cat ), Range( phi[i] ), Range( phi )[i + DegreeOfDgComplexMorphism( phi )] )
                    );
    end );
    
    AddIdentityMorphism( dgCh_cat,
      function ( dgCh_cat, C )
        
        return DgCochainComplexMorphism( dgCh_cat, C, C, [ 0, AsZFunction( i -> IdentityMorphism( UnderlyingCategory( dgCh_cat ), C[i] ) ) ] );
    
    end );
    
    AddPreCompose( dgCh_cat,
      function ( dgCh_cat, phi, psi )
        
        return DgCochainComplexMorphism(
                    dgCh_cat,
                    Source( phi ),
                    Range( psi ),
                    Pair( DegreeOfDgComplexMorphism( phi ) + DegreeOfDgComplexMorphism( psi ),
                            AsZFunction( i -> PreCompose( UnderlyingCategory( dgCh_cat ), phi[i], psi[i+DegreeOfDgComplexMorphism( phi )] ) ) )
                );
    
    end );
    
end );
