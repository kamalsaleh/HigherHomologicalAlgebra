# SPDX-License-Identifier: GPL-2.0-or-later

BindGlobal( "DERIVED_AUGMENTATION_BELOW", function( X, targets )
    local l;
    l := Minimum( LowerBound( X ), Minimum( List( targets, LowerBound ) ) ) - 1;
    if l = infinity then
        return IdentityMorphism( X );
    elif not IsInt( l ) then
        Error( "finite projective approximation requires bounded-below complexes" );
    fi;
    return DERIVED_FINITE_AUGMENTATION( X, l );
end );

# For bounded X,Y use Hom_K(P_l X,Y), where P_l is the good
# truncation of a projective resolution below both complexes.
# A deeper cutoff gives the same Hom object up to the isomorphism
# induced by the comparison of the two augmentations.
InstallGlobalFunction( INSTALL_DERIVED_FINITE_HOM, function( D )
    local K, H, augmentation, model;

    K := UnderlyingCategory( D );
    H := HomomorphismStructureOnMorphisms;
    augmentation := DERIVED_AUGMENTATION_BELOW;
    model := { X, Y } -> augmentation( UnderlyingCell( X ), [ UnderlyingCell( Y ) ] );

    AddHomomorphismStructureOnObjects( D, { D, X, Y } ->
        HomomorphismStructureOnObjects( K, Source( model( X, Y ) ), UnderlyingCell( Y ) ) );

    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( D,
      function( D, X, Y, eta )
        local p, a;
        p := model( X, Y );
        a := InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism(
            K, Source( p ), UnderlyingCell( Y ), eta );
        return MorphismConstructor( X, [ p, a ], Y );
    end );

    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( D,
      function( D, I, f, T )
        local p, pair, q, a;
        p := model( Source( f ), Range( f ) );
        pair := DefiningPairOfMorphisms( f );
        if IsIdenticalObj( p, pair[1] ) then
            a := pair[2];
        else
            q := augmentation( Range( p ), [ Source( pair[1] ), Range( pair[2] ) ] );
            a := DERIVED_CATEGORIES_ROOF_MAP( f, q );
            if not IsIdenticalObj( p, q ) then
                a := Colift( Lift( q, p ), a );
            fi;
        fi;
        return InterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects(
            K, I, a, T );
    end );

    # f : X' -> X and g : Y <-s- B -b-> Y'. Choose Q over X'
    # deep enough to lift f to P_l X and to compare with P_m X'.
    # Invert H(Q,s) in the range category, where it is an isomorphism.
    AddHomomorphismStructureOnMorphismsWithGivenObjects( D, function( D, S, f, g, T )
        local p, r, pair, q, u, v, id;
        p := model( Range( f ), Source( g ) );
        r := model( Source( f ), Range( g ) );
        pair := DefiningPairOfMorphisms( g );
        q := augmentation( Range( r ), [ Source( p ), Source( r ), Source( pair[1] ),
            Source( DefiningPairOfMorphisms( f )[1] ) ] );
        u := Lift( DERIVED_CATEGORIES_ROOF_MAP( f, q ), p );
        v := Lift( q, r );
        id := IdentityMorphism( Source( q ) );
        return PreCompose( [
            H( u, IdentityMorphism( Range( pair[1] ) ) ),
            InverseForMorphisms( H( id, pair[1] ) ),
            H( id, pair[2] ),
            InverseForMorphisms( H( v, IdentityMorphism( Range( pair[2] ) ) ) ) ] );
    end );
end );
