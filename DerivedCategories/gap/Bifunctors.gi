# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Derived bifunctors
#

##
InstallMethod( LeftDerivedBifunctorByCochains,
          [ IsCapFunctor ],

  function( F )
    local G, P, factors, R, E, H, resolve;

    G := ExtendBiadditiveFunctorToHomotopyCategoriesByCochains( F );

    P := SourceOfFunctor( G );

    factors := Components( SourceOfFunctor( F ) );

    R := List( factors,
        A -> _derived_ResolutionFunctorByCochains( A, LocalizationFunctorByProjectiveObjects ) );

    resolve := cells -> List( [ 1, 2 ], j -> ApplyFunctor( R[j], cells[j] ) );

    E := DerivedCategoryByCochains( RangeOfFunctor( F ) );

    H := CapFunctor( "Total left derived bifunctor",
        List( factors, DerivedCategoryByCochains ), E );

    AddObjectFunction( H,
      { X, Y } -> ObjectConstructor( E, ApplyFunctor( G,
          ProductCategoryObject( P, resolve( [ UnderlyingCell( X ), UnderlyingCell( Y ) ] ) ) ) )
    );

    AddMorphismFunction( H,
      function( S, f, g, T )
        local roofs;

        roofs := List( [ f, g ], DefiningPairOfMorphisms );

        # Pair denominators with denominators and numerators with numerators.
        return MorphismConstructor( S, List( [ 1, 2 ], i -> ApplyFunctor( G,
            ProductCategoryMorphism( P, resolve( List( roofs, pair -> pair[i] ) ) ) ) ), T );

    end );

    return H;

end );

##
InstallMethod( DerivedTensorProductFunctor,
          [ IsCapCategory ],

  function( A )
    local F;

    F := CapFunctor( "Tensor product", [ A, A ], A );

    AddObjectFunction( F, { X, Y } -> TensorProductOnObjects( A, X, Y ) );

    AddMorphismFunction( F,
      { S, f, g, T } -> TensorProductOnMorphismsWithGivenTensorProducts( A, S, f, g, T )
    );

    return LeftDerivedBifunctorByCochains( F );

end );

##
InstallMethod( TorFunctorOp,
          [ IsCapCategory, IsInt ],

  function( A, i )
    local L, D, S, H, T, apply;

    if i < 0 then

        Error( "the Tor index must be nonnegative" );

    fi;

    L := DerivedTensorProductFunctor( A );

    D := RangeOfFunctor( L );

    S := StalkFunctor( D, 0 );

    H := CohomologyFunctor( D, -i );

    T := CapFunctor( Concatenation( "Tor_", String( i ) ), [ A, A ], A );

    apply := { x, y } -> ApplyFunctor( H,
        ApplyFunctor( L, ApplyFunctor( S, x ), ApplyFunctor( S, y ) ) );

    AddObjectFunction( T, apply );

    AddMorphismFunction( T, { source, f, g, range } -> apply( f, g ) );

    return T;

end );
