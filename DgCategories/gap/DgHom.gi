# SPDX-License-Identifier: GPL-2.0-or-later

AddDerivationToCAP( IsExactDgMorphism,
    "Test liftability of the nonzero Hom coordinates",
    [ [ NonZeroDegreesOfMorphism, 1 ],
      [ InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure, 1 ],
      [ IsLiftable, 2, GroundCategoryOfDgHomomorphismStructure ] ],
  function ( C, f )
    local A, eta;
    A := GroundCategoryOfDgHomomorphismStructure( C );
    eta := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( C, f );
    return ForAll( NonZeroDegreesOfMorphism( C, f ), n ->
        IsLiftable( A, DgHomCoordinateAt( eta, n ), DgHomDifferentialAt( Range( eta ), n-1 ) ) );
end : CategoryGetters := rec( A := GroundCategoryOfDgHomomorphismStructure ),
      CategoryFilter := HasGroundCategoryOfDgHomomorphismStructure and IsEquippedWithDgHomomorphismStructure );

AddDerivationToCAP( WitnessForExactnessOfDgMorphismOrFail,
    "Lift each Hom coordinate one degree lower and sum the resulting primitives",
    [ [ NonZeroDegreesOfMorphism, 1 ], [ SumOfMorphisms, 1 ],
      [ InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure, 1 ],
      [ InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism, 2 ],
      [ IsLiftable, 2, GroundCategoryOfDgHomomorphismStructure ],
      [ Lift, 2, GroundCategoryOfDgHomomorphismStructure ] ],
  function ( C, f )
    local A, eta, primitive, terms;
    A := GroundCategoryOfDgHomomorphismStructure( C );
    eta := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( C, f );
    primitive := function ( n )
        local h;
        h := LiftOrFail( A, DgHomCoordinateAt( eta, n ), DgHomDifferentialAt( Range( eta ), n-1 ) );
        if h = fail then
            return fail;
        fi;
        return InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
            C, Source( f ), Range( f ), DgHomCoordinateMorphism( Source( eta ), Range( eta ), n-1, h ) );
    end;
    terms := List( NonZeroDegreesOfMorphism( C, f ), primitive );
    if fail in terms then
        return fail;
    fi;
    return SumOfMorphisms( C, Source( f ), terms, Range( f ) );
end : CategoryGetters := rec( A := GroundCategoryOfDgHomomorphismStructure ),
      CategoryFilter := HasGroundCategoryOfDgHomomorphismStructure and IsEquippedWithDgHomomorphismStructure );

# Keep the quotient map, not just its range, for classes and representatives.
BindGlobal( "_DG_HOM_COHOMOLOGY_PROJECTION", function ( H, n )
    local d, boundaries;
    d := DgHomDifferentialAt( H, n );
    if not ( HasIsAbelianCategory( CapCategory( d ) ) and IsAbelianCategory( CapCategory( d ) ) ) then
        Error( "Hom cohomology requires an abelian ground category" );
    fi;
    boundaries := ImageEmbedding( DgHomDifferentialAt( H, n-1 ) );
    return CokernelProjection( KernelLift( d, boundaries ) );
end );

InstallMethodWithCache( DgHomCohomologyAt, [ IsCapCategoryObject, IsCapCategoryObject, IsInt ],
    { X, Y, n } -> Range( _DG_HOM_COHOMOLOGY_PROJECTION( HomStructure( X, Y ), n ) ) );

InstallMethod( DgHomCohomologyClassAtOrFail, [ IsCapCategoryMorphism, IsInt ],
  function ( f, n )
    local eta, H, v, d;
    eta := HomStructure( f );
    H := Range( eta );
    v := DgHomCoordinateAt( eta, n );
    d := DgHomDifferentialAt( H, n );
    if not IsZeroForMorphisms( PreCompose( v, d ) ) then
        return fail;
    fi;
    return PreCompose( KernelLift( d, v ), _DG_HOM_COHOMOLOGY_PROJECTION( H, n ) );
end );

InstallMethod( DgRepresentativeOfCohomologyClassOrFail,
    [ IsCapCategoryObject, IsCapCategoryObject, IsInt, IsCapCategoryMorphism ],
  function ( X, Y, n, v )
    local H, U, q, lift, cycle;
    H := HomStructure( X, Y );
    U := DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) );
    q := _DG_HOM_COHOMOLOGY_PROJECTION( H, n );
    if not IsIdenticalObj( CapCategory( v ), CapCategory( q ) ) or
       Source( v ) <> Source( DgHomDifferentialAt( U, 0 ) ) or Range( v ) <> Range( q ) then
        Error( "expected a generalized element of the specified Hom cohomology" );
    fi;
    lift := LiftOrFail( v, q );
    if lift = fail then
        return fail;
    fi;
    cycle := PreCompose( lift, KernelEmbedding( DgHomDifferentialAt( H, n ) ) );
    return HomStructure( X, Y, DgHomCoordinateMorphism( U, H, n, cycle ) );
end );

# Use the same degree order and the same ground bases for both operations.
AddDerivationToCAP( BasisOfExternalHom,
    "Decode the degreewise external bases of a bounded DG Hom complex",
    [ [ DistinguishedObjectOfHomomorphismStructure, 1 ], [ HomomorphismStructureOnObjects, 1 ],
      [ DegreeHullOfDgHom, 1 ], [ BasisOfExternalHom, 2, GroundCategoryOfDgHomomorphismStructure ],
      [ InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism, 4 ] ],
  function ( C, X, Y )
    local A, U, H, unit;
    A := GroundCategoryOfDgHomomorphismStructure( C );
    U := DistinguishedObjectOfHomomorphismStructure( C );
    H := HomomorphismStructureOnObjects( C, X, Y );
    unit := Source( DgHomDifferentialAt( U, 0 ) );
    return Concatenation( List( DegreeHullOfDgHom( C, X, Y ), n ->
        List( BasisOfExternalHom( A, unit, Source( DgHomDifferentialAt( H, n ) ) ),
            v -> InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
                C, X, Y, DgHomCoordinateMorphism( U, H, n, v ) ) ) ) );
end : CategoryGetters := rec( A := GroundCategoryOfDgHomomorphismStructure ),
      CategoryFilter := HasGroundCategoryOfDgHomomorphismStructure and IsEquippedWithDgHomomorphismStructure
          and HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms
          and IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms );

AddDerivationToCAP( CoefficientsOfMorphism,
    "Concatenate ground coordinates over the entire DG Hom degree hull",
    [ [ InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure, 1 ],
      [ DegreeHullOfDgHom, 1 ], [ CoefficientsOfMorphism, 2, GroundCategoryOfDgHomomorphismStructure ] ],
  function ( C, f )
    local A, eta;
    A := GroundCategoryOfDgHomomorphismStructure( C );
    eta := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( C, f );
    return Concatenation( List( DegreeHullOfDgHom( C, Source( f ), Range( f ) ),
        n -> CoefficientsOfMorphism( A, DgHomCoordinateAt( eta, n ) ) ) );
end : CategoryGetters := rec( A := GroundCategoryOfDgHomomorphismStructure ),
      CategoryFilter := HasGroundCategoryOfDgHomomorphismStructure and IsEquippedWithDgHomomorphismStructure
          and HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms
          and IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms );
