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
# inside Hom(X,SX), or dually Hom(S^-1 X,X), in the derived category.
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

BindGlobal( "INSTALL_DERIVED_AR_TRIANGLES", function( D, C, bound )
    local K, image, triangle;
    K := UnderlyingCategory( D );
    if not FC_AR_PRESHEAVES( C ) or not D!.is_computable or
       not ( HasIsKrullSchmidtCategory( D ) and IsKrullSchmidtCategory( D ) ) or
       not CanCompute( K, "IsIndecomposableObjectOrFail" ) or
       not CanCompute( K, "BasisOfJacobsonRadicalOfEndomorphismAlgebra" ) or
       not CanCompute( K, "BasisOfSolutionsOfHomogeneousLinearSystemInLinearCategory" ) or
       not CanCompute( C, "EpimorphismFromProjectiveCoverObject" ) or
       not CanCompute( C, "MonomorphismIntoInjectiveEnvelopeObject" ) or
       not DERIVED_AR_FINITE_DIMENSION( C, bound ) then
        return;
    fi;

    # Derive the two Nakayama functors only on demand.
    image := FunctionWithCache( function( ending )
        local B;
        B := AssociatedCategoryOfCoPreSheaves( C );
        if ending then
            return LeftDerivedFunctorByCochains( PreCompose(
                IsbellLeftAdjoint( C, B ), NakayamaRightAdjoint( B, C ) ) );
        fi;
        return RightDerivedFunctorByCochains( PreCompose(
            NakayamaLeftAdjoint( C, B ), IsbellRightAdjoint( B, C ) ) );
    end );

    triangle := function( X, ending )
        local delta, T;
        if IsZeroForObjects( D, X ) or IsIndecomposableObjectOrFail( D, X ) <> true then
            return fail;
        fi;
        delta := DERIVED_AR_BOUNDARY( D, X, ApplyFunctor( image( ending ), X ), ending );
        if IsIdenticalObj( delta, fail ) then
            return fail;
        fi;
        T := StandardExactTriangle( delta );
        if ending then
            T := InverseRotation( InverseRotation( T ) );
        fi;
        return [ T^0, T^1, T^2 ];
    end;
    SetIsCategoryWithRightSerreDuality( D, true );
    SetIsCategoryWithLeftSerreDuality( D, true );
    # The unqualified minimal almost split operations require a
    # total indecomposability test. Keep the partial route otherwise.
    if CanCompute( K, "IsIndecomposableObject" ) then
        SetIsCategoryWithRightAlmostSplitMorphisms( D, true );
        SetIsCategoryWithLeftAlmostSplitMorphisms( D, true );
    fi;
    AddAuslanderReitenTriangleEndingInOrFail( D, { D, X } -> triangle( X, true ) );
    AddAuslanderReitenTriangleStartingInOrFail( D, { D, X } -> triangle( X, false ) );
end );
