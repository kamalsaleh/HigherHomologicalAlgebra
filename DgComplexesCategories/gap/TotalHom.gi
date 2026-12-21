# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgHomDifferentialAt, [ IsTotalDgObject, IsInt ],
    { H, n } -> ObjectDatum( H )^n );

InstallMethod( DgHomCoordinateAt, [ IsTotalDgMorphism, IsInt ],
    { eta, n } -> HomogeneousComponentsOfMorphism( eta )[n][0] );

InstallMethod( DgHomCoordinateMorphism, [ IsTotalDgObject, IsTotalDgObject, IsInt, IsCapCategoryMorphism ],
  function ( U, H, n, v )
    if Source( v ) <> ObjectDatum( U )[0] or Range( v ) <> ObjectDatum( H )[n] then
        Error( "the coordinate must map the ground unit to the indicated Hom term" );
    fi;
    return TotalDgMorphism( U, [ DgCochainComplexMorphism( ObjectDatum( U ), ObjectDatum( H ), n, [ v ], 0 ) ], H );
end );

BindGlobal( "_DG_INSTALL_TOTAL_HOM", function ( C )
    local D, R, T, terms, A;
    D := UnderlyingCategory( C );
    if not HasRangeCategoryOfHomomorphismStructure( D ) or
       not IsEmpty( MissingOperationsForConstructivenessOfCategory( D, "IsEquippedWithHomomorphismStructure" ) ) then
        return;
    fi;
    R := RangeCategoryOfHomomorphismStructure( D );
    if IsIdenticalObj( R, D ) then
        T := C;
    else
        T := TotalDgCategory( R );
    fi;
    SetRangeCategoryOfHomomorphismStructure( C, T );
    SetGroundCategoryOfDgHomomorphismStructure( C, UnderlyingCategory( R ) );
    SetIsEquippedWithDgHomomorphismStructure( C, true );

    AddDegreeHullOfDgHom( C, function ( C, X, Y )
        local H;
        H := ObjectDatum( HomomorphismStructureOnObjects( C, X, Y ) );
        return [ LowerBoundOfDgComplex( H ) .. UpperBoundOfDgComplex( H ) ];
    end );

    A := UnderlyingCategory( R );
    if HasIsLinearCategoryOverCommutativeRing( C ) and IsLinearCategoryOverCommutativeRing( C )
       and HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( A )
       and IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( A )
       and IsIdenticalObj( CommutativeSemiringOfLinearCategory( C ), CommutativeSemiringOfLinearCategory( A ) )
       and CanCompute( A, "BasisOfExternalHom" ) and CanCompute( A, "CoefficientsOfMorphism" ) then
        SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( C, true );
        if HasIsHomFiniteLinearCategory( A ) and IsHomFiniteLinearCategory( A ) then
            SetIsHomFiniteLinearCategory( C, true );
        fi;
    fi;

    terms := f -> List( NonZeroDegreesOfMorphism( f ), n -> HomogeneousComponentsOfMorphism( f )[n] );

    AddDistinguishedObjectOfHomomorphismStructure( C,
        C -> ObjectConstructor( T, DistinguishedObjectOfHomomorphismStructure( D ) ) );
    AddHomomorphismStructureOnObjects( C, { C, X, Y } ->
        ObjectConstructor( T, HomStructure( ObjectDatum( X ), ObjectDatum( Y ) ) ) );
    AddHomomorphismStructureOnMorphismsWithGivenObjects( C, { C, S, f, g, R } ->
        TotalDgMorphism( S, List( Cartesian( terms( f ), terms( g ) ), pair ->
            HomomorphismStructureOnMorphismsWithGivenObjects( D, ObjectDatum( S ),
                pair[1], pair[2], ObjectDatum( R ) ) ), R ) );
    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( C,
        { C, U, f, H } -> TotalDgMorphism( U, List( terms( f ), a ->
            InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects(
                D, ObjectDatum( U ), a, ObjectDatum( H ) ) ), H ) );
    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( C,
        { C, X, Y, eta } -> TotalDgMorphism( X, List( terms( eta ),
            v -> HomStructure( ObjectDatum( X ), ObjectDatum( Y ), v ) ), Y ) );
end );
