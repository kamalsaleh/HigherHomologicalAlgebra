# SPDX-License-Identifier: GPL-2.0-or-later

# Compatibility for objects whose terms split individually even when
# the base category has no uniform splitting operation.
if IsBoundGlobal( "CanSplitIdempotents" ) then

# The degreewise algorithm below needs a finite interval and splittings
# on every term. Do not promise this for arbitrary unbounded complexes.
InstallMethod( CanSplitIdempotents, [ IsComplexesCategory, IsChainOrCochainComplex ],
  function ( C, X )
    local lo, hi;

    if CanSplitIdempotents( C ) then
        return true;
    fi;
    lo := LowerBound( X );
    hi := UpperBound( X );
    return IsInt( lo ) and IsInt( hi ) and lo <= hi and
        ForAll( [ lo .. hi ], j -> CanSplitIdempotents( CapCategory( X[j] ), X[j] ) );
end );

fi;

# Restrict each differential to the two consecutive retracts.
InstallMethod( SplittingOfIdempotent, [ IsComplexesCategory, IsChainOrCochainMorphism ],
  function ( C, e )
    local X, lo, hi, parts, step, start, diffs, Y, i, p;
    if CanCompute( C, "IdempotentSplitting" ) then
        TryNextMethod( );
    fi;

    X := Source( e );
    if not IsIdenticalObj( C, CapCategory( e ) ) or not IsEqualForObjects( C, X, Range( e ) ) then
        Error( "expected an endomorphism in the supplied complex category" );
    fi;
    lo := LowerBound( X );
    hi := UpperBound( X );
    if not IsInt( lo ) or not IsInt( hi ) or hi < lo then
        TryNextMethod( );
    fi;
    if not IsCongruentForMorphisms( C, PreCompose( C, e, e ), e ) then
        Error( "expected a strict idempotent" );
    fi;
    parts := List( [ lo .. hi ], j -> SplittingOfIdempotent( e[j] ) );
    if lo = hi then
        Y := CreateComplex( C, parts[1].summand, lo );
    else
        if IsComplexesCategoryByCochains( C ) then
            step := 1;
            start := lo;
        else
            step := -1;
            start := lo + 1;
        fi;
        diffs := List( [ start .. start + hi - lo - 1 ], j ->
            PreCompose( parts[j-lo+1].inclusion,
                PreCompose( X^j, parts[j+step-lo+1].projection ) ) );
        Y := CreateComplex( C, diffs, start );
    fi;
    i := CreateComplexMorphism( C, Y, List( parts, s -> s.inclusion ), lo, X );
    p := CreateComplexMorphism( C, X, List( parts, s -> s.projection ), lo, Y );
    return rec( summand := Y, inclusion := i, projection := p );
end );

# A representative need only be idempotent up to homotopy. First lift
# its class to a strict projector, then descend the splitting maps.
if IsBoundGlobal( "StrictifyIdempotent" ) then
InstallMethod( SplittingOfIdempotent, [ IsHomotopyCategory, IsHomotopyCategoryMorphism ],
  function ( K, w )
    local X, s, Y;
    if CanCompute( K, "IdempotentSplitting" ) then
        TryNextMethod( );
    fi;

    if not IsIdenticalObj( K, CapCategory( w ) ) then
        Error( "the idempotent must belong to the supplied homotopy category" );
    fi;
    X := UnderlyingCell( Source( w ) );
    if not IsInt( LowerBound( X ) ) or not IsInt( UpperBound( X ) ) then
        TryNextMethod( );
    fi;
    s := SplittingOfIdempotent( StrictifyIdempotent( w ) );
    Y := ObjectConstructor( K, s.summand );
    return rec( summand := Y,
        inclusion := MorphismConstructor( K, Y, s.inclusion, Source( w ) ),
        projection := MorphismConstructor( K, Source( w ), s.projection, Y ) );
end );
fi;
