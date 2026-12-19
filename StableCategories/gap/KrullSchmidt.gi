# SPDX-License-Identifier: GPL-2.0-or-later

# Older FpLinearCategories releases lack the quotient lifting operation.
if IsBoundGlobal( "StrictifyIdempotent" ) then

InstallMethod( SplittingOfIdempotent, [ IsStableCategory, IsStableCategoryMorphism ],
  function ( S, w )
    local X, s, Y;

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

# A quotient given just by an ideal predicate need not expose Hom bases.
# Each ambient summand with local endomorphism ring either vanishes or
# retains a local endomorphism ring, since its stable ring is a quotient.
BindGlobal( "STABLE_CATEGORIES_HAS_HOM_COORDINATES",
    S -> CanCompute( S, "BasisOfExternalHom" ) and CanCompute( S, "CoefficientsOfMorphism" ) );

InstallMethod( KrullSchmidtDecomposition, [ IsStableCategory, IsStableCategoryObject ],
  function ( S, X )
    local d, keep, descend;

    if STABLE_CATEGORIES_HAS_HOM_COORDINATES( S ) then
        TryNextMethod( );
    fi;
    if not IsIdenticalObj( S, CapCategory( X ) ) then
        Error( "the object must belong to the supplied stable category" );
    fi;
    d := KrullSchmidtDecomposition( UnderlyingCell( X ) );
    keep := Filtered( [ 1 .. Length( d.summands ) ],
        i -> not IsZeroForMorphisms( S, d.idempotents[i] / S ) );
    descend := cells -> List( cells{keep}, a -> a / S );
    return rec( summands := descend( d.summands ), idempotents := descend( d.idempotents ),
        embeddings := descend( d.embeddings ), projections := descend( d.projections ) );
end );

InstallMethod( PrimitiveIdempotentsOfObject, [ IsStableCategory, IsStableCategoryObject ],
  function ( S, X )
    if STABLE_CATEGORIES_HAS_HOM_COORDINATES( S ) then
        TryNextMethod( );
    fi;
    return KrullSchmidtDecomposition( S, X ).idempotents;
end );

fi;
