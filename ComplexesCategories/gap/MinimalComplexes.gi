# SPDX-License-Identifier: GPL-2.0-or-later

# Work in the original terms throughout. Each active summand is stored
# as [inclusion, projection]. Never modify the cached decomposition.
BindGlobal( "COMPLEXES_ACTIVE_SUMMANDS", function( A, X )
    local dec;
    if CanCompute( A, "KrullSchmidtDecompositionOfObject" ) then
        dec := KrullSchmidtDecompositionOfObject( A, X );
    elif CanCompute( A, "KrullSchmidtDecompositionOfObjectOrFail" ) then
        dec := KrullSchmidtDecompositionOfObjectOrFail( A, X );
    else
        return fail;
    fi;
    if dec = fail then
        return fail;
    fi;
    return ListN( dec[1], dec[2], { i, p } -> [ i, p ] );
end );

# Between indecomposables a nonradical component is invertible.
BindGlobal( "COMPLEXES_INVERTIBLE_COMPONENT", function( d, sources, targets )
    local a, b, m;
    for a in sources do
        for b in targets do
            m := PreCompose( [ a[1], d, b[2] ] );
            if IsIsomorphism( m ) then
                return [ a, b, InverseForMorphisms( m ) ];
            fi;
        od;
    od;
    return fail;
end );

BindGlobal( "COMPLEXES_SUMMAND_MAPS", function( A, X, pairs )
    local terms, Y;
    terms := List( pairs, pair -> Source( pair[1] ) );
    Y := DirectSum( A, terms );
    return [ UniversalMorphismFromDirectSumWithGivenDirectSum( A, terms, X,
                 List( pairs, pair -> pair[1] ), Y ),
             UniversalMorphismIntoDirectSumWithGivenDirectSum( A, terms, X,
                 List( pairs, pair -> pair[2] ), Y ) ];
end );

# The two new disk maps have components (u, d u) and (r d, r)
# in conventional composition order, where r d u = 1. Subtract their
# projections from the remaining summands. This performs the Schur
# complement and simultaneously changes both adjacent differentials.
BindGlobal( "COMPLEXES_CANCEL_COMPONENT", function( d, sources, targets, pivot )
    local u, r, du, rd, left, right;
    u := pivot[1][1];
    r := PreCompose( pivot[2][2], pivot[3] );
    du := PreCompose( u, d );
    rd := PreCompose( d, r );
    left := List( Filtered( sources, a -> not IsIdenticalObj( a, pivot[1] ) ),
        a -> [ a[1] - PreCompose( [ a[1], rd, u ] ), a[2] ] );
    right := List( Filtered( targets, b -> not IsIdenticalObj( b, pivot[2] ) ),
        b -> [ b[1], b[2] - PreCompose( [ r, du, b[2] ] ) ] );
    return [ left, right, [ u, rd ], [ du, r ] ];
end );

InstallMethod( MinimalComplexDecompositionOrFail, [ IsChainOrCochainComplex ],
  function( C )
    local K, A, l, u, s, degrees, active, disks, h, i, j, d, pivot,
          step, split, minimal, contractible, homotopy;
    K := CapCategory( C );
    A := UnderlyingCategory( K );
    l := LowerBound( C );
    u := UpperBound( C );
    s := COMPLEXES_DIFFERENTIAL_STEP( K );
    if not IsInt( l ) or not IsInt( u ) then
        return fail;
    fi;
    degrees := [ l .. u ];
    active := List( degrees, i -> fail );
    disks := List( degrees, i -> [] );
    h := List( degrees, i -> ZeroMorphism( A, C[i], C[i-s] ) );
    for i in [ 1 .. Length( degrees ) ] do
        j := i+s;
        if j < 1 or j > Length( degrees ) then
            continue;
        fi;
        d := C^degrees[i];
        # A radical test on a large direct sum can require the entire
        # endomorphism algebra. Test the small components first.
        if CanCompute( A, "IsZeroForMorphisms" ) and IsZeroForMorphisms( A, d ) then
            continue;
        fi;
        if active[i] = fail then
            active[i] := COMPLEXES_ACTIVE_SUMMANDS( A, C[degrees[i]] );
        fi;
        if active[j] = fail then
            active[j] := COMPLEXES_ACTIVE_SUMMANDS( A, C[degrees[j]] );
        fi;
        if active[i] = fail or active[j] = fail or not CanCompute( A, "IsIsomorphism" )
           or not CanCompute( A, "InverseForMorphisms" ) then
            if CanCompute( A, "IsInRadical" ) and IsInRadical( A, d ) then
                continue;
            fi;
            # An invertible differential itself is a disk, even when
            # its terms cannot be decomposed. Its neighbours are zero.
            if CanCompute( A, "IsIsomorphism" ) and CanCompute( A, "InverseForMorphisms" )
               and IsIsomorphism( A, d ) then
                active[i] := [];
                active[j] := [];
                disks[i] := [ ListWithIdenticalEntries( 2, IdentityMorphism( Source( d ) ) ) ];
                disks[j] := [ [ d, InverseForMorphisms( d ) ] ];
                h[j] := InverseForMorphisms( d );
                continue;
            fi;
            return fail;
        fi;
        pivot := COMPLEXES_INVERTIBLE_COMPONENT( d, active[i], active[j] );
        while pivot <> fail do
            step := COMPLEXES_CANCEL_COMPONENT( d, active[i], active[j], pivot );
            active[i] := step[1];
            active[j] := step[2];
            Add( disks[i], step[3] );
            Add( disks[j], step[4] );
            h[j] := h[j] + PreCompose( step[4][2], step[3][1] );
            pivot := COMPLEXES_INVERTIBLE_COMPONENT( d, active[i], active[j] );
        od;
    od;
    split := function( parts )
        local maps;
        maps := List( [ 1 .. Length( degrees ) ], function( k )
            if parts[k] = fail then
                return ListWithIdenticalEntries( 2, IdentityMorphism( C[degrees[k]] ) );
            fi;
            return COMPLEXES_SUMMAND_MAPS( A, C[degrees[k]], parts[k] );
        end );
        return COMPLEXES_BOUNDED_RETRACT( K, C, maps, { a, f, b } -> PreCompose( [ a, f, b ] ) );
    end;
    homotopy := AsZFunction( function( n )
        if n < l or n > u then
            return ZeroMorphism( A, C[n], C[n-s] );
        fi;
        return h[n-l+1];
    end );
    if ForAll( disks, IsEmpty ) then
        minimal := ListWithIdenticalEntries( 2, IdentityMorphism( C ) );
        contractible := [ UniversalMorphismFromZeroObject( K, C ), UniversalMorphismIntoZeroObject( K, C ) ];
    else
        minimal := split( active );
        contractible := split( disks );
    fi;
    return [ [ minimal[1], contractible[1] ], [ minimal[2], contractible[2] ], homotopy ];
end );

# Membership in the radical is entrywise for biproducts. Checking the
# small Hom spaces avoids building a radical basis for a large matrix.
BindGlobal( "COMPLEXES_RADICAL_DIFFERENTIAL", function( A, d )
    local inc, proj;
    if CanCompute( A, "KrullSchmidtDecompositionOfObject" ) then
        inc := KrullSchmidtDecompositionOfObject( A, Source( d ) )[1];
        proj := KrullSchmidtDecompositionOfObject( A, Range( d ) )[2];
        return ForAll( inc, i -> ForAll( proj, p -> IsInRadical( A, PreCompose( [ i, d, p ] ) ) ) );
    fi;
    return IsInRadical( A, d );
end );

InstallMethod( IsMinimalComplex, [ IsChainOrCochainComplex ],
  function( C )
    local A, l, u, s, dec;
    A := UnderlyingCategory( CapCategory( C ) );
    l := LowerBound( C );
    u := UpperBound( C );
    if IsInt( l ) and IsInt( u ) and CanCompute( A, "IsInRadical" ) then
        s := COMPLEXES_DIFFERENTIAL_STEP( CapCategory( C ) );
        return ForAll( [ l .. u ], i -> i+s < l or i+s > u or COMPLEXES_RADICAL_DIFFERENTIAL( A, C^i ) );
    fi;
    dec := MinimalComplexDecompositionOrFail( C );
    if dec = fail then
        TryNextMethod();
    fi;
    return IsIdenticalObj( Source( dec[1][1] ), C );
end );

InstallMethod( MinimalComplexOrFail, [ IsChainOrCochainComplex ],
  function( C )
    local dec;
    dec := MinimalComplexDecompositionOrFail( C );
    if dec = fail then
        return fail;
    fi;
    return Source( dec[1][1] );
end );

InstallMethod( MinimalComplex, [ IsChainOrCochainComplex ],
  function( C )
    local M;
    M := MinimalComplexOrFail( C );
    if M = fail then
        Error( "minimal splitting unavailable for this complex" );
    fi;
    return M;
end );

InstallMethod( ContractibleSummand, [ IsChainOrCochainComplex ],
  function( C )
    local dec;
    dec := MinimalComplexDecompositionOrFail( C );
    if dec = fail then
        Error( "minimal splitting unavailable for this complex" );
    fi;
    return Source( dec[1][2] );
end );
