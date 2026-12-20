# SPDX-License-Identifier: GPL-2.0-or-later
# TriangulatedCategories: Framework for triangulated categories
#
# Implementations
#

##
InstallMethod( ShiftFunctorAttr,
          [ IsCapCategory ],
  function( category )
    local name, Sigma, G, eta;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    name := "Shift auto-equivalence on a triangulated category";
    
    Sigma := CapFunctor( name, category, category );
    
    AddObjectFunction( Sigma, ShiftOfObject );
    
    AddMorphismFunction( Sigma, ShiftOfMorphismWithGivenObjects );
    
    return Sigma;
    
end );

##
InstallOtherMethod( ShiftFunctor,
          [ IsCapCategory ],
  ShiftFunctorAttr
);

InstallMethod( InverseShiftFunctor,
          [ IsCapCategory ],
  function( category )
    local name, rev_Sigma, Sigma, G_1, G_2, eta;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    name := "Inverse Shift auto-equivalence on a triangulated category";
    
    rev_Sigma := CapFunctor( name, category, category );
    
    AddObjectFunction( rev_Sigma, InverseShiftOfObject );
    
    AddMorphismFunction( rev_Sigma, InverseShiftOfMorphismWithGivenObjects );
    
    return rev_Sigma;
    
end );

##
InstallMethod( UnitOfShiftAdjunction,
          [ IsCapCategory ],
  function( category )
    local id, shift, ishift, shift_after_ishift, name, nat;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    id := IdentityFunctor( category );
    
    shift := ShiftFunctor( category );
    
    ishift := InverseShiftFunctor( category );
    
    shift_after_ishift := PreCompose( ishift, shift );
    
    name := "The unit η: 1 => Σ o Σ^-1 of the adjunction Σ^-1 ⊣  Σ";
    
    nat := NaturalTransformation( name, id, shift_after_ishift );
    
    AddNaturalTransformationFunction( nat,
      { s, a, r } -> UnitOfShiftAdjunctionWithGivenObject( a, r )
    );
    
    return nat;
    
end );

##
InstallMethod( InverseOfUnitOfShiftAdjunction,
          [ IsCapCategory ],

  function( category )
    local id, shift, ishift, shift_after_ishift, name, nat;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    id := IdentityFunctor( category );
    
    shift := ShiftFunctor( category );
    
    ishift := InverseShiftFunctor( category );
    
    shift_after_ishift := PreCompose( ishift, shift );
    
    name := "The inverse-unit η^-1: Σ o Σ^-1 => 1 of the adjunction Σ^-1 ⊣  Σ";
    
    nat := NaturalTransformation( name, shift_after_ishift, id );
    
    AddNaturalTransformationFunction( nat,
      { s, a, r } -> InverseOfUnitOfShiftAdjunctionWithGivenObject( a, s )
    );
    
    return nat;
    
end );

##
InstallMethod( CounitOfShiftAdjunction,
          [ IsCapCategory ],
          
  function( category )
    local id, shift, ishift, ishift_of_shift, name, nat;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    id := IdentityFunctor( category );
    
    shift := ShiftFunctor( category );
    
    ishift := InverseShiftFunctor( category );
    
    ishift_of_shift := PreCompose( shift, ishift);
    
    name := "The counit ϵ : Σ^-1 o Σ => 1 of the adjunction Σ^-1 ⊣  Σ";
    
    nat := NaturalTransformation( name, ishift_of_shift, id );
    
    AddNaturalTransformationFunction( nat,
      { s, a, r } -> CounitOfShiftAdjunctionWithGivenObject( a, s )
    );
    
    return nat;
    
end );

##
InstallMethod( InverseOfCounitOfShiftAdjunction,
          [ IsCapCategory ],
  function( category )
    local id, shift, ishift, ishift_of_shift, name, nat;
    
    if not ( HasIsTriangulatedCategory( category ) and IsTriangulatedCategory( category ) ) then
      Error( "The argument must be a triangulated category" );
    fi;

    id := IdentityFunctor( category );
    
    shift := ShiftFunctor( category );
    
    ishift := InverseShiftFunctor( category );
    
    ishift_of_shift := PreCompose( shift, ishift);
    
    name := "The inverse-counit ϵ ^ -1 : 1 => Σ^-1 o Σ of the adjunction Σ^-1 ⊣  Σ";
    
    nat := NaturalTransformation( name, id, ishift_of_shift );
    
    AddNaturalTransformationFunction( nat,
      { s, a, r } -> InverseOfCounitOfShiftAdjunctionWithGivenObject( a, r )
    );
    
    return nat;
    
end );

##
InstallMethod( SetShiftComparisonByComponents, [ IsCapFunctor, IsFunction ],
  function ( F, component )
    local eta;
    eta := NaturalTransformation( Concatenation( "Shift comparison for ", Name( F ) ),
        PreCompose( ShiftFunctor( SourceOfFunctor( F ) ), F ),
        PreCompose( F, ShiftFunctor( RangeOfFunctor( F ) ) ) );
    AddNaturalTransformationFunction( eta, component );
    SetIsIsomorphism( eta, true );
    SetCommutativityNaturalTransformationWithShiftFunctor( F, eta );
end );

##
InstallMethod( ExtendFunctorToCategoryOfTriangles,
          [ IsCapFunctor  ],
  function( F )
    local eta, S, R, name, TF;
    
    if not HasCommutativityNaturalTransformationWithShiftFunctor( F ) then
      Error( "The functor must be exact" );
    fi;
    
    eta := CommutativityNaturalTransformationWithShiftFunctor( F );
    
    S := AsCapCategory( Source( F ) );
    
    R := AsCapCategory( Range( F ) );
    
    S := CategoryOfExactTriangles( S );
    
    R := CategoryOfExactTriangles( R );
    
    name := "Extension of a functor to categories of exact triangles";
    
    TF := CapFunctor( name, S, R );
    
    AddObjectFunction( TF,
      function( triangle )
        
        return CallFuncListAtRuntime( ExactTriangle, [ R,
                  ApplyFunctor( F, triangle ^ 0 ),
                  ApplyFunctor( F, triangle ^ 1),
                  PreCompose( ApplyFunctor( F, triangle ^ 2 ), eta( triangle[ 0 ] ) )
                ] );
                
      end );
      
    AddMorphismFunction( TF,
      function( s, phi, r )
        
        return MorphismOfExactTriangles(
                  s,
                  ApplyFunctor( F, phi[ 0 ] ),
                  ApplyFunctor( F, phi[ 1 ] ),
                  ApplyFunctor( F, phi[ 2 ] ),
                  r
                );
                
        end );
        
    return TF;
    
end );

##
InstallMethod( RotationFunctorOp,
          [ IsCategoryOfExactTriangles, IsBool ],
  function( triangles, bool )
    local name, rot;
    
    name := "Rotation functor";
    
    rot := CapFunctor( name, triangles, triangles );
    
    AddObjectFunction( rot,
      t -> Rotation( t, bool )
    );
    
    AddMorphismFunction( rot,
      { s, phi, r } -> MorphismOfExactTriangles( s, phi[ 1 ], phi[ 2 ], ShiftOfMorphism( phi[ 0 ] ), r )
    );
    
    return rot;
    
end );

##
InstallMethod( InverseRotationFunctorOp,
          [ IsCategoryOfExactTriangles, IsBool ],
  function( triangles, bool )
    local name, rot;
    
    name := "Inverse rotation functor";
    
    rot := CapFunctor( name, triangles, triangles );
    
    AddObjectFunction( rot,
      t -> InverseRotation( t, bool )
    );
    
    AddMorphismFunction( rot,
      { s, phi, r } -> MorphismOfExactTriangles( s, InverseShiftOfMorphism( phi[ 2 ] ), phi[ 0 ], phi[ 1 ], r )
    );
    
    return rot;
    
end );


##
BindGlobal( "TRIANGULATED_CATEGORIES_RIGHT_SERRE_SHIFT", function ( C, F )
    local nat;

    nat := NaturalTransformation( "S Sigma -> Sigma S",
        PreCompose( ShiftFunctor( C ), F ), PreCompose( F, ShiftFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> RightSerreShiftComparisonWithGivenObjects( C, s, X, t ) );
    return nat;
end );

##
InstallMethod( RightSerreFunctor, [ IsCapCategory ],
  function ( C )
    local F;

    if not CanCompute( C, "RightSerreObject" ) or not CanCompute( C, "RightSerreMorphismWithGivenObjects" ) then
        Error( "the right Serre functor is not computable" );
    fi;
    F := CapFunctor( "Right Serre functor", C, C );
    AddObjectFunction( F, RightSerreObject );
    AddMorphismFunction( F, RightSerreMorphismWithGivenObjects );
    if HasIsTriangulatedCategory( C ) and IsTriangulatedCategory( C ) and CanCompute( C, "RightSerreShiftComparisonWithGivenObjects" ) then
        SetCommutativityNaturalTransformationWithShiftFunctor( F,
            TRIANGULATED_CATEGORIES_RIGHT_SERRE_SHIFT( C, F ) );
    fi;
    return F;
end );

##
InstallMethod( LeftSerreFunctor, [ IsCapCategory ],
  function ( C )
    local F;

    if not CanCompute( C, "LeftSerreObject" ) or not CanCompute( C, "LeftSerreMorphismWithGivenObjects" ) then
        Error( "the left Serre functor is not computable" );
    fi;
    F := CapFunctor( "Left Serre functor", C, C );
    AddObjectFunction( F, LeftSerreObject );
    AddMorphismFunction( F, LeftSerreMorphismWithGivenObjects );
    return F;
end );

##
InstallMethod( UnitOfSerreAdjunction, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "UnitOfSerreAdjunctionWithGivenObject" ) then
        Error( "UnitOfSerreAdjunction is not computable" );
    fi;
    nat := NaturalTransformation( "Id -> S L",
        IdentityFunctor( C ), PreCompose( LeftSerreFunctor( C ), RightSerreFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> UnitOfSerreAdjunctionWithGivenObject( C, X, t ) );
    return nat;
end );

##
InstallMethod( InverseOfUnitOfSerreAdjunction, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "InverseOfUnitOfSerreAdjunctionWithGivenObject" ) then
        Error( "InverseOfUnitOfSerreAdjunction is not computable" );
    fi;
    nat := NaturalTransformation( "S L -> Id",
        PreCompose( LeftSerreFunctor( C ), RightSerreFunctor( C ) ), IdentityFunctor( C ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> InverseOfUnitOfSerreAdjunctionWithGivenObject( C, X, s ) );
    return nat;
end );

##
InstallMethod( CounitOfSerreAdjunction, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "CounitOfSerreAdjunctionWithGivenObject" ) then
        Error( "CounitOfSerreAdjunction is not computable" );
    fi;
    nat := NaturalTransformation( "L S -> Id",
        PreCompose( RightSerreFunctor( C ), LeftSerreFunctor( C ) ), IdentityFunctor( C ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> CounitOfSerreAdjunctionWithGivenObject( C, X, s ) );
    return nat;
end );

##
InstallMethod( InverseOfCounitOfSerreAdjunction, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "InverseOfCounitOfSerreAdjunctionWithGivenObject" ) then
        Error( "InverseOfCounitOfSerreAdjunction is not computable" );
    fi;
    nat := NaturalTransformation( "Id -> L S",
        IdentityFunctor( C ), PreCompose( RightSerreFunctor( C ), LeftSerreFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> InverseOfCounitOfSerreAdjunctionWithGivenObject( C, X, t ) );
    return nat;
end );

##
InstallMethod( RightSerreShiftComparison, [ IsCapCategory ],
  function ( C )
    if not CanCompute( C, "RightSerreShiftComparisonWithGivenObjects" ) then
        Error( "RightSerreShiftComparison is not computable" );
    fi;
    return CommutativityNaturalTransformationWithShiftFunctor( RightSerreFunctor( C ) );
end );

##
InstallMethod( InverseOfRightSerreShiftComparison, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "InverseOfRightSerreShiftComparisonWithGivenObjects" ) then
        Error( "InverseOfRightSerreShiftComparison is not computable" );
    fi;
    nat := NaturalTransformation( "Sigma S -> S Sigma",
        PreCompose( RightSerreFunctor( C ), ShiftFunctor( C ) ), PreCompose( ShiftFunctor( C ), RightSerreFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> InverseOfRightSerreShiftComparisonWithGivenObjects( C, t, X, s ) );
    return nat;
end );

##
InstallMethod( LeftSerreInverseShiftComparison, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "LeftSerreInverseShiftComparisonWithGivenObjects" ) then
        Error( "LeftSerreInverseShiftComparison is not computable" );
    fi;
    nat := NaturalTransformation( "Omega L -> L Omega",
        PreCompose( LeftSerreFunctor( C ), InverseShiftFunctor( C ) ), PreCompose( InverseShiftFunctor( C ), LeftSerreFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> LeftSerreInverseShiftComparisonWithGivenObjects( C, t, X, s ) );
    return nat;
end );

##
InstallMethod( InverseOfLeftSerreInverseShiftComparison, [ IsCapCategory ],
  function ( C )
    local nat;

    if not CanCompute( C, "InverseOfLeftSerreInverseShiftComparisonWithGivenObjects" ) then
        Error( "InverseOfLeftSerreInverseShiftComparison is not computable" );
    fi;
    nat := NaturalTransformation( "L Omega -> Omega L",
        PreCompose( InverseShiftFunctor( C ), LeftSerreFunctor( C ) ), PreCompose( LeftSerreFunctor( C ), InverseShiftFunctor( C ) ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> InverseOfLeftSerreInverseShiftComparisonWithGivenObjects( C, s, X, t ) );
    return nat;
end );

##
InstallMethod( AuslanderReitenTranslationFunctor, [ IsCapCategory ],
  function ( C )
    local T, S, O, F, c, nat;

    T := ShiftFunctor( C );
    S := RightSerreFunctor( C );
    O := InverseShiftFunctor( C );
    F := PreCompose( S, O );
    if not ( CanCompute( C, "RightSerreShiftComparisonWithGivenObjects" ) and
             CanCompute( C, "UnitOfShiftAdjunctionWithGivenObject" ) and
             CanCompute( C, "CounitOfShiftAdjunctionWithGivenObject" ) ) then
        return F;
    fi;

    c := RightSerreShiftComparison( C );
    nat := NaturalTransformation( "F Sigma -> Sigma F", PreCompose( F, T ), PreCompose( T, F ) );
    # Suspension and inverse suspension carry the negative identity comparison.
    AddNaturalTransformationFunction( nat, function ( s, X, t )
        local SX;
        SX := ApplyFunctor( S, X );
        # Omega S Sigma X -> Omega Sigma S X -> S X -> Sigma Omega S X
        return -PreCompose( ApplyFunctor( O, c( X ) ),
            PreCompose( CounitOfShiftAdjunction( C )( SX ), UnitOfShiftAdjunction( C )( SX ) ) );
    end );
    SetCommutativityNaturalTransformationWithShiftFunctor( F, nat );
    return F;
end );

##
InstallMethod( InverseAuslanderReitenTranslationFunctor, [ IsCapCategory ],
  function ( C )
    local T, L, F, c, nat;

    T := ShiftFunctor( C );
    L := LeftSerreFunctor( C );
    F := PreCompose( T, L );
    if not ( CanCompute( C, "LeftSerreInverseShiftComparisonWithGivenObjects" ) and
             CanCompute( C, "UnitOfShiftAdjunctionWithGivenObject" ) and
             CanCompute( C, "CounitOfShiftAdjunctionWithGivenObject" ) ) then
        return F;
    fi;

    c := LeftSerreInverseShiftComparison( C );
    nat := NaturalTransformation( "F Sigma -> Sigma F", PreCompose( F, T ), PreCompose( T, F ) );
    # Suspension and inverse suspension carry the negative identity comparison.
    AddNaturalTransformationFunction( nat, function ( s, X, t )
        local Y;
        Y := ApplyFunctor( T, X );
        # L Sigma Y -> Sigma Omega L Sigma Y -> Sigma L Omega Sigma Y -> Sigma L Y
        return -PreCompose( UnitOfShiftAdjunction( C )( ApplyFunctor( L, ApplyFunctor( T, Y ) ) ),
            ApplyFunctor( T, PreCompose( c( ApplyFunctor( T, Y ) ),
                ApplyFunctor( L, CounitOfShiftAdjunction( C )( Y ) ) ) ) );
    end );
    SetCommutativityNaturalTransformationWithShiftFunctor( F, nat );
    return F;
end );

##
InstallMethod( UnitOfAuslanderReitenAdjunction, [ IsCapCategory ],
  function ( C )
    local F, G, S, L, nat;

    F := AuslanderReitenTranslationFunctor( C );
    G := InverseAuslanderReitenTranslationFunctor( C );
    S := RightSerreFunctor( C );
    L := LeftSerreFunctor( C );
    nat := NaturalTransformation( "Id -> G F", IdentityFunctor( C ), PreCompose( F, G ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> PreCompose(
        InverseOfCounitOfSerreAdjunction( C )( X ),
        ApplyFunctor( L, UnitOfShiftAdjunction( C )( ApplyFunctor( S, X ) ) ) ) );
    return nat;
end );

##
InstallMethod( InverseOfUnitOfAuslanderReitenAdjunction, [ IsCapCategory ],
  function ( C )
    local F, G, S, L, nat;

    F := AuslanderReitenTranslationFunctor( C );
    G := InverseAuslanderReitenTranslationFunctor( C );
    S := RightSerreFunctor( C );
    L := LeftSerreFunctor( C );
    nat := NaturalTransformation( "G F -> Id", PreCompose( F, G ), IdentityFunctor( C ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> PreCompose(
        ApplyFunctor( L, InverseOfUnitOfShiftAdjunction( C )( ApplyFunctor( S, X ) ) ),
        CounitOfSerreAdjunction( C )( X ) ) );
    return nat;
end );

##
InstallMethod( CounitOfAuslanderReitenAdjunction, [ IsCapCategory ],
  function ( C )
    local F, G, T, O, nat;

    F := AuslanderReitenTranslationFunctor( C );
    G := InverseAuslanderReitenTranslationFunctor( C );
    T := ShiftFunctor( C );
    O := InverseShiftFunctor( C );
    nat := NaturalTransformation( "F G -> Id", PreCompose( G, F ), IdentityFunctor( C ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> PreCompose(
        ApplyFunctor( O, InverseOfUnitOfSerreAdjunction( C )( ApplyFunctor( T, X ) ) ),
        CounitOfShiftAdjunction( C )( X ) ) );
    return nat;
end );

##
InstallMethod( InverseOfCounitOfAuslanderReitenAdjunction, [ IsCapCategory ],
  function ( C )
    local F, G, T, O, nat;

    F := AuslanderReitenTranslationFunctor( C );
    G := InverseAuslanderReitenTranslationFunctor( C );
    T := ShiftFunctor( C );
    O := InverseShiftFunctor( C );
    nat := NaturalTransformation( "Id -> F G", IdentityFunctor( C ), PreCompose( G, F ) );
    AddNaturalTransformationFunction( nat, { s, X, t } -> PreCompose(
        InverseOfCounitOfShiftAdjunction( C )( X ),
        ApplyFunctor( O, UnitOfSerreAdjunction( C )( ApplyFunctor( T, X ) ) ) ) );
    return nat;
end );

InstallMethodWithCache( ShiftPowerComparison, [ IsCapFunctor, IsInt ],
  function( F, n )
    local A, B, c, P, Q, step, power, eta;
    A := SourceOfFunctor( F );
    B := RangeOfFunctor( F );
    c := CommutativityNaturalTransformationWithShiftFunctor( F );
    if n = 1 then
        return c;
    elif n >= 0 then
        P := ShiftFunctor( A );
        Q := ShiftFunctor( B );
        step := X -> c( X );
    else
        P := InverseShiftFunctor( A );
        Q := InverseShiftFunctor( B );
        # Transport the inverse comparison across the two shift adjunctions.
        step := X -> PreComposeList( B, [
            InverseOfCounitOfShiftAdjunction( B )( ApplyFunctor( F, ApplyFunctor( P, X ) ) ),
            ApplyFunctor( Q, InverseForMorphisms( B, c( ApplyFunctor( P, X ) ) ) ),
            ApplyFunctor( Q, ApplyFunctor( F, InverseOfUnitOfShiftAdjunction( A )( X ) ) ) ] );
    fi;
    power := function( C, H )
        if n = 0 then
            return IdentityFunctor( C );
        fi;
        return Iterated( ListWithIdenticalEntries( AbsInt( n ), H ), PreCompose );
    end;
    eta := NaturalTransformation( "Comparison with powers of suspension",
        PreCompose( power( A, P ), F ), PreCompose( F, power( B, Q ) ) );
    AddNaturalTransformationFunction( eta, function( s, X, t )
        local a, i, Y;
        a := IdentityMorphism( B, ApplyFunctor( F, X ) );
        Y := X;
        for i in [ 1 .. AbsInt( n ) ] do
            a := PreCompose( B, step( Y ), ApplyFunctor( Q, a ) );
            Y := ApplyFunctor( P, Y );
        od;
        return a;
    end );
    SetIsIsomorphism( eta, true );
    return eta;
end );
