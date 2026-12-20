# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Implementations
#

BindGlobal( "DERIVED_ADDITIVE_YONEDA", function( C )
    local Y;
    Y := ExtendFunctorToAdditiveClosureOfSource( YonedaEmbeddingOfSourceCategory( C ) );
    Y := ExtendFunctorToHomotopyCategoriesByCochains( Y );
    return PreCompose( Y, LocalizationFunctor( RangeOfFunctor( Y ) ) );
end );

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
    
    Y := DERIVED_ADDITIVE_YONEDA( PSh );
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

InstallMethod( PerfectYonedaEquivalence, [ IsPreSheafCategory ], function( C )
    local A, F;
    A := Source( C );
    if not ( IsPreSheafCategoryOfFpEnrichedCategory( C ) and IsFpAlgebroid( A )
        and HasIsAdmissibleAlgebroid( A ) and IsAdmissibleAlgebroid( A )
        and IsCategoryOfRows( Target( C ) ) ) then
        Error( "expected presheaves of rows on a certified admissible algebroid" );
    fi;
    F := RestrictFunctorToFullSubcategoryOfRange( DERIVED_ADDITIVE_YONEDA( C ), PerfectDerivedCategory( C ) );
    SetShiftComparisonByComponents( F, { S, X, T } -> IdentityMorphism( S ) );
    return F;
end );

InstallMethod( InversePerfectYonedaEquivalence, [ IsPreSheafCategory ], function( C )
    local G, P, E, H;
    # Check the hypotheses before requesting the inverse on projectives.
    PerfectYonedaEquivalence( C );
    G := InversePerfectDerivedEquivalence( C );
    P := DefiningCategory( RangeOfFunctor( G ) );
    E := EquivalenceFromFullSubcategoryOfProjectivesObjectsIntoAdditiveClosureOfSource( C );
    if not IsIdenticalObj( P, SourceOfFunctor( E ) ) then
        E := PreCompose( RestrictFunctorToFullSubcategoryOfRange(
            InclusionFunctor( P ), SourceOfFunctor( E ) ), E );
    fi;
    E := ExtendFunctorToHomotopyCategoriesByCochains( E );
    H := PreCompose( G, E );
    SetShiftComparisonByComponents( H, { S, X, T } ->
        ApplyFunctor( E, CommutativityNaturalTransformationWithShiftFunctor( G )( X ) ) );
    return H;
end );

# The cover of a projective is invertible. Its summands need not occur
# in the order of the original formal sum. Recover the change of basis
# by applying inverse Yoneda to each entry of the inverse cover.
InstallMethod( UnitOfPerfectYonedaEquivalence, [ IsPreSheafCategory ], function( C )
    local F, G, K, Y, J, unit, component;
    F := PerfectYonedaEquivalence( C );
    G := InversePerfectYonedaEquivalence( C );
    K := SourceOfFunctor( F );
    Y := YonedaEmbeddingOfSourceCategory( C );
    J := IsomorphismFromImageOfYonedaEmbeddingOfSourceIntoSource( C );
    component := function( S, T )
        local src, dst, p, inc, pr;
        src := List( ObjectList( S ), x -> ApplyFunctor( Y, x ) );
        if IsEmpty( src ) then
            return ZeroMorphism( S, T );
        fi;
        dst := List( ObjectList( T ), x -> ApplyFunctor( Y, x ) );
        p := Inverse( EpimorphismFromProjectiveCoverObject( DirectSum( src ) ) );
        inc := List( [ 1 .. Length( src ) ], i ->
            InjectionOfCofactorOfDirectSumWithGivenDirectSum( src, i, Source( p ) ) );
        pr := List( [ 1 .. Length( dst ) ], i ->
            ProjectionInFactorOfDirectSumWithGivenDirectSum( dst, i, Range( p ) ) );
        return AdditiveClosureMorphism( S, List( inc, i -> List( pr, j ->
            ApplyFunctor( J, AsSubcategoryCell( SourceOfFunctor( J ), PreCompose( [ i, p, j ] ) ) ) ) ), T );
    end;
    unit := NaturalTransformation( "Additive Yoneda unit", IdentityFunctor( K ), PreCompose( F, G ) );
    AddNaturalTransformationFunction( unit, { S, X, T } ->
        CreateComplexMorphism( K, S, AsZFunction( i -> component( S[i], T[i] ) ), T ) );
    SetIsIsomorphism( unit, true );
    return unit;
end );

InstallMethod( CounitOfPerfectYonedaEquivalence, [ IsPreSheafCategory ], function( C )
    local F, G, P, D, K, L, counit;
    F := PerfectYonedaEquivalence( C );
    G := InversePerfectYonedaEquivalence( C );
    P := RangeOfFunctor( F );
    D := AmbientCategory( P );
    K := UnderlyingCategory( D );
    L := LocalizationFunctor( K );
    counit := NaturalTransformation( "Yoneda projective augmentation", PreCompose( G, F ), IdentityFunctor( P ) );
    AddNaturalTransformationFunction( counit, function( S, X, T )
        local q, p;
        q := PerfectAugmentation( UnderlyingCell( X ) );
        p := CreateComplexMorphism( K, UnderlyingCell( UnderlyingCell( S ) ),
            AsZFunction( i -> EpimorphismFromProjectiveCoverObject( Source( q )[i] ) ), Source( q ) );
        return AsSubcategoryCell( S, ApplyFunctor( L, PreCompose( p, q ) ), T );
    end );
    SetIsIsomorphism( counit, true );
    return counit;
end );

# Exact equivalences preserve almost vanishing maps. Completing just
# this map avoids resolving the entire middle term of the roof triangle.
BindGlobal( "TRANSPORTED_YONEDA_BOUNDARY", function( C, X, ending )
    local F, G, P, K, t, u, delta;
    F := PerfectYonedaEquivalence( C );
    P := RangeOfFunctor( F );
    K := SourceOfFunctor( F );
    if not IsIdenticalObj( K, CapCategory( X ) ) then
        Error( "expected a complex over the additive closure of the source" );
    fi;
    if ending and CanCompute( P, "AuslanderReitenTriangleEndingInOrFail" ) then
        t := AuslanderReitenTriangleEndingInOrFail( P, ApplyFunctor( F, X ) );
    elif not ending and CanCompute( P, "AuslanderReitenTriangleStartingInOrFail" ) then
        t := AuslanderReitenTriangleStartingInOrFail( P, ApplyFunctor( F, X ) );
    else
        return fail;
    fi;
    if IsIdenticalObj( t, fail ) then
        return fail;
    fi;
    G := InversePerfectYonedaEquivalence( C );
    u := UnitOfPerfectYonedaEquivalence( C )( X );
    if ending then
        delta := PreCompose( [ u, ApplyFunctor( G, t[3] ),
            CommutativityNaturalTransformationWithShiftFunctor( G )( Source( t[1] ) ) ] );
    else
        delta := PreCompose( ApplyFunctor( G, t[1] ), Inverse( u ) );
    fi;
    return delta;
end );

BindGlobal( "PERFECT_YONEDA_AR_TRIANGLE", function( C, X, ending )
    local K, delta, T, a, b, d, M, i, p;
    K := CapCategory( X );
    # Retain transport for categories certified with a larger global
    # dimension bound. A decomposable input needs no second attempt.
    if IsIdenticalObj( MatrixNakayamaFunctorOrFail( C ), fail ) then
        delta := TRANSPORTED_YONEDA_BOUNDARY( C, X, ending );
    elif ending then
        delta := MatrixAlmostVanishingMorphismOrFail( C, X );
    else
        delta := InverseMatrixAlmostVanishingMorphismOrFail( C, X );
    fi;
    if IsIdenticalObj( delta, fail ) then
        return fail;
    fi;
    T := StandardExactTriangle( delta );
    if ending then
        T := InverseRotation( InverseRotation( T ) );
        a := T^0;
        b := T^1;
        d := T^2;
    else
        a := T^1;
        b := T^2;
        d := T^0;
    fi;
    M := Range( a );
    if CanCompute( K, "SimplifyObject_IsoToInputObject" ) then
        i := SimplifyObject_IsoToInputObject( M, 1 );
        p := SimplifyObject_IsoFromInputObject( M, 1 );
        a := PreCompose( a, p );
        b := PreCompose( i, b );
    fi;
    if ending then
        return [ a, b, d ];
    fi;
    return [ d, a, b ];
end );

InstallMethod( PerfectYonedaTriangleEndingInOrFail, [ IsPreSheafCategory, IsHomotopyCategoryObject ],
    { C, X } -> PERFECT_YONEDA_AR_TRIANGLE( C, X, true ) );
InstallMethod( PerfectYonedaTriangleStartingInOrFail, [ IsPreSheafCategory, IsHomotopyCategoryObject ],
    { C, X } -> PERFECT_YONEDA_AR_TRIANGLE( C, X, false ) );
InstallMethod( PerfectYonedaAuslanderReitenComponent, [ IsPreSheafCategory, IsHomotopyCategoryObject, IsInt ],
    { C, X, depth } -> AuslanderReitenComponent( X, depth,
        { Y, ending } -> PERFECT_YONEDA_AR_TRIANGLE( C, Y, ending ) ) );
