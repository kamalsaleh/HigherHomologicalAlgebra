# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgOpposite, [ IsCapCategory and IsDgCategory ],
  function ( C )
    local O;
    # A separate category prevents unsigned dual operations from entering
    # the derivation graph for signed composition.
    O := CreateCapCategory( Concatenation( "DgOpposite( ", Name( C ), " )" ),
        IsDgOppositeCategory, IsDgOppositeObject, IsDgOppositeMorphism, IsCapCategoryTwoCell );
    SetDgOpposite( O, C );
    SetIsDgCategory( O, true );
    AddObjectConstructor( O, function ( O, X )
        if not IsIdenticalObj( CapCategory( X ), C ) then
            Error( "expected an object of the original category" );
        fi;
        return CreateCapCategoryObjectWithAttributes( O, DgOpposite, X );
    end );
    AddObjectDatum( O, { O, X } -> DgOpposite( X ) );
    AddMorphismConstructor( O, function ( O, X, f, Y )
        if not IsIdenticalObj( CapCategory( f ), C ) or Source( f ) <> DgOpposite( Y )
           or Range( f ) <> DgOpposite( X ) then
            Error( "expected a morphism with reversed endpoints" );
        fi;
        return CreateCapCategoryMorphismWithAttributes( O, X, Y, DgOpposite, f );
    end );
    AddMorphismDatum( O, { O, f } -> DgOpposite( f ) );
    AddIsEqualForObjects( O, { O, X, Y } -> IsEqualForObjects( C, DgOpposite( X ), DgOpposite( Y ) ) );
    AddIsEqualForMorphisms( O, { O, f, g } -> IsEqualForMorphisms( C, DgOpposite( f ), DgOpposite( g ) ) );
    AddIsCongruentForMorphisms( O, { O, f, g } -> IsCongruentForMorphisms( C, DgOpposite( f ), DgOpposite( g ) ) );
    if CanCompute( C, "IsWellDefinedForObjects" ) then
        AddIsWellDefinedForObjects( O, { O, X } -> IsWellDefinedForObjects( C, DgOpposite( X ) ) );
    fi;
    if CanCompute( C, "IsWellDefinedForMorphisms" ) then
        AddIsWellDefinedForMorphisms( O, { O, f } -> IsWellDefinedForMorphisms( C, DgOpposite( f ) ) );
    fi;
    if CanCompute( C, "SetOfObjectsOfCategory" ) then
        SetIsObjectFiniteCategory( O, true );
        AddSetOfObjectsOfCategory( O, O -> List( SetOfObjectsOfCategory( C ), DgOpposite ) );
    fi;
    AddIdentityMorphism( O, { O, X } -> DgOpposite( IdentityMorphism( C, DgOpposite( X ) ) ) );
    AddZeroMorphism( O, { O, X, Y } -> DgOpposite( ZeroMorphism( C, DgOpposite( Y ), DgOpposite( X ) ) ) );
    AddIsZeroForMorphisms( O, { O, f } -> IsZeroForMorphisms( C, DgOpposite( f ) ) );
    AddAdditionForMorphisms( O, { O, f, g } -> DgOpposite( DgOpposite( f ) + DgOpposite( g ) ) );
    AddAdditiveInverseForMorphisms( O, { O, f } -> DgOpposite( -DgOpposite( f ) ) );
    AddDegreeHullOfMorphism( O, { O, f } -> DegreeHullOfMorphism( C, DgOpposite( f ) ) );
    AddHomogeneousComponentOfMorphism( O, { O, f, n } ->
        DgOpposite( HomogeneousComponentOfMorphism( C, DgOpposite( f ), n ) ) );
    AddDifferentialOfMorphism( O, { O, f } -> DgOpposite( DifferentialOfMorphism( C, DgOpposite( f ) ) ) );
    AddPreCompose( O, function ( O, a, b )
        local f, g, term;
        f := DgOpposite( a );
        g := DgOpposite( b );
        term := function ( n )
            local p;
            p := HomogeneousComponentOfMorphism( C, f, n );
            if IsOddInt( n ) then
                return PreCompose( C, GradingInvolution( C, g ), p );
            fi;
            return PreCompose( C, g, p );
        end;
        return DgOpposite( SumOfMorphisms( C, Source( g ), List( NonZeroDegreesOfMorphism( C, f ), term ), Range( f ) ) );
    end );
    if HasIsLinearCategoryOverCommutativeRing( C ) and IsLinearCategoryOverCommutativeRing( C )
       and CanCompute( C, "MultiplyWithElementOfCommutativeSemiringForMorphisms" ) then
        SetIsLinearCategoryOverCommutativeRing( O, true );
        SetCommutativeSemiringOfLinearCategory( O, CommutativeSemiringOfLinearCategory( C ) );
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( O, { O, r, f } ->
            DgOpposite( MultiplyWithElementOfCommutativeSemiringForMorphisms( C, r, DgOpposite( f ) ) ) );
        if HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C )
           and IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C )
           and CanCompute( C, "BasisOfExternalHom" ) and CanCompute( C, "CoefficientsOfMorphism" ) then
            SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( O, true );
            if HasIsHomFiniteLinearCategory( C ) and IsHomFiniteLinearCategory( C ) then
                SetIsHomFiniteLinearCategory( O, true );
            fi;
            AddBasisOfExternalHom( O, { O, X, Y } ->
                List( BasisOfExternalHom( C, DgOpposite( Y ), DgOpposite( X ) ), DgOpposite ) );
            AddCoefficientsOfMorphism( O, { O, f } -> CoefficientsOfMorphism( C, DgOpposite( f ) ) );
        fi;
    fi;
    if CanCompute( C, "IsExactDgMorphism" ) then
        AddIsExactDgMorphism( O, { O, f } -> IsExactDgMorphism( C, DgOpposite( f ) ) );
    fi;
    if CanCompute( C, "WitnessForExactnessOfDgMorphismOrFail" ) then
        AddWitnessForExactnessOfDgMorphismOrFail( O, function ( O, f )
            local h;
            h := WitnessForExactnessOfDgMorphismOrFail( C, DgOpposite( f ) );
            if h = fail then
                return fail;
            fi;
            return DgOpposite( h );
        end );
    fi;
    Finalize( O );
    return O;
end );

InstallMethod( DgOpposite, [ IsCapCategoryObject ],
    X -> ObjectConstructor( DgOpposite( CapCategory( X ) ), X ) );
InstallMethod( DgOpposite, [ IsCapCategoryMorphism ],
    f -> MorphismConstructor( DgOpposite( Range( f ) ), f, DgOpposite( Source( f ) ) ) );

InstallMethod( DgOpposite, [ IsCapFunctor and IsDgFunctor ],
  function ( F )
    local G;
    G := CapFunctor( Concatenation( "DG opposite of ", Name( F ) ),
        DgOpposite( SourceOfFunctor( F ) ), DgOpposite( RangeOfFunctor( F ) ) );
    AddObjectFunction( G, X -> DgOpposite( ApplyFunctor( F, DgOpposite( X ) ) ) );
    AddMorphismFunction( G, { U, f, V } -> DgOpposite( ApplyFunctor( F, DgOpposite( f ) ) ) );
    SetIsDgFunctor( G, true );
    SetDgOpposite( G, F );
    return G;
end );
