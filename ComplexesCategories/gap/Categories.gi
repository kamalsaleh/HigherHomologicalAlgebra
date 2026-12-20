# SPDX-License-Identifier: GPL-2.0-or-later
# ComplexesCategories: Category of (co)chain complexes of an additive category
#
# Implementations
#


BindGlobal( "INTEGERS_CAT",
  
 (function ( )
    local category;
    
    #= comment for Julia
    if IsPackageMarkedForLoading( "LocalesForCAP", ">= 2023.05-05" ) then
        
        return ValueGlobal( "TotalOrderAsCategory" )( "IsInt", {a,b} -> a >= b );
        
    else
    # =#
        category := CreateCapCategory( "TotalOrderAsCategory( \"IsInt\" )" );
        category!.category_as_first_argument := true;
        
        AddObjectConstructor( category, { cat, i } -> CreateCapCategoryObjectWithAttributes( cat, ObjectDatum, i ) );
        AddMorphismConstructor( category, { cat, s, datum, r } -> CreateCapCategoryMorphismWithAttributes( cat, s, r ) );
        
        AddPreCompose( category, { cat, u, v } -> MorphismConstructor( cat, Source( u ), true, Range( v ) ) );
        AddIdentityMorphism( category, { cat, u } -> MorphismConstructor( cat, Source( u ), true, Range( u ) ) );
        
        AddIsWellDefinedForMorphisms( category, { cat, u } -> ObjectDatum( Source( u ) ) >= ObjectDatum( Range( u ) ) );
        
        AddIsEqualForObjects( category, { cat, i, j } -> IsIdenticalObj( ObjectDatum( i ), ObjectDatum( j ) ) );
        AddIsEqualForMorphisms( category, { cat, u, v } -> IsEqualForObjects( Source( u ), Source( u ) ) and IsEqualForObjects( Range( u ), Range( u ) ) );
        
        Finalize( category );
        
        return category;
    #= comment for Julia
    fi;
    # =#
    
end)( ) );

BindGlobal( "INTEGERS_CAT_OBJS",
  
  AsZFunction( i -> ObjectConstructor( INTEGERS_CAT, i ) )
);

BindGlobal( "INTEGERS_CAT_MORS",
  
  AsZFunction( i -> MorphismConstructor( INTEGERS_CAT, INTEGERS_CAT_OBJS[i+1], true, INTEGERS_CAT_OBJS[i] ) )
);

# CAP checks idempotency before invoking a splitting. A proof supplied
# for a lazy family must not trigger enumeration of an infinite interval.
BindGlobal( "COMPLEXES_INSTALL_IDEMPOTENCY_TEST", function ( C )
    if CanCompute( UnderlyingCategory( C ), "IsIdempotent" ) then
        AddIsIdempotent( C, function ( cat, e )
            local X, lo, hi;
            if HasIsIdempotent( e ) then
                return IsIdempotent( e );
            fi;
            X := Source( e );
            lo := LowerBound( X );
            hi := UpperBound( X );
            if lo > hi then
                return true;
            elif not IsInt( lo ) or not IsInt( hi ) then
                Error( "idempotency on an unbounded complex requires a certificate" );
            fi;
            return ForAll( [ lo .. hi ], j -> IsIdempotent( UnderlyingCategory( cat ), e[j] ) );
        end );
    fi;
end );

##
InstallMethod( ComplexesCategoryByCochains,
        "for a CAP category",
        [ IsCapCategory ],
        
  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
    [ "FinalizeCategory", true ],
  ],
  function ( CAP_NAMED_ARGUMENTS, cat )
    local modeling_cat, object_constructor, object_datum, morphism_constructor, morphism_datum, modeling_tower_object_constructor, modeling_tower_object_datum,
      modeling_tower_morphism_constructor, modeling_tower_morphism_datum, coch_cat, category_filter, category_object_filter, category_morphism_filter;
    
    ## building the categorical tower
    
    modeling_cat := PreSheavesWithBounds( INTEGERS_CAT, cat, "both" : overhead := false );
    
    ##
    object_constructor := { coch_cat, datum } -> CreateCapCategoryObjectWithAttributes( coch_cat,
                                                            Objects, datum[1],
                                                            Differentials, datum[2],
                                                            LowerBound, datum[3],
                                                            UpperBound, datum[4] );

    
    ##
    object_datum := { coch_cat, o } -> NTuple( 4, Objects( o ), Differentials( o ), LowerBound( o ), UpperBound( o ) );
    
    ##
    morphism_constructor :=
      function ( coch_cat, S, datum, R )
        return CreateCapCategoryMorphismWithAttributes( coch_cat, S, R, Morphisms, datum );
    end;
    
    ##
    morphism_datum :=
      function( coch_cat, m )
        return Morphisms( m );
    end;
    
    ## from the raw object data to the object in the highest stage of the tower
    modeling_tower_object_constructor :=
      function( coch_cat, datum )
        local modeling_cat, presh_cat, presheaf_on_objects, presheaf_on_morphisms, presheaf;
        
        modeling_cat := ModelingCategory( coch_cat );
        presh_cat := AmbientCategory( modeling_cat );
        
        presheaf_on_objects := i -> datum[1][ObjectDatum( i )];
        presheaf_on_morphisms := {s, i, r} -> datum[2][ObjectDatum( Range( i ) )];
        
        presheaf := ObjectConstructor( presh_cat, Pair( presheaf_on_objects, presheaf_on_morphisms ) );
        
        return ObjectConstructor( modeling_cat, Pair( presheaf, Pair( datum[3], datum[4] ) ) );
        
    end;
    
    ## from the object in the highest stage of the tower to the raw object datum
    modeling_tower_object_datum :=
      function( coch_cat, obj )
        local presheaf, objs, mors;
        
        presheaf := ObjectDatum( obj )[1];
        
        objs := AsZFunction( i -> PairOfFunctionsOfPreSheaf( presheaf )[1]( INTEGERS_CAT_OBJS[i] ) );
        mors := AsZFunction( i -> PairOfFunctionsOfPreSheaf( presheaf )[2]( objs[i], INTEGERS_CAT_MORS[i], objs[i+1] ) );
        
        return NTuple( 4, objs, mors, ObjectDatum( obj )[2][1], ObjectDatum( obj )[2][2] );
        
    end;
    
    ## from the raw morphism datum to the morphism in the highest stage of the tower
    modeling_tower_morphism_constructor :=
      function( coch_cat, source, datum, range )
        local modeling_cat, presh_cat, nat_trans_on_objs, presheaf_morphism;
        
        modeling_cat := ModelingCategory( coch_cat );
        presh_cat := AmbientCategory( modeling_cat );
        
        nat_trans_on_objs := {s, i, r} -> datum[ObjectDatum( i )];
        presheaf_morphism := MorphismConstructor( presh_cat, ObjectDatum( source )[1], nat_trans_on_objs, ObjectDatum( range )[1] );
        
        return MorphismConstructor( modeling_cat, source, presheaf_morphism, range );
        
    end;
    
    ## from the morphism in the highest stage of the tower to the raw morphism datum
    modeling_tower_morphism_datum :=
      function( ch_cat, mor )
        
        return AsZFunction(
                  function ( i )
                    local presheaf_mor;
                    
                    i := INTEGERS_CAT_OBJS[i];
                    presheaf_mor := MorphismDatum( mor );
                    
                    return FunctionOfPreSheafMorphism( presheaf_mor )(
                                PairOfFunctionsOfPreSheaf( Source( presheaf_mor ) )[1]( i ),
                                i,
                                PairOfFunctionsOfPreSheaf( Target( presheaf_mor ) )[1]( i ) );
                    
                  end );
        
    end;
    
    ##
    coch_cat :=
      ReinterpretationOfCategory( modeling_cat,
              rec( name := Concatenation( "Complexes category by cochains( ", Name( cat ), " )" ),
                   category_filter := IsComplexesCategoryByCochains,
                   category_object_filter := IsCochainComplex,
                   category_morphism_filter := IsCochainMorphism,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_datum := morphism_datum,
                   morphism_constructor := morphism_constructor,
                   modeling_tower_object_constructor := modeling_tower_object_constructor,
                   modeling_tower_object_datum := modeling_tower_object_datum,
                   modeling_tower_morphism_constructor := modeling_tower_morphism_constructor,
                   modeling_tower_morphism_datum := modeling_tower_morphism_datum,
                   only_primitive_operations := true ) : FinalizeCategory := false, overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    coch_cat!.is_computable := true;
    
    SetUnderlyingCategory( coch_cat, cat );
    COMPLEXES_INSTALL_IDEMPOTENCY_TEST( coch_cat );
    if HasIsIdempotentCompleteCategory( cat ) and IsIdempotentCompleteCategory( cat ) then
        SetIsIdempotentCompleteCategory( coch_cat, true );
    fi;
    
    ADD_FUNCTIONS_OF_EQUALITIES_TO_COCHAIN_COMPLEX_CATEGORY( coch_cat );
    ADD_FUNCTIONS_OF_LINEARITY_TO_COCHAIN_COMPLEX_CATEGORY( coch_cat );
    ADD_FUNCTIONS_OF_HOMOMORPHISM_STRUCTURE_TO_COCHAIN_COMPLEX_CATEGORY( coch_cat );
    ADD_FUNCTIONS_OF_WELL_DEFINEDNESS_TO_COCHAIN_COMPLEX_CATEGORY( coch_cat );
    ADD_FUNCTIONS_OF_RANDOM_METHODS_TO_COCHAIN_COMPLEX_CATEGORY( coch_cat );
    
    if CAP_NAMED_ARGUMENTS.FinalizeCategory then
        Finalize( coch_cat );
    fi;
    
    return coch_cat;
    
end ) );



##
InstallGlobalFunction( ADD_FUNCTIONS_OF_LINEARITY_TO_COCHAIN_COMPLEX_CATEGORY,
  function( ch_cat )
    
    
    if HasIsLinearCategoryOverCommutativeRing( ch_cat ) then
        
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( ch_cat,
          function( ch_cat, r, phi )
            local cat;
            
            cat := UnderlyingCategory( ch_cat );
             
            return CreateComplexMorphism(
                        ch_cat,
                        Source( phi ),
                        ApplyMap( Morphisms( phi ), m -> MultiplyWithElementOfCommutativeSemiringForMorphisms( cat, r, m ) ),
                        Range( phi ) );
        
        end );
    
    fi;
    
end );

InstallGlobalFunction( ADD_FUNCTIONS_OF_EQUALITIES_TO_COCHAIN_COMPLEX_CATEGORY,
  function( ch_cat )
    
    AddIsEqualForObjects( ch_cat,
      function ( ch_cat, B, C )
        local cat, lC, uC;
        
        cat := UnderlyingCategory( ch_cat );
        
        if IsIdenticalObj( B, C ) then
          return true;
        fi;
        
        lC := Minimum( LowerBound( B ), LowerBound( C ) );
        uC := Maximum( UpperBound( B ), UpperBound( C ) );
        
        return ForAll( [ lC .. uC ], i -> IsEqualForObjects( cat, B[i], C[i] ) ) and
                  ForAll( [ lC .. uC ], i -> IsEqualForMorphisms( cat, B^i, C^i ) );
        
    end );
    
    AddIsEqualForMorphisms( ch_cat,
      function ( ch_cat, phi, psi )
        local cat, l, u;
        
        cat := UnderlyingCategory( ch_cat );
        
        if IsIdenticalObj( phi, psi ) then
          return true;
        fi;
        
        l := Minimum( LowerBound( phi ), LowerBound( psi ) );
        u := Maximum( UpperBound( phi ), UpperBound( psi ) );
        
        return IsEqualForObjects( ch_cat, Source( phi ), Source( psi ) ) and
                  IsEqualForObjects( ch_cat, Range( phi ), Range( phi ) ) and
                      ForAll( [ l .. u ], i -> IsEqualForMorphisms( cat, phi[i], psi[i] ) );
        
    end );
    
    AddIsCongruentForMorphisms( ch_cat,
      function ( ch_cat, phi, psi )
        local cat, l, u;
        
        cat := UnderlyingCategory( ch_cat );
        
        if IsIdenticalObj( phi, psi ) then
          return true;
        fi;
        
        l := Minimum( LowerBound( phi ), LowerBound( psi ) );
        u := Maximum( UpperBound( phi ), UpperBound( psi ) );
        
        return IsEqualForObjects( ch_cat, Source( phi ), Source( psi ) ) and
                  IsEqualForObjects( ch_cat, Range( phi ), Range( phi ) ) and
                      ForAll( [ l .. u ], i -> IsCongruentForMorphisms( cat, phi[i], psi[i] ) );
        
    end );

end );
##
InstallGlobalFunction( ADD_FUNCTIONS_OF_WELL_DEFINEDNESS_TO_COCHAIN_COMPLEX_CATEGORY,
  function( ch_cat )
    
    AddIsWellDefinedForObjects( ch_cat,
      function( ch_cat, C )
        
        return ForAll( [ LowerBound( C ) .. UpperBound( C ) ], i -> IsWellDefined( C[i] ) and
                  IsWellDefined( C^i ) and
                    IsZeroForMorphisms( PreCompose( C^i, C^(i+1) ) ) );
        
    end );
    
    AddIsWellDefinedForMorphisms( ch_cat,
      function( ch_cat, phi )
        local B, C;
        
        B := Source( phi );
        C := Range( phi );
        
        return IsWellDefinedForObjects( ch_cat, B ) and
                  IsWellDefinedForObjects( ch_cat, C ) and
                      ForAll( [ LowerBound( phi ) .. UpperBound( phi ) ], i -> IsCongruentForMorphisms( PreCompose( B^i, phi[ i + 1 ] ), PreCompose( phi[ i ], C^i ) ) );
    end );
    
end );

##
InstallGlobalFunction( ADD_FUNCTIONS_OF_RANDOM_METHODS_TO_COCHAIN_COMPLEX_CATEGORY,
  function( ch_cat )
    local range_cat;
    
    if CanCompute( UnderlyingCategory( ch_cat ), "RandomMorphismWithFixedSourceByList" ) then
      
      ##
      AddRandomObjectByList( ch_cat,
        
        function ( ch_cat, L )
          local cat, diffs, u, i, pi;
          
          if Length( L ) <> 3 or not ForAll( L{ [1,2] }, IsInt ) or not IsList( L[3] ) then
              Error("the input should be a list consisting of two integers and a list!\n");
          fi;
          
          cat := UnderlyingCategory( ch_cat );
          
          if L[1] > L[2] then
            
            return ZeroObject( ch_cat );
            
          else
            
            diffs := [ RandomMorphismWithFixedSourceByList( cat, ZeroObject( cat ) , L[3] ) ];
            
            u := L[2] - L[1] + 1;

            for i in [ 2 .. u ] do
              
              pi := ValueGlobal( "WeakCokernelProjection" )( cat, diffs[i-1] );
              
              Add( diffs, PreCompose( cat, pi, RandomMorphismWithFixedSourceByList( cat, Range( pi ), L[3] ) ) );
              
            od;
            
            return CreateComplex( ch_cat, diffs, L[1] );
            
          fi;
          
      end );
    
    fi;
    
    if CanCompute( UnderlyingCategory( ch_cat ), "RandomMorphismWithFixedSourceByInteger" ) then
      
      ##
      AddRandomObjectByInteger( ch_cat,
        
        function ( ch_cat, n )
          local cat, diffs, i, pi;
          
          if IsNegInt( n ) then
            Error("the integer passed to 'RandomObjectByInteger' in ", Name( ch_cat ), " should be a non-negative integer!\n" );
          fi;
          
          cat := UnderlyingCategory( ch_cat );
          
          if n = 0 then
            
            return ZeroObject( ch_cat );
            
          else
            
            diffs := [ RandomMorphismByInteger( cat, 1 + Log2Int( n ) ) ];
            
            for i in [ 2 .. n ] do
              
              pi :=  ValueGlobal( "WeakCokernelProjection" )( cat, diffs[i-1] );
              
              Add( diffs, PreCompose( cat, pi, RandomMorphismWithFixedSourceByInteger( cat, Range( pi ), 1 + Log2Int( n ) ) ) );
              
            od;
            
            return CreateComplex( ch_cat, diffs, -Int( n/2 ) );
            
          fi;
          
      end );
    
    fi;
    
    if HasRangeCategoryOfHomomorphismStructure( ch_cat ) then
      
      range_cat := RangeCategoryOfHomomorphismStructure( ch_cat );
      
      if CanCompute( range_cat, "RandomMorphismWithFixedSourceAndRangeByList" ) then
        
        ##
        AddRandomMorphismWithFixedSourceAndRangeByList( ch_cat,
          
          function ( ch_cat, S, R, L )
            local range_cat, hom_SR, distinguished_object, ell;
            
            range_cat := RangeCategoryOfHomomorphismStructure( ch_cat );
            
            hom_SR := HomomorphismStructureOnObjects( ch_cat, S, R );
            
            distinguished_object := DistinguishedObjectOfHomomorphismStructure( ch_cat );
            
            ell := RandomMorphismWithFixedSourceAndRangeByList( range_cat, distinguished_object, hom_SR, L );
            
            return InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( ch_cat, S, R, ell );
            
        end );
        
      fi;
      
      if CanCompute( range_cat, "RandomMorphismWithFixedSourceAndRangeByInteger" ) then
      
        ##
        AddRandomMorphismWithFixedSourceAndRangeByInteger( ch_cat,
          
          function ( ch_cat, S, R, n )
            local range_cat, hom_SR, distinguished_object, ell;
            
            range_cat := RangeCategoryOfHomomorphismStructure( ch_cat );
            
            hom_SR := HomomorphismStructureOnObjects( ch_cat, S, R );
            
            distinguished_object := DistinguishedObjectOfHomomorphismStructure( ch_cat );
            
            ell := RandomMorphismWithFixedSourceAndRangeByInteger( range_cat, distinguished_object, hom_SR, n );
            
            return InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( ch_cat, S, R, ell );
            
        end );
        
      fi;
      
    fi;
    
end );

##
InstallMethod( ComplexesCategoryByChains,
        "for a CAP category",
        [ IsCapCategory ],
        
  FunctionWithNamedArguments(
  [
    [ "overhead", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, cat )
    local object_constructor, object_datum, morphism_constructor, morphism_datum, coch_cat, modeling_tower_object_constructor, modeling_tower_object_datum, modeling_tower_morphism_constructor, modeling_tower_morphism_datum, ch_cat, category_filter, category_object_filter, category_morphism_filter, only_primitive_operations;
    
    ##
    object_constructor := { ch_cat, datum } -> CreateCapCategoryObjectWithAttributes( ch_cat,
                                                            Objects, datum[1],
                                                            Differentials, datum[2],
                                                            LowerBound, datum[3],
                                                            UpperBound, datum[4] );

    
    ##
    object_datum := { ch_cat, o } -> NTuple( 4, Objects( o ), Differentials( o ), LowerBound( o ), UpperBound( o ) );
    
    ##
    morphism_constructor := { ch_cat, S, datum, R } -> CreateCapCategoryMorphismWithAttributes( ch_cat,
                                                            S, R,
                                                            Morphisms, datum );
    
    ##
    morphism_datum := { ch_cat, m } -> Morphisms( m );
    
    ## building the categorical tower
    
    coch_cat := ComplexesCategoryByCochains( cat : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    ## from the raw object data to the object in the highest stage of the tower
    modeling_tower_object_constructor :=
      function( ch_cat, datum )
        local coch_cat;
        
        coch_cat := ModelingCategory( ch_cat );
        
        return CreateComplex( coch_cat, Reflection( datum[1] ), Reflection( datum[2] ), -datum[4], -datum[3] );
        
    end;
    
    ## from the object in the highest stage of the tower to the raw object datum
    modeling_tower_object_datum :=
      function( ch_cat, obj )
        
        return [ Reflection( Objects( obj ) ), Reflection( Differentials( obj ) ), -UpperBound( obj ), -LowerBound( obj ) ];
        
    end;
    
    ## from the raw morphism datum to the morphism in the highest stage of the tower
    modeling_tower_morphism_constructor :=
      function( ch_cat, source, datum, range )
        local coch_cat;
        
        coch_cat := ModelingCategory( ch_cat );
        
        return CreateComplexMorphism( coch_cat, source, Reflection( datum ), range );
        
    end;
    
    ## from the morphism in the highest stage of the tower to the raw morphism datum
    modeling_tower_morphism_datum :=
      function( ch_cat, mor )
        
        return Reflection( Morphisms( mor ) );
        
    end;
    
    ##
    ch_cat :=
      ReinterpretationOfCategory( coch_cat,
              rec( name := Concatenation( "Complexes category by chains( ", Name( cat ), " )" ),
                   category_filter := IsComplexesCategoryByChains,
                   category_object_filter := IsChainComplex,
                   category_morphism_filter := IsChainMorphism,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_datum := morphism_datum,
                   morphism_constructor := morphism_constructor,
                   modeling_tower_object_constructor := modeling_tower_object_constructor,
                   modeling_tower_object_datum := modeling_tower_object_datum,
                   modeling_tower_morphism_constructor := modeling_tower_morphism_constructor,
                   modeling_tower_morphism_datum := modeling_tower_morphism_datum,
                   only_primitive_operations := true ) : FinalizeCategory := false, overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    SetUnderlyingCategory( ch_cat, cat );
    COMPLEXES_INSTALL_IDEMPOTENCY_TEST( ch_cat );
    if HasIsIdempotentCompleteCategory( cat ) and IsIdempotentCompleteCategory( cat ) then
        SetIsIdempotentCompleteCategory( ch_cat, true );
    fi;
     
    ## random methods by lists
    ##
    if CanCompute( coch_cat, "RandomObjectByList" ) then
    
      AddRandomObjectByList( ch_cat,
        
        { ch_cat, L } -> ObjectConstructor( ch_cat, modeling_tower_object_datum( ch_cat, RandomObjectByList( ModelingCategory( ch_cat ), [ -L[2], -L[1], L[3] ] ) ) )
      );
    
    fi;
    
    if CanCompute( coch_cat, "RandomMorphismWithFixedSourceAndRangeByList" ) then
      
      AddRandomMorphismWithFixedSourceAndRangeByList( ch_cat,
        { ch_cat, S, R, L } -> MorphismConstructor(
                                  ch_cat,
                                  S,
                                  modeling_tower_morphism_datum(
                                      ch_cat,
                                      RandomMorphismWithFixedSourceAndRangeByList(
                                          ModelingCategory( ch_cat ),
                                          modeling_tower_object_constructor( ch_cat, ObjectDatum( S ) ),
                                          modeling_tower_object_constructor( ch_cat, ObjectDatum( R ) ),
                                          L ) ),
                                  R ) );
    fi;
    ##
    ##########################
    
    Finalize( ch_cat );
    
    return ch_cat;
    
end ) );


BindGlobal( "COMPLEXES_DIFFERENTIAL_STEP", function( K )
    if IsComplexesCategoryByChains( K ) then
        return -1;
    fi;
    return 1;
end );

# Restrict the differential using the supplied degreewise inclusions and
# projections. Both strict idempotent splitting and cancellation already
# know these maps, so neither needs to split a second projector.
BindGlobal( "COMPLEXES_BOUNDED_RETRACT", function( cat, X, parts, restrict )
    local lo, hi, step, start, diffs, Y;
    lo := LowerBound( X );
    hi := UpperBound( X );
    if lo = hi then
        Y := CreateComplex( cat, Source( parts[1][1] ), lo );
    else
        step := COMPLEXES_DIFFERENTIAL_STEP( cat );
        start := Maximum( lo, lo-step );
        diffs := List( [ start .. start + hi - lo - 1 ], j ->
            restrict( parts[j-lo+1][1], X^j, parts[j+step-lo+1][2] ) );
        Y := CreateComplex( cat, diffs, start );
    fi;
    return [ CreateComplexMorphism( cat, Y, List( parts, s -> s[1] ), lo, X ),
             CreateComplexMorphism( cat, X, List( parts, s -> s[2] ), lo, Y ) ];
end );

# A strict projector commutes with the differential. Restrict it to the
# retract in each degree, sharing the same splittings across all three maps.
AddDerivationToCAP( IdempotentSplitting,
    "Split a strict projector degreewise and restrict the differential",
    [ [ IdempotentSplitting, 2, UnderlyingCategory ], [ PreCompose, 4, UnderlyingCategory ] ],
  function ( cat, e )
    local base, X, step, parts, Y;

    base := UnderlyingCategory( cat );
    X := Source( e );
    step := COMPLEXES_DIFFERENTIAL_STEP( cat );

    parts := AsZFunction( j -> IdempotentSplitting( base, e[j] ) );
    Y := CreateComplex( cat, j -> Source( parts[j][1] ),
        j -> PreCompose( base, parts[j][1], PreCompose( base, X^j, parts[j+step][2] ) ),
        LowerBound( X ), UpperBound( X ) );
    return [ CreateComplexMorphism( cat, Y, j -> parts[j][1], X ),
             CreateComplexMorphism( cat, X, j -> parts[j][2], Y ) ];
end : CategoryFilter := IsComplexesCategory,
      CategoryGetters := rec( base := UnderlyingCategory ) );

# A partial splitter must succeed in every degree before returning a pair.
# Only a total splitter can safely defer these computations indefinitely.
AddDerivationToCAP( IdempotentSplittingOrFail,
    "Try to split a bounded projector degreewise",
    [ [ IdempotentSplittingOrFail, 2, UnderlyingCategory ], [ PreCompose, 4, UnderlyingCategory ] ],
  function ( cat, e )
    local base, X, lo, hi, parts, j, s;

    base := UnderlyingCategory( cat );
    X := Source( e );
    lo := LowerBound( X );
    hi := UpperBound( X );
    if hi < lo then
        return [ e, e ];
    elif not IsInt( lo ) or not IsInt( hi ) then
        return fail;
    fi;

    parts := [ ];
    for j in [ lo .. hi ] do
        s := IdempotentSplittingOrFail( base, e[j] );
        if s = fail then
            return fail;
        fi;
        Add( parts, s );
    od;

    # Keep both compositions visible to CAP's derivation analysis.
    return COMPLEXES_BOUNDED_RETRACT( cat, X, parts,
        { i, d, p } -> PreCompose( base, i, PreCompose( base, d, p ) ) );
end : CategoryFilter := IsComplexesCategory,
      CategoryGetters := rec( base := UnderlyingCategory ) );
