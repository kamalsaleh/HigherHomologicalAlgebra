# SPDX-License-Identifier: GPL-2.0-or-later

# For an admissible algebroid the vertex simples are exhaustive.
# A surviving syzygy after the chosen bound is inconclusive.
BindGlobal( "DERIVED_AR_FINITE_DIMENSION", function( C, bound )
    local modules, i;
    modules := SimpleObjects( C );
    if bound = fail then
        bound := Length( modules );
    fi;
    for i in [ 0 .. bound ] do
        modules := List( modules, M -> KernelObject( C, EpimorphismFromProjectiveCoverObject( C, M ) ) );
        modules := Filtered( modules, M -> not IsZeroForObjects( C, M ) );
        if IsEmpty( modules ) then
            return true;
        fi;
    od;
    return false;
end );

# Under Serre duality a nonzero functional on End(X)/rad End(X)
# corresponds to an almost vanishing map. Compute the annihilator
# inside Hom(X,SX), or dually Hom(S^-1 X,X), in either Hom-finite model.
BindGlobal( "DERIVED_AR_BOUNDARY", function( D, X, Y, ending )
    local rad, id, left, right, solutions, basis;
    rad := BasisOfJacobsonRadicalOfEndomorphismAlgebra( D, X );
    if IsEmpty( rad ) then
        if ending then
            basis := BasisOfExternalHom( D, X, Y );
        else
            basis := BasisOfExternalHom( D, Y, X );
        fi;
        if IsEmpty( basis ) then
            return fail;
        fi;
        return basis[1];
    fi;
    id := IdentityMorphism( D, Y );
    left := List( rad, a -> [ a ] );
    right := List( rad, a -> [ id ] );
    if ending then
        solutions := BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory( D, left, right );
    else
        solutions := BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory( D, right, left );
    fi;
    if IsEmpty( solutions ) then
        return fail;
    fi;
    return solutions[1][1];
end );

# In a good truncation of the lazy projective resolution only the
# bottom term can fail to be projective. Its projectivity certifies
# a bounded projective representative. Dualize for a starting triangle.
# Failure at a finite cutoff says nothing about larger cutoffs.
BindGlobal( "DERIVED_AR_MODEL_OR_FAIL", function( K, X, ending, depth )
    local C, l, u, Y, opposite, T;
    C := DefiningCategory( K );
    l := LowerBound( X );
    u := UpperBound( X );
    if not IsInt( l ) or not IsInt( u ) then
        return fail;
    fi;
    if ending then
        T := DERIVED_PROJECTIVE_CERTIFICATE( X, depth );
        if IsIdenticalObj( T, fail ) then
            return fail;
        fi;
        return Source( T );
    fi;
    if ForAll( [ l .. u ], i -> IsInjective( C, X[i] ) ) then
        return X;
    fi;
    Y := AsComplexOverOppositeCategory( UnderlyingCell( X ) );
    opposite := HomotopyCategoryByCochains( UnderlyingCategory( CapCategory( Y ) ) );
    T := Source( DERIVED_FINITE_AUGMENTATION( ObjectConstructor( opposite, Y ), -u - depth ) );
    T := ObjectConstructor( K, AsComplexOverOppositeCategory( UnderlyingCell( T ) ) );
    if IsInjective( C, T[u + depth] ) then
        return T;
    fi;
    return fail;
end );

BindGlobal( "DERIVED_NAKAYAMA_ON_TERMS", function( C, ending )
    local B;
    B := AssociatedCategoryOfCoPreSheaves( C );
    if ending then
        return PreCompose( IsbellLeftAdjoint( C, B ), NakayamaRightAdjoint( B, C ) );
    fi;
    return PreCompose( NakayamaLeftAdjoint( C, B ), IsbellRightAdjoint( B, C ) );
end );

BindGlobal( "INSTALL_DERIVED_AR_TRIANGLES", function( D, C, bound, depth )
    local K, finite, image, triangle;
    K := UnderlyingCategory( D );
    if not FC_AR_PRESHEAVES( C ) or not D!.is_computable or
       not ( HasIsKrullSchmidtCategory( D ) and IsKrullSchmidtCategory( D ) ) or
       not CanCompute( K, "IsIndecomposableObjectOrFail" ) or
       not CanCompute( K, "BasisOfJacobsonRadicalOfEndomorphismAlgebra" ) or
       not CanCompute( K, "BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory" ) or
       not CanCompute( C, "EpimorphismFromProjectiveCoverObject" ) or
       not CanCompute( C, "MonomorphismIntoInjectiveEnvelopeObject" ) then
        return;
    fi;

    finite := DERIVED_AR_FINITE_DIMENSION( C, bound );
    if not finite then
        if not CanCompute( C, "IsProjective" ) or not CanCompute( C, "IsInjective" ) then
            return;
        fi;
        if depth = fail then
            depth := Length( SimpleObjects( C ) );
        elif not IsPosInt( depth ) then
            Error( "ARResolutionBound must be a positive integer" );
        fi;
    fi;

    # On a certified representative apply Nakayama degreewise.
    # Only use the unrestricted resolution functors after a global certificate.
    image := FunctionWithCache( function( ending )
        local F;
        F := DERIVED_NAKAYAMA_ON_TERMS( C, ending );
        if not finite then
            return ExtendFunctorToHomotopyCategoriesByCochains( F );
        elif ending then
            return LeftDerivedFunctorByCochains( F );
        fi;
        return RightDerivedFunctorByCochains( F );
    end );

    triangle := function( X, ending )
        local Y, model, delta, T;
        if IsZeroForObjects( D, X ) or IsIndecomposableObjectOrFail( D, X ) <> true then
            return fail;
        fi;
        if finite then
            Y := ApplyFunctor( image( ending ), X );
        else
            if ending and HasPerfectAugmentation( X ) then
                model := Source( PerfectAugmentation( X ) );
            else
                model := DERIVED_AR_MODEL_OR_FAIL( K, UnderlyingCell( X ), ending, depth );
            fi;
            if IsIdenticalObj( model, fail ) then
                return fail;
            fi;
            Y := ObjectConstructor( D, ApplyFunctor( image( ending ), model ) );
        fi;
        delta := DERIVED_AR_BOUNDARY( D, X, Y, ending );
        if IsIdenticalObj( delta, fail ) then
            return fail;
        fi;
        T := StandardExactTriangle( delta );
        if ending then
            T := InverseRotation( InverseRotation( T ) );
        fi;
        return [ T^0, T^1, T^2 ];
    end;
    if finite then
        SetIsCategoryWithRightSerreDuality( D, true );
        SetIsCategoryWithLeftSerreDuality( D, true );
    fi;
    # The unqualified minimal almost split operations require a
    # total indecomposability test. Keep the partial route otherwise.
    if finite and CanCompute( K, "IsIndecomposableObject" ) then
        SetIsCategoryWithRightAlmostSplitMorphisms( D, true );
        SetIsCategoryWithLeftAlmostSplitMorphisms( D, true );
    fi;
    AddAuslanderReitenTriangleEndingInOrFail( D, { D, X } -> triangle( X, true ) );
    AddAuslanderReitenTriangleStartingInOrFail( D, { D, X } -> triangle( X, false ) );
end );

# Yoneda identifies formal sums with projectives. On a self-injective
# algebra Nakayama and its inverse already preserve these terms.
# Otherwise resolve AFTER Nakayama and BEFORE inverse Nakayama.
BindGlobal( "MATRIX_NAKAYAMA_FUNCTOR", function( C, ending )
    local Y, N, E, P, F, H, I, self;
    if not FC_AR_PRESHEAVES( C ) or not IsCategoryOfRows( Target( C ) ) then
        return fail;
    fi;
    self := ForAll( SimpleObjects( C ), x ->
        IsInjective( C, Source( EpimorphismFromProjectiveCoverObject( C, x ) ) ) );
    if not self and not DERIVED_AR_FINITE_DIMENSION( C, fail ) then
        return fail;
    fi;
    Y := ExtendFunctorToAdditiveClosureOfSource( YonedaEmbeddingOfSourceCategory( C ) );
    N := DERIVED_NAKAYAMA_ON_TERMS( C, ending );
    P := FullSubcategoryOfProjectiveObjects( C : is_additive := true );
    E := EquivalenceFromFullSubcategoryOfProjectivesObjectsIntoAdditiveClosureOfSource( C );
    H := ExtendFunctorToHomotopyCategoriesByCochains;
    if self then
        F := RestrictFunctorToFullSubcategoryOfRange( PreCompose( Y, N ), P );
        return H( PreCompose( F, E ) );
    elif ending then
        F := H( PreCompose( Y, N ) );
        return PreCompose( PreCompose( F, LocalizationFunctorByProjectiveObjects( RangeOfFunctor( F ) ) ), H( E ) );
    fi;
    I := FullSubcategoryOfInjectiveObjects( C : is_additive := true );
    F := RestrictFunctorToFullSubcategoryOfRange( PreCompose( InclusionFunctor( I ), N ), P );
    return PreCompose( PreCompose( H( Y ), LocalizationFunctorByInjectiveObjects(
        HomotopyCategoryByCochains( C ) ) ), H( PreCompose( F, E ) ) );
end );

InstallMethod( MatrixNakayamaFunctorOrFail, [ IsPreSheafCategory ],
    C -> MATRIX_NAKAYAMA_FUNCTOR( C, true ) );
InstallMethod( InverseMatrixNakayamaFunctorOrFail, [ IsPreSheafCategory ],
    C -> MATRIX_NAKAYAMA_FUNCTOR( C, false ) );

BindGlobal( "MATRIX_AR_BOUNDARY", function( C, X, ending )
    local K, N, Y;
    K := CapCategory( X );
    if ending then
        N := MatrixNakayamaFunctorOrFail( C );
    else
        N := InverseMatrixNakayamaFunctorOrFail( C );
    fi;
    if IsIdenticalObj( N, fail ) or not IsIdenticalObj( SourceOfFunctor( N ), K )
        or IsZeroForObjects( K, X ) or IsIndecomposableObjectOrFail( K, X ) <> true then
        return fail;
    fi;
    Y := ApplyFunctor( N, X );
    if CanCompute( K, "SimplifyObject" ) then
        Y := SimplifyObject( Y, 1 );
    fi;
    return DERIVED_AR_BOUNDARY( K, X, Y, ending );
end );

InstallMethod( MatrixAlmostVanishingMorphismOrFail, [ IsPreSheafCategory, IsHomotopyCategoryObject ],
    { C, X } -> MATRIX_AR_BOUNDARY( C, X, true ) );
InstallMethod( InverseMatrixAlmostVanishingMorphismOrFail, [ IsPreSheafCategory, IsHomotopyCategoryObject ],
    { C, X } -> MATRIX_AR_BOUNDARY( C, X, false ) );
