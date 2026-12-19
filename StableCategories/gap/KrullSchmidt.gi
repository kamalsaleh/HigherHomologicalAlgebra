# SPDX-License-Identifier: GPL-2.0-or-later

# Compatibility for ambient objects with individual splittings but no
# uniform CAP operation. Otherwise use the generic quotient derivation.
if IsBoundGlobal( "StrictifyIdempotent" ) then

InstallMethod( SplittingOfIdempotent, [ IsStableCategory, IsStableCategoryMorphism ],
  function ( S, w )
    local X, s, Y;
    if CanCompute( S, "IdempotentSplitting" ) then
        TryNextMethod( );
    fi;

    if not IsIdenticalObj( S, CapCategory( w ) ) then
        Error( "the idempotent must belong to the supplied stable category" );
    fi;
    X := Source( w );
    # Keep the generic identity and zero cases independent of coordinates.
    if IsZeroForMorphisms( S, w ) or
       ( IsEqualForObjects( S, X, Range( w ) ) and
         IsCongruentForMorphisms( S, w, IdentityMorphism( S, X ) ) ) then
        TryNextMethod( );
    fi;
    s := SplittingOfIdempotent( StrictifyIdempotent( w ) );
    Y := StableCategoryObject( S, s.summand );
    return rec( summand := Y,
        inclusion := StableCategoryMorphism( Y, s.inclusion, X ),
        projection := StableCategoryMorphism( X, s.projection, Y ) );
end );

fi;
