# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Implementations
#

##
InstallMethod( EmbeddingIntoDerivedCategory,
          [ IsHomotopyCategory ],
  
  function( homotopy_cat )
    local add_closure, B, PSh, Y;
    
    add_closure := DefiningCategory( homotopy_cat );
    
    if not IsAdditiveClosureCategory( add_closure ) then
        TryNextMethod( );
    fi;
     
    B := UnderlyingCategory( add_closure );
    
    if not ( IsFpAlgebroid( B ) and HasRangeCategoryOfHomomorphismStructure( B ) ) then
        TryNextMethod( );
    fi;
    
    PSh := PreSheavesOfFpEnrichedCategory( B : overhead := false );
    
    Y := IsomorphismFromSourceIntoImageOfYonedaEmbeddingOfSource( PSh );
    
    Y := PreCompose( Y, InclusionFunctor( RangeOfFunctor( Y ) ) );
    
    Y := ExtendFunctorToAdditiveClosureOfSource( Y );
    
    Y := ExtendFunctorToHomotopyCategoriesByCochains( Y );
    
    Y := PreCompose( Y, LocalizationFunctor( RangeOfFunctor( Y ) ) );
    
    Y!.Name := "Embedding functor into derived category of presheaves";
    
    return Y;
    
end );

##
InstallMethod( EquivalenceOntoDerivedCategory,
          [ IsHomotopyCategory ],
  
  function( homotopy_cat )
    local Y;
    
    Y := EmbeddingIntoDerivedCategory( homotopy_cat );
    
    Y!.Name := "Equivalence functor onto derived category of presheaves";
    
    return Y;
    
end );

##
InstallMethod( HomFunctorOfStrongExceptionalSequence,
          [ IsCapFullSubcategory ],
  
  function ( seq )
    local cat, seq_oid, I, objs, gen_morphisms, PSh, H;
    
    cat := AmbientCategory( seq );
    
    seq_oid := AbstractionAlgebroid( seq );
    
    I := IsomorphismFromAbstractionAlgebroid( seq );
    
    objs := CallFuncListAtRuntime( SetOfObjects, [ seq_oid ] );

    objs := List( objs, o -> UnderlyingCell( ApplyFunctor( I, o ) ) );

    gen_morphisms := CallFuncListAtRuntime( SetOfGeneratingMorphisms, [ seq_oid ] );

    gen_morphisms := List( gen_morphisms, m -> UnderlyingCell( ApplyFunctor( I, m ) ) );
    
    PSh := PreSheavesOfFpEnrichedCategory( seq_oid : overhead := false );
    
    H := CapFunctor( "Hom(T,-) functor", cat, PSh );
    
    AddObjectFunction( H,
      function ( A )
        local images_of_objects, images_of_gen_morphisms;
        
        images_of_objects := List( objs, E -> HomomorphismStructureOnObjects( cat, E, A ) );
        images_of_gen_morphisms := List( gen_morphisms, m -> HomomorphismStructureOnMorphisms( cat, m, IdentityMorphism( A ) ) );
        
        return CreatePreSheafByValues( PSh, images_of_objects, images_of_gen_morphisms );
    end );
    
    AddMorphismFunction( H,
      function ( S, phi, R )
        local images_of_objects;
        
        images_of_objects := List( objs, E -> HomomorphismStructureOnMorphisms( cat, IdentityMorphism( E ), phi ) );
        
        return CreatePreSheafMorphismByValues( PSh, S, images_of_objects, R );
        
      end );
    
    return H;
    
end );

##
# Transport projective maps through the same equivalence as in the
# Happel example. It chooses the cover of each projective as its basis.
InstallMethod( ExceptionalSequenceFunctorOnProjectives, [ IsCapFullSubcategory ],
  function( seq )
    local PSh, E, I;
    PSh := RangeOfFunctor( HomFunctorOfStrongExceptionalSequence( seq ) );
    E := EquivalenceFromFullSubcategoryOfProjectivesObjectsIntoAdditiveClosureOfSource( PSh );
    I := PreCompose( IsomorphismFromAbstractionAlgebroid( seq ), InclusionFunctor( seq ) );
    return PreCompose( E, ExtendFunctorToAdditiveClosureOfSource( I ) );
end );

InstallMethodWithCache( ExceptionalPresentationOfPreSheaf, [ IsCapFullSubcategory, IsCapCategoryObject ],
  function( seq, F )
    local J, k, d;
    J := ExceptionalSequenceFunctorOnProjectives( seq );
    k := KernelEmbedding( EpimorphismFromProjectiveCoverObject( F ) );
    d := PreCompose( EpimorphismFromProjectiveCoverObject( Source( k ) ), k );
    return ApplyFunctor( J, AsSubcategoryCell( SourceOfFunctor( J ), d ) );
end );

InstallMethod( TensorProductFunctorOfStrongExceptionalSequence, [ IsCapFullSubcategory ],
  function( seq )
    local PSh, J, T;
    PSh := RangeOfFunctor( HomFunctorOfStrongExceptionalSequence( seq ) );
    J := ExceptionalSequenceFunctorOnProjectives( seq );
    T := CapFunctor( "-⊗T functor", PSh, AmbientCategory( seq ) );
    AddObjectFunction( T, F -> CokernelObject( ExceptionalPresentationOfPreSheaf( seq, F ) ) );
    AddMorphismFunction( T, function( S, alpha, R )
        local F, G, l;
        F := Source( alpha );
        G := Range( alpha );
        l := ProjectiveLift( PSh, PreCompose( EpimorphismFromProjectiveCoverObject( F ), alpha ),
            EpimorphismFromProjectiveCoverObject( G ) );
        return CokernelObjectFunctorialWithGivenCokernelObjects( S, ExceptionalPresentationOfPreSheaf( seq, F ),
            ApplyFunctor( J, AsSubcategoryCell( SourceOfFunctor( J ), l ) ), ExceptionalPresentationOfPreSheaf( seq, G ), R );
    end );
    return T;
end );

InstallMethod( CounitOfTensorHomAdjunction, [ IsCapFullSubcategory ],
  function( seq )
    local cat, T, H, projectives, epsilon;
    cat := AmbientCategory( seq );
    T := TensorProductFunctorOfStrongExceptionalSequence( seq );
    H := HomFunctorOfStrongExceptionalSequence( seq );
    projectives := IndecomposableProjectiveObjects( SourceOfFunctor( T ) );
    epsilon := NaturalTransformation( "Hom(T,-) ⊗ T => Id", PreCompose( H, T ), IdentityFunctor( cat ) );
    AddNaturalTransformationFunction( epsilon, function( S, A, R )
        local F, d, pi, generators, maps, epi;
        F := ApplyFunctor( H, A );
        d := ExceptionalPresentationOfPreSheaf( seq, F );
        pi := EpimorphismFromProjectiveCoverObject( F );
        generators := ProjectiveCoverObjectDataOfPreSheaf( Source( pi ) );
        maps := List( generators, function( iota )
            local j;
            j := Position( projectives, Source( iota ) );
            return InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
                seq!.Objects[j], A, ValuesOnAllObjects( PreCompose( iota, pi ) )[j] );
        end );
        epi := UniversalMorphismFromDirectSumWithGivenDirectSum( cat, List( maps, Source ), A, maps, Range( d ) );
        return CokernelColiftWithGivenCokernelObject( d, epi, S );
    end );
    return epsilon;
end );

InstallMethod( UnitOfTensorHomAdjunction, [ IsCapFullSubcategory ],
  function( seq )
    local T, H, PSh, projectives, eta;
    T := TensorProductFunctorOfStrongExceptionalSequence( seq );
    H := HomFunctorOfStrongExceptionalSequence( seq );
    PSh := SourceOfFunctor( T );
    projectives := IndecomposableProjectiveObjects( PSh );
    eta := NaturalTransformation( "Id => Hom(T, -⊗T)", IdentityFunctor( PSh ), PreCompose( T, H ) );
    AddNaturalTransformationFunction( eta, function( S, F, R )
        local pi, cover, projection, positions, summands, gens;
        pi := EpimorphismFromProjectiveCoverObject( F );
        cover := EpimorphismFromProjectiveCoverObject( Source( pi ) );
        projection := CokernelProjection( ExceptionalPresentationOfPreSheaf( seq, F ) );
        positions := List( ProjectiveCoverObjectDataOfPreSheaf( Source( pi ) ), i -> Position( projectives, Source( i ) ) );
        summands := List( positions, j -> seq!.Objects[j] );
        gens := ListN( [ 1 .. Length( positions ) ], positions, { i, j } ->
            CoverElementByIndecomposableProjectivePreSheaf( R,
                InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( PreCompose(
                    InjectionOfCofactorOfDirectSumWithGivenDirectSum( summands, i, Source( projection ) ), projection ) ), j ) );
        return ColiftAlongEpimorphism( PreCompose( cover, pi ),
            UniversalMorphismFromDirectSumWithGivenDirectSum( PSh, List( gens, Source ), R, gens, Source( cover ) ) );
    end );
    return eta;
end );

InstallMethod( UnitOfDerivedTensorHomAdjunction, [ IsCapFullSubcategory ],
    seq -> UnitOfDerivedAdjunctionByCochains( TensorProductFunctorOfStrongExceptionalSequence( seq ),
        HomFunctorOfStrongExceptionalSequence( seq ), UnitOfTensorHomAdjunction( seq ) ) );

InstallMethod( CounitOfDerivedTensorHomAdjunction, [ IsCapFullSubcategory ],
    seq -> CounitOfDerivedAdjunctionByCochains( TensorProductFunctorOfStrongExceptionalSequence( seq ),
        HomFunctorOfStrongExceptionalSequence( seq ), CounitOfTensorHomAdjunction( seq ) ) );
