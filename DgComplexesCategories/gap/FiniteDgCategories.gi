# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( FullDgSubcategory, [ IsDenseList ],
  function ( L )
    local S;

    if IsEmpty( L ) or not ForAll( L, X -> IsDgCochainComplex( X ) and
       IsIdenticalObj( CapCategory( X ), CapCategory( L[1] ) ) and
       HasLowerBoundOfDgComplex( X ) and HasUpperBoundOfDgComplex( X ) ) then
        Error( "expected a nonempty list of bounded DG cochain complexes in one category" );
    fi;

    S := FullSubcategoryGeneratedByListOfObjects( L );
    SetFilterObj( S, IsFiniteFullDgSubcategory );
    return S;
end );

InstallMethod( DegreeOfDgComplexMorphism, [ IsMorphismInAFullSubcategory ],
  function ( f )
    if not IsFiniteFullDgSubcategory( CapCategory( f ) ) then
        TryNextMethod();
    fi;
    return DegreeOfDgComplexMorphism( UnderlyingCell( f ) );
end );

InstallMethod( Differential, [ IsMorphismInAFullSubcategory ],
  function ( f )
    if not IsFiniteFullDgSubcategory( CapCategory( f ) ) then
        TryNextMethod();
    fi;
    return AsSubcategoryCell( CapCategory( f ), Differential( UnderlyingCell( f ) ) );
end );

BindGlobal( "_dgcomplexes_HomogeneousBasis", function ( X, Y, n )
    local H, unit;

    H := HomStructure( X, Y );
    unit := DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) );
    return List( BasisOfExternalHom( unit[0], H[n] ),
        v -> HomStructure( X, Y, DgCochainComplexMorphism( unit, H, n, [ v ], 0 ) ) );
end );

InstallMethodWithCache( BasisOfHomogeneousDgMorphisms,
  [ IsDgCochainComplex, IsDgCochainComplex, IsInt ], _dgcomplexes_HomogeneousBasis );

InstallMethod( BasisOfHomogeneousDgMorphisms,
  [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt ],
  function ( X, Y, n )
    local S;

    S := CapCategory( X );
    if not IsFiniteFullDgSubcategory( S ) or not IsIdenticalObj( S, CapCategory( Y ) ) then
        Error( "expected objects of the same full DG subcategory" );
    fi;
    return List( BasisOfHomogeneousDgMorphisms( UnderlyingCell( X ), UnderlyingCell( Y ), n ),
        f -> AsSubcategoryCell( S, f ) );
end );

# Evaluate a bilinear map on pure tensors, without assuming the tensor
# coordinates agree with the order of the chosen external bases.
BindGlobal( "_dgcomplexes_TensorMapOnBases",
  function ( U, A, B, C, left, right, element, product )
    local V, tensor, pairs, basis, values;

    V := CapCategory( U );
    if not IsEqualForObjects( U, TensorUnit( V ) ) then
        Error( "the distinguished object must be the tensor unit" );
    fi;
    tensor := TensorProductOnObjects( A, B );
    if IsZeroForObjects( tensor ) or IsZeroForObjects( C ) then
        return ZeroMorphism( tensor, C );
    fi;

    if IsEmpty( left ) or IsEmpty( right ) then
        Error( "the tensor source is nonzero but the chosen elements do not span it" );
    fi;
    pairs := Cartesian( left, right );
    basis := UniversalMorphismFromDirectSum( List( pairs, pair ->
        PreCompose( LeftUnitorInverse( U ), TensorProductOnMorphisms( element( pair[1] ), element( pair[2] ) ) ) ) );
    if not IsIsomorphism( basis ) then
        Error( "pure tensors of the chosen bases must form a basis" );
    fi;
    values := UniversalMorphismFromDirectSum( List( pairs, pair -> product( pair[1], pair[2] ) ) );
    return PreCompose( InverseForMorphisms( basis ), values );
end );

InstallMethodWithCache( DgCompositionMorphism,
  [ IsDgCochainComplex, IsDgCochainComplex, IsDgCochainComplex, IsInt, IsInt ],
  function ( X, Y, Z, p, q )
    local element;

    element := f -> HomStructure( f )[0];
    return _dgcomplexes_TensorMapOnBases(
        DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) )[0],
        HomStructure( X, Y )[p], HomStructure( Y, Z )[q], HomStructure( X, Z )[p+q],
        BasisOfHomogeneousDgMorphisms( X, Y, p ), BasisOfHomogeneousDgMorphisms( Y, Z, q ),
        element, { f, g } -> element( PreCompose( f, g ) ) );
end );

BindGlobal( "_dgcomplexes_RestrictComposition",
  operation -> function ( X, Y, Z, p, q )
    local S;

    S := CapCategory( X );
    if not IsFiniteFullDgSubcategory( S ) or not IsIdenticalObj( S, CapCategory( Y ) ) or
       not IsIdenticalObj( S, CapCategory( Z ) ) then
        Error( "expected three objects of the same full DG subcategory" );
    fi;
    return operation( UnderlyingCell( X ), UnderlyingCell( Y ), UnderlyingCell( Z ), p, q );
end );

InstallMethod( DgCompositionMorphism,
  [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt, IsInt ],
  _dgcomplexes_RestrictComposition( DgCompositionMorphism ) );

InstallMethod( DgCohomologyCompositionMorphism,
  [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt, IsInt ],
  _dgcomplexes_RestrictComposition( DgCohomologyCompositionMorphism ) );

InstallMethodWithCache( DgCohomologyCompositionMorphism,
  [ IsDgCochainComplex, IsDgCochainComplex, IsDgCochainComplex, IsInt, IsInt ],
  function ( X, Y, Z, p, q )
    local U, cohomology, A, B, C, left, right;

    U := DistinguishedObjectOfHomomorphismStructure( CapCategory( X ) )[0];
    cohomology := { X, Y, n } -> CohomologyAt( AsCochainComplex( HomStructure( X, Y ) ), n );
    A := cohomology( X, Y, p );
    B := cohomology( Y, Z, q );
    C := cohomology( X, Z, p+q );
    left := List( BasisOfExternalHom( U, A ), v -> DgRepresentativeOfCohomologyClass( X, Y, p, v ) );
    right := List( BasisOfExternalHom( U, B ), v -> DgRepresentativeOfCohomologyClass( Y, Z, q, v ) );
    return _dgcomplexes_TensorMapOnBases( U, A, B, C, left, right, DgHomCohomologyClass,
        { f, g } -> DgHomCohomologyClass( PreCompose( f, g ) ) );
end );

InstallMethod( DgEndomorphismAlgebra, [ IsDgCochainComplex ],
  function ( X )
    local E;

    E := FullDgSubcategory( [ X ] );
    SetFilterObj( E, IsDgEndomorphismAlgebra );
    return E;
end );

InstallMethod( DgAlgebraComplex, [ IsDgEndomorphismAlgebra ],
    E -> HomStructure( E[1], E[1] ) );

InstallMethod( DgAlgebraUnit, [ IsDgEndomorphismAlgebra ],
    E -> HomStructure( IdentityMorphism( E[1] ) )[0] );

InstallMethod( DgAlgebraMultiplication, [ IsDgEndomorphismAlgebra, IsInt, IsInt ],
    { E, p, q } -> DgCompositionMorphism( E[1], E[1], E[1], p, q ) );
