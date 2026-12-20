# SPDX-License-Identifier: GPL-2.0-or-later

# Let P -> X be a bounded-above projective resolution and let T be
# its good truncation at l below X. The augmentation q : T -> X
# induces an isomorphism End_K(T) -> End_D(X) after conjugation.
# Indeed maps P -> T factor through T since T vanishes below l,
# and their homotopies descend as well. Hence End_K(T) = Hom_K(P,T),
# which computes Hom_D(X,T). In particular a lift of a derived
# projector is already idempotent up to homotopy on T.
InstallGlobalFunction( INSTALL_DERIVED_IDEMPOTENT_SPLITTING, function( D )
    local K, split;
    K := UnderlyingCategory( D );
    if not CanCompute( K, "Lift" ) then
        return;
    fi;

    if HasIsKrullSchmidtCategory( K ) and IsKrullSchmidtCategory( K ) then
        SetIsKrullSchmidtCategory( D, true );
    fi;

    split := function( e, operation )
        local X, pair, q, a, s, Y;
        X := Source( e );
        pair := DefiningPairOfMorphisms( e );
        # Resolve below the apex as well, so q lifts through the denominator.
        q := DERIVED_AUGMENTATION_BELOW( UnderlyingCell( X ), [ Source( pair[1] ) ] );
        a := DERIVED_CATEGORIES_ROOF_MAP( e, q );
        s := operation( K, Lift( a, q ) );
        if IsIdenticalObj( s, fail ) then
            return fail;
        fi;
        Y := ObjectConstructor( D, Source( s[1] ) );
        return [ MorphismConstructor( Y, [ IdentityMorphism( Source( s[1] ) ), PreCompose( s[1], q ) ], X ),
                 MorphismConstructor( X, [ q, s[2] ], Y ) ];
    end;

    if CanCompute( K, "IdempotentSplitting" ) then
        AddIdempotentSplitting( D, { D, e } -> split( e, IdempotentSplitting ) );
    elif CanCompute( K, "IdempotentSplittingOrFail" ) then
        AddIdempotentSplittingOrFail( D, { D, e } -> split( e, IdempotentSplittingOrFail ) );
    fi;
end );
