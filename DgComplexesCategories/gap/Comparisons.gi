# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( AsCochainComplex, [ IsDgCochainComplex ],
  X -> CreateComplex( ComplexesCategoryByCochains( UnderlyingCategory( CapCategory( X ) ) ),
      Objects( X ), Differentials( X ), LowerBoundOfDgComplex( X ), UpperBoundOfDgComplex( X ) ) );

InstallMethod( AsDgCochainComplex, [ IsCochainComplex ],
  X -> DgCochainComplex( DgCochainComplexCategory( UnderlyingCategory( CapCategory( X ) ) ),
      Differentials( X ), LowerBound( X ), UpperBound( X ) ) );

InstallMethod( AsCochainComplexMorphism, [ IsDgCochainComplexMorphism ],
  function ( f )
    local X;

    if not IsClosedDgComplexMorphismInDegreeZero( f ) then
        Error( "expected a closed DG morphism of degree zero" );
    fi;

    X := AsCochainComplex( Source( f ) );
    return CreateComplexMorphism( CapCategory( X ), X, Morphisms( f ), AsCochainComplex( Range( f ) ) );
end );

InstallMethod( AsDgCochainComplexMorphism, [ IsCochainMorphism ],
  f -> DgCochainComplexMorphism( AsDgCochainComplex( Source( f ) ),
      AsDgCochainComplex( Range( f ) ), 0, Morphisms( f ) ) );

InstallMethod( ProjectionOntoDgHomotopyCategory, [ IsDgCochainComplexCategory ],
  function ( dg )
    local K, Q;

    K := HomotopyCategoryByCochains( UnderlyingCategory( dg ) );
    Q := CapFunctor( "Projection from DG cycles to homotopy classes", AmbientCategory( K ), K );
    AddObjectFunction( Q, X -> ObjectConstructor( K, X ) );
    AddMorphismFunction( Q, { S, f, R } -> MorphismConstructor( K, S, f, R ) );
    return Q;
end );

InstallMethod( HomotopyClassOfDgMorphism, [ IsDgCochainComplexMorphism ],
  function ( f )
    local Q, X, Y;

    if not IsClosedDgComplexMorphism( f ) then
        Error( "a homotopy class requires a closed DG morphism" );
    fi;

    Q := ProjectionOntoDgHomotopyCategory( CapCategory( f ) );
    X := ApplyFunctor( Q, AsCochainComplex( Source( f ) ) );
    Y := ApplyFunctor( Q, AsCochainComplex( Range( f ) ) );
    return CreateComplexMorphism( CapCategory( X ), X, Morphisms( f ),
        ShiftOfObjectByInteger( Y, DegreeOfDgComplexMorphism( f ) ) );
end );

InstallMethod( DgRepresentativeOfHomotopyClass, [ IsHomotopyCategoryByCochainsMorphism, IsInt ],
  { phi, n } -> DgCochainComplexMorphism( AsDgCochainComplex( UnderlyingCell( Source( phi ) ) ),
      AsDgCochainComplex( UnderlyingCell( ShiftOfObjectByInteger( Range( phi ), -n ) ) ),
      n, Morphisms( UnderlyingCell( phi ) ) ) );

InstallMethod( DgWitnessFromNullHomotopy, [ IsDgCochainComplexMorphism ],
  function ( f )
    local phi;

    phi := UnderlyingCell( HomotopyClassOfDgMorphism( f ) );
    if not IsHomotopicToZeroMorphism( phi ) then
        Error( "the shifted cochain map is not null-homotopic" );
    fi;
    return DgCochainComplexMorphism( Source( f ), Range( f ), DegreeOfDgComplexMorphism( f ) - 1,
        WitnessForBeingHomotopicToZeroMorphism( phi ) );
end );

BindGlobal( "_dgcomplexes_BoundariesInCycles",
  { H, n } -> KernelLiftWithGivenKernelObject( H^n, CoboundariesEmbeddingAt( H, n ), CocyclesAt( H, n ) ) );

InstallMethod( DgHomCohomologyIsomorphism, [ IsDgCochainComplex, IsDgCochainComplex, IsInt ],
  function ( X, Y, n )
    local Q, A, B, H, L, i, j, cycles;

    Q := ProjectionOntoDgHomotopyCategory( CapCategory( X ) );
    A := ApplyFunctor( Q, AsCochainComplex( X ) );
    B := ShiftOfObjectByInteger( ApplyFunctor( Q, AsCochainComplex( Y ) ), n );
    H := AsCochainComplex( HomStructure( X, Y ) );
    if not IsIdenticalObj( UnderlyingCategory( CapCategory( H ) ),
                           RangeCategoryOfHomomorphismStructure( CapCategory( A ) ) ) then
        Error( "the DG and homotopy Hom structures must have the same abelian range" );
    fi;

    # In the shifted target the signs give L^r = H^(r+n) on differentials.
    L := AsCochainComplex( HomStructure( X, AsDgCochainComplex( UnderlyingCell( B ) ) ) );
    i := _dgcomplexes_BoundariesInCycles( H, n );
    j := LiftAlongMonomorphism( KernelEmbedding( L^0 ), ImageEmbedding( L^(-1) ) );
    cycles := LiftAlongMonomorphism( KernelEmbedding( L^0 ), CocyclesEmbeddingAt( H, n ) );
    return CokernelObjectFunctorialWithGivenCokernelObjects( CohomologyAt( H, n ),
        i, cycles, j, HomStructure( A, B ) );
end );

BindGlobal( "_dgcomplexes_ProjectionOntoCohomology",
  { H, n } -> CokernelProjectionWithGivenCokernelObject(
      _dgcomplexes_BoundariesInCycles( H, n ), CohomologyAt( H, n ) ) );

InstallMethod( DgHomCohomologyClass, [ IsDgCochainComplexMorphism ],
  function ( f )
    local eta, H, n;

    if not IsClosedDgComplexMorphism( f ) then
        Error( "a cohomology class requires a closed DG morphism" );
    fi;

    eta := HomStructure( f );
    H := AsCochainComplex( Range( eta ) );
    n := DegreeOfDgComplexMorphism( f );
    return PreCompose( KernelLiftWithGivenKernelObject( H^n, eta[0], CocyclesAt( H, n ) ),
        _dgcomplexes_ProjectionOntoCohomology( H, n ) );
end );

InstallMethod( DgRepresentativeOfCohomologyClass,
  [ IsDgCochainComplex, IsDgCochainComplex, IsInt, IsCapCategoryMorphism ],
  function ( X, Y, n, eta )
    local H, C, unit, lift;

    H := HomStructure( X, Y );
    C := AsCochainComplex( H );
    unit := DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) );
    if not IsEqualForObjects( Source( eta ), unit[0] ) or
       not IsEqualForObjects( Range( eta ), CohomologyAt( C, n ) ) then
        Error( "expected a generalized element of the specified Hom cohomology" );
    fi;

    lift := ProjectiveLift( eta, _dgcomplexes_ProjectionOntoCohomology( C, n ) );
    return HomStructure( X, Y, DgCochainComplexMorphism( unit, H, n,
        [ PreCompose( lift, CocyclesEmbeddingAt( C, n ) ) ], 0 ) );
end );
