# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( StableCategoryObject, [ IsStableCategory, IsCapCategoryObject ],
  function ( S, X )
    if not IsIdenticalObj( AmbientCategory( S ), CapCategory( X ) ) then
        Error( "object outside the ambient category" );
    fi;
    return ObjectConstructor( S, X );
end );

InstallMethod( StableCategoryMorphism, [ IsStableCategoryObject, IsCapCategoryMorphism, IsStableCategoryObject ],
  function ( X, f, Y )
    if not IsIdenticalObj( CapCategory( X ), CapCategory( Y ) ) or
       not IsIdenticalObj( AmbientCategory( CapCategory( X ) ), CapCategory( f ) ) or
       not IsEqualForObjects( UnderlyingCell( X ), Source( f ) ) or
       not IsEqualForObjects( UnderlyingCell( Y ), Target( f ) ) then
        Error( "incompatible representative of a stable morphism" );
    fi;
    return MorphismConstructor( CapCategory( X ), X, f, Y );
end );

InstallMethod( StableCategoryMorphism, [ IsStableCategory, IsCapCategoryMorphism ],
  { S, f } -> StableCategoryMorphism( StableCategoryObject( S, Source( f ) ), f,
                                    StableCategoryObject( S, Target( f ) ) ) );

InstallOtherMethod( \/, [ IsCapCategoryObject, IsStableCategory ],
  { X, S } -> StableCategoryObject( S, X ) );
InstallOtherMethod( \/, [ IsCapCategoryMorphism, IsStableCategory ],
  { f, S } -> StableCategoryMorphism( S, f ) );

BindGlobal( "STABLE_CATEGORIES_QUOTIENT", function ( C, test )
    local S;
    if not IsFinalized( C ) or not HasIsAdditiveCategory( C ) or not IsAdditiveCategory( C ) then
        Error( "expected a finalized additive category" );
    fi;
    S := QuotientCategory( rec(
        underlying_category := C,
        name := Concatenation( "StableCategory( ", Name( C ), " )" ),
        category_filter := IsStableCategory,
        category_object_filter := IsStableCategoryObject,
        category_morphism_filter := IsStableCategoryMorphism,
        congruence_func := test,
        nr_arguments_of_congruence_func := 1
    ) : FinalizeCategory := false );
    SetCongruencyTestFunction( S, test );
    AddIsZeroForMorphisms( S, { cat, f } -> test( UnderlyingCell( f ) ) );
    return S;
end );

InstallMethod( StableCategory, [ IsCapCategory, IsFunction ],
  function ( C, test )
    local S;
    S := STABLE_CATEGORIES_QUOTIENT( C, test );
    Finalize( S );
    return S;
end );

# For a projective distinguished object, maps from it lift through
# the cokernel projection. The factorization ideal is the image of h.
BindGlobal( "STABLE_CATEGORIES_ADD_HOM", function ( S, relation )
    local C, H, h;
    C := AmbientCategory( S );
    if not HasRangeCategoryOfHomomorphismStructure( C ) then
        return;
    fi;
    H := RangeCategoryOfHomomorphismStructure( C );
    if not ( HasIsAbelianCategory( H ) and IsAbelianCategory( H ) and
             CanCompute( H, "Lift" ) and CanCompute( H, "CokernelColift" ) and
             CanCompute( C, "DistinguishedObjectOfHomomorphismStructure" ) and
             CanCompute( C, "HomomorphismStructureOnMorphisms" ) and
             CanCompute( C, "InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure" ) and
             CanCompute( C, "InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism" ) ) then
        return;
    fi;
    if not ( CanCompute( H, "IsProjective" ) and IsProjective( DistinguishedObjectOfHomomorphismStructure( C ) ) ) then
        return;
    fi;
    h := { X, Y } -> relation( UnderlyingCell( X ), UnderlyingCell( Y ) );
    SetRangeCategoryOfHomomorphismStructure( S, H );
    AddDistinguishedObjectOfHomomorphismStructure( S, cat -> DistinguishedObjectOfHomomorphismStructure( C ) );
    AddHomomorphismStructureOnObjects( S, { cat, X, Y } -> CokernelObject( h( X, Y ) ) );
    AddHomomorphismStructureOnMorphismsWithGivenObjects( S, function ( cat, U, f, g, V )
        local m, q;
        m := HomomorphismStructureOnMorphisms( UnderlyingCell( f ), UnderlyingCell( g ) );
        q := CokernelProjection( h( Source( f ), Target( g ) ) );
        return CokernelColift( h( Target( f ), Source( g ) ), PreCompose( m, q ) );
    end );
    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( S,
      function ( cat, f )
        local v;
        v := InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructure( UnderlyingCell( f ) );
        return PreCompose( v, CokernelProjection( h( Source( f ), Target( f ) ) ) );
    end );
    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( S,
      function ( cat, X, Y, v )
        local w;
        w := Lift( v, CokernelProjection( h( X, Y ) ) );
        return StableCategoryMorphism( X, InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
            UnderlyingCell( X ), UnderlyingCell( Y ), w ), Y );
    end );
end );

BindGlobal( "STABLE_CATEGORIES_BY_LIFT", function ( C, p )
    local S;
    S := STABLE_CATEGORIES_QUOTIENT( C, f -> IsLiftable( f, p( Target( f ) ) ) );
    STABLE_CATEGORIES_ADD_HOM( S, { X, Y } -> HomomorphismStructureOnMorphisms( IdentityMorphism( X ), p( Y ) ) );
    return S;
end );

InstallMethod( StableCategoryByClassOfLiftingObjects, [ IsCapCategory, IsFunction ],
  function ( C, p )
    local S;
    S := STABLE_CATEGORIES_BY_LIFT( C, p );
    Finalize( S );
    return S;
end );

InstallMethod( StableCategoryByClassOfColiftingObjects, [ IsCapCategory, IsFunction ],
  function ( C, i )
    local S;
    S := STABLE_CATEGORIES_QUOTIENT( C, f -> IsColiftable( i( Source( f ) ), f ) );
    STABLE_CATEGORIES_ADD_HOM( S, { X, Y } -> HomomorphismStructureOnMorphisms( i( X ), IdentityMorphism( Y ) ) );
    Finalize( S );
    return S;
end );

InstallMethod( StableCategoryOfFrobeniusCategory, [ IsCapCategory, IsFunction, IsFunction ],
  function ( C, i, p )
    local S, span;
    S := STABLE_CATEGORIES_BY_LIFT( C, p );
    SetIsTriangulatedCategory( S, true );
    AddShiftOfObjectByInteger( S, function ( cat, X, n )
        local step;
        for step in [ 1 .. AbsInt( n ) ] do
            if n > 0 then
                X := ShiftOfObject( X );
            else
                X := InverseShiftOfObject( X );
            fi;
        od;
        return X;
    end );
    AddShiftOfMorphismByIntegerWithGivenObjects( S, function ( cat, X, f, n, Y )
        local step;
        for step in [ 1 .. AbsInt( n ) ] do
            if n > 0 then
                f := ShiftOfMorphism( f );
            else
                f := InverseShiftOfMorphism( f );
            fi;
        od;
        return StableCategoryMorphism( X, UnderlyingCell( f ), Y );
    end );

    # Compare the two conflations with common kernel Omega X.
    AddUnitOfShiftAdjunctionWithGivenObject( S, function ( cat, X, Y )
        local e, k, j;
        e := p( UnderlyingCell( X ) );
        k := KernelEmbedding( e );
        j := i( Source( k ) );
        return StableCategoryMorphism( X, Colift( e, PreCompose( Colift( k, j ), CokernelProjection( j ) ) ), Y );
    end );
    AddInverseOfUnitOfShiftAdjunctionWithGivenObject( S, function ( cat, X, Y )
        local e, k, j;
        e := p( UnderlyingCell( X ) );
        k := KernelEmbedding( e );
        j := i( Source( k ) );
        return StableCategoryMorphism( Y, CokernelColift( j, PreCompose( Colift( j, k ), e ) ), X );
    end );

    # Dually compare the two conflations with common cokernel Sigma X.
    AddCounitOfShiftAdjunctionWithGivenObject( S, function ( cat, X, Y )
        local j, q, e;
        j := i( UnderlyingCell( X ) );
        q := CokernelProjection( j );
        e := p( Target( q ) );
        return StableCategoryMorphism( Y, Lift( PreCompose( KernelEmbedding( e ), Lift( e, q ) ), j ), X );
    end );
    AddInverseOfCounitOfShiftAdjunctionWithGivenObject( S, function ( cat, X, Y )
        local j, q, e;
        j := i( UnderlyingCell( X ) );
        q := CokernelProjection( j );
        e := p( Target( q ) );
        return StableCategoryMorphism( X, KernelLift( e, PreCompose( j, Lift( q, e ) ) ), Y );
    end );


    AddShiftOfObject( S, { cat, X } -> CokernelObject( i( UnderlyingCell( X ) ) ) / cat );
    AddInverseShiftOfObject( S, { cat, X } -> KernelObject( p( UnderlyingCell( X ) ) ) / cat );

    AddShiftOfMorphismWithGivenObjects( S, function ( cat, X, f, Y )
        local a, b, u;
        f := UnderlyingCell( f );
        a := i( Source( f ) );
        b := i( Target( f ) );
        u := Colift( a, PreCompose( f, b ) );
        return StableCategoryMorphism( X, CokernelColift( a, PreCompose( u, CokernelProjection( b ) ) ), Y );
    end );
    AddInverseShiftOfMorphismWithGivenObjects( S, function ( cat, X, f, Y )
        local a, b, u;
        f := UnderlyingCell( f );
        a := p( Source( f ) );
        b := p( Target( f ) );
        u := Lift( PreCompose( a, f ), b );
        return StableCategoryMorphism( X, KernelLift( b, PreCompose( KernelEmbedding( a ), u ) ), Y );
    end );

    # The pushout identifies i_X(x) with f(x).
    span := f -> [ i( Source( UnderlyingCell( f ) ) ), UnderlyingCell( f ) ];
    AddStandardConeObject( S, { cat, f } -> Pushout( span( f ) ) / cat );
    AddMorphismIntoStandardConeObjectWithGivenStandardConeObject( S,
      { cat, f, Z } -> StableCategoryMorphism( Target( f ), InjectionOfCofactorOfPushout( span( f ), 2 ), Z ) );
    AddMorphismFromStandardConeObjectWithGivenObjects( S, function ( cat, Z, f, X )
        local d, q;
        d := span( f );
        q := CokernelProjection( d[1] );
        return StableCategoryMorphism( Z, UniversalMorphismFromPushout( d,
            [ q, ZeroMorphism( Target( d[2] ), Target( q ) ) ] ), X );
    end );
    # A square need only commute modulo projectives. Extend its defect
    # across the inflation so the corrected square commutes in C.
    AddMorphismBetweenStandardConeObjectsWithGivenObjects( S, function ( cat, Z, square, W )
        local d, e, u, v, defect, correction, extension, j, l, m;
        d := span( square[1] );
        e := span( square[4] );
        u := UnderlyingCell( square[2] );
        v := UnderlyingCell( square[3] );
        defect := PreCompose( d[2], v ) - PreCompose( u, e[2] );
        correction := Colift( d[1], defect );
        extension := Colift( d[1], PreCompose( u, e[1] ) );
        j := InjectionOfCofactorOfPushout( e, 1 );
        l := InjectionOfCofactorOfPushout( e, 2 );
        m := PreCompose( extension, j ) + PreCompose( correction, l );
        return StableCategoryMorphism( Z, UniversalMorphismFromPushout( d, [ m, PreCompose( v, l ) ] ), W );
    end );
    STABLE_CATEGORIES_ADD_TRIANGLE_WITNESSES( S, i, p, span );
    Finalize( S );
    return S;
end );

InstallMethod( UnitOfShiftAdjunction, [ IsStableCategoryObject ],
  X -> UnitOfShiftAdjunctionWithGivenObject( X, ShiftOfObject( InverseShiftOfObject( X ) ) ) );

InstallMethod( InverseOfUnitOfShiftAdjunction, [ IsStableCategoryObject ],
  X -> InverseOfUnitOfShiftAdjunctionWithGivenObject( X, ShiftOfObject( InverseShiftOfObject( X ) ) ) );

InstallMethod( CounitOfShiftAdjunction, [ IsStableCategoryObject ],
  X -> CounitOfShiftAdjunctionWithGivenObject( X, InverseShiftOfObject( ShiftOfObject( X ) ) ) );

InstallMethod( InverseOfCounitOfShiftAdjunction, [ IsStableCategoryObject ],
  X -> InverseOfCounitOfShiftAdjunctionWithGivenObject( X, InverseShiftOfObject( ShiftOfObject( X ) ) ) );
