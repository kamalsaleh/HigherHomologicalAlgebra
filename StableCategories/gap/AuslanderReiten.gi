# SPDX-License-Identifier: GPL-2.0-or-later

# Work with an ambient indecomposable even when the representative
# contains projective summands. Keep the inclusion and projection to
# transport the two adjacent arrows back to the requested stable object.
BindGlobal( "STABLE_CATEGORIES_AR_SUMMAND", function ( S, X )
    local d, indices, j;

    d := KrullSchmidtDecompositionOfObject( AmbientCategory( S ), UnderlyingCell( X ) );
    indices := Filtered( [ 1 .. Length( d[1] ) ], j ->
        not IsZeroForObjects( S, Source( d[1][j] ) / S ) );
    if Length( indices ) <> 1 then
        return fail;
    fi;
    j := indices[1];
    return [ d[1][j] / S, d[2][j] / S ];
end );

BindGlobal( "STABLE_CATEGORIES_ADD_AR_TRIANGLES", function ( S, C, i, p, E )
    local admissible;

    if ( IsBound( E.isConflation ) and not CanCompute( C, "IsConflationPair" ) ) or
       not ( HasIsAbelianCategory( C ) and IsAbelianCategory( C ) and
             CanCompute( C, "KrullSchmidtDecompositionOfObject" ) ) then
        return;
    fi;

    # An ambient exact sequence need not belong to a smaller exact structure.
    admissible := pair -> pair <> fail and ( not IsBound( E.isConflation ) or
        E.isConflation( pair[1], pair[2] ) );

    if CanCompute( C, "AlmostSplitSequenceEndingInOrFail" ) then
        if HasIsHomFiniteLinearCategory( C ) and IsHomFiniteLinearCategory( C ) and
           HasIsCategoryWithRightAlmostSplitMorphisms( C ) and IsCategoryWithRightAlmostSplitMorphisms( C ) then
            SetIsCategoryWithRightAlmostSplitMorphisms( S, true );
            SetIsCategoryWithRightSerreDuality( S, true );
        fi;
        AddAuslanderReitenTriangleEndingInOrFail( S, function ( cat, X )
            local summand, pair, a, u, d;

            summand := STABLE_CATEGORIES_AR_SUMMAND( cat, X );
            if summand = fail then
                return fail;
            fi;
            pair := AlmostSplitSequenceEndingInOrFail( C, Source( UnderlyingCell( summand[1] ) ) );
            if not admissible( pair ) then
                return fail;
            fi;
            # Same sign as ConnectingMorphismOfConflation.
            a := i( Source( pair[1] ) );
            u := E.ExactInjectiveColift( pair[1], a );
            d := E.ColiftAlongDeflation( pair[2], -PreCompose( C, u, E.ExactCokernelProjection( a ) ) );
            return [ pair[1] / cat, PreCompose( cat, pair[2] / cat, summand[1] ),
                PreCompose( cat, summand[2], d / cat ) ];
        end );
    fi;

    if CanCompute( C, "AlmostSplitSequenceStartingInOrFail" ) then
        if HasIsHomFiniteLinearCategory( C ) and IsHomFiniteLinearCategory( C ) and
           HasIsCategoryWithLeftAlmostSplitMorphisms( C ) and IsCategoryWithLeftAlmostSplitMorphisms( C ) then
            SetIsCategoryWithLeftAlmostSplitMorphisms( S, true );
            SetIsCategoryWithLeftSerreDuality( S, true );
        fi;
        AddAuslanderReitenTriangleStartingInOrFail( S, function ( cat, X )
            local summand, pair, b, v, e;

            summand := STABLE_CATEGORIES_AR_SUMMAND( cat, X );
            if summand = fail then
                return fail;
            fi;
            pair := AlmostSplitSequenceStartingInOrFail( C, Source( UnderlyingCell( summand[1] ) ) );
            if not admissible( pair ) then
                return fail;
            fi;
            # The backward rotation uses the negative desuspension of d.
            b := p( Range( pair[2] ) );
            v := E.ExactProjectiveLift( b, pair[2] );
            e := E.LiftAlongInflation( pair[1], PreCompose( C, E.ExactKernelEmbedding( b ), v ) );
            return [ PreCompose( cat, e / cat, summand[1] ),
                PreCompose( cat, summand[2], pair[1] / cat ), pair[2] / cat ];
        end );
    fi;
end );
