# SPDX-License-Identifier: GPL-2.0-or-later

# The triangle of X <-s- Z -a-> Y is obtained from the triangle of a
# by changing its first vertex along s. Only the boundary changes.
InstallGlobalFunction( INSTALL_DERIVED_TRIANGLES, function( D )
    local pair, numerator, localize, rotation, inverseRotation, K, refine, complete, octahedron, witness;

    K := UnderlyingCategory( D );
    pair := DefiningPairOfMorphisms;
    numerator := f -> pair( f )[2];
    localize := { X, a, Y } -> MorphismConstructor( X, [ IdentityMorphism( Source( a ) ), a ], Y );

    SetIsAdditiveCategory( D, true );
    AddDirectSum( D, { D, objects } -> ObjectConstructor( D, DirectSum( K, List( objects, UnderlyingCell ) ) ) );
    AddInjectionOfCofactorOfDirectSumWithGivenDirectSum( D, { D, objects, i, S } ->
        localize( objects[i], InjectionOfCofactorOfDirectSumWithGivenDirectSum(
            K, List( objects, UnderlyingCell ), i, UnderlyingCell( S ) ), S ) );
    AddProjectionInFactorOfDirectSumWithGivenDirectSum( D, { D, objects, i, S } ->
        localize( S, ProjectionInFactorOfDirectSumWithGivenDirectSum(
            K, List( objects, UnderlyingCell ), i, UnderlyingCell( S ) ), objects[i] ) );

    SetIsTriangulatedCategory( D, true );
    AddShiftOfObjectByInteger( D, { D, X, n } ->
        ObjectConstructor( D, ShiftOfObjectByInteger( K, UnderlyingCell( X ), n ) ) );
    AddShiftOfMorphismByIntegerWithGivenObjects( D, { D, X, f, n, Y } ->
        MorphismConstructor( X, List( pair( f ), a -> ShiftOfMorphismByInteger( K, a, n ) ), Y ) );

    AddUnitOfShiftAdjunctionWithGivenObject( D, { D, X, Y } -> IdentityMorphism( D, X ) );
    AddInverseOfUnitOfShiftAdjunctionWithGivenObject( D, { D, X, Y } -> IdentityMorphism( D, X ) );
    AddCounitOfShiftAdjunctionWithGivenObject( D, { D, X, Y } -> IdentityMorphism( D, X ) );
    AddInverseOfCounitOfShiftAdjunctionWithGivenObject( D, { D, X, Y } -> IdentityMorphism( D, X ) );

    AddStandardConeObject( D, { D, f } -> ObjectConstructor( D, StandardConeObject( K, numerator( f ) ) ) );
    AddMorphismIntoStandardConeObjectWithGivenStandardConeObject( D, { D, f, C } ->
        localize( Range( f ), MorphismIntoStandardConeObject( K, numerator( f ) ), C ) );
    AddMorphismFromStandardConeObjectWithGivenObjects( D, { D, C, f, X } ->
        localize( C, PreCompose( MorphismFromStandardConeObject( numerator( f ) ),
            ShiftOfMorphism( pair( f )[1] ) ), X ) );

    rotation := { X, f, C } -> MorphismConstructor( X,
        [ ShiftOfMorphism( pair( f )[1] ), WitnessIsomorphismIntoStandardConeObjectByRotationAxiom( numerator( f ) ) ], C );
    AddWitnessIsomorphismIntoStandardConeObjectByRotationAxiomWithGivenObjects( D,
        { D, X, f, C } -> rotation( X, f, C ) );
    AddWitnessIsomorphismFromStandardConeObjectByRotationAxiomWithGivenObjects( D,
        { D, C, f, X } -> InverseForMorphisms( rotation( X, f, C ) ) );

    # The inverse rotation starts with -p[-1] followed by s.
    inverseRotation := function( Y, f, C )
        local a, b, c;
        a := numerator( f );
        b := DomainMorphismByInverseRotationAxiom( a );
        c := MorphismBetweenStandardConeObjects( b, IdentityMorphism( Source( b ) ),
            pair( f )[1], numerator( DomainMorphismByInverseRotationAxiom( f ) ) );
        return localize( Y, PreCompose( WitnessIsomorphismIntoStandardConeObjectByInverseRotationAxiom( a ), c ), C );
    end;
    AddWitnessIsomorphismIntoStandardConeObjectByInverseRotationAxiomWithGivenObjects( D,
        { D, Y, f, C } -> inverseRotation( Y, f, C ) );
    AddWitnessIsomorphismFromStandardConeObjectByInverseRotationAxiomWithGivenObjects( D,
        { D, C, f, Y } -> InverseForMorphisms( inverseRotation( Y, f, C ) ) );

    refine := DERIVED_ROOF_REFINEMENT;
    complete := function( x, y )
        local e;
        e := QuasiIsomorphismMakingMorphismZeroUpToHomotopyOrFail( x - y );
        if e = fail then
            Error( "no homotopy refinement found for the supplied diagram" );
        fi;
        return e;
    end;

    # For f v = u g, first align the top arrow with the denominator
    # of v. Then refine its source twice to reach the apex of g.
    AddMorphismBetweenStandardConeObjectsWithGivenObjects( D, function( D, S, square, T )
        local f, u, v, g, r, s, t, a, b, e, y, left, right;
        f := pair( square[1] );
        u := pair( square[2] );
        v := pair( square[3] );
        g := pair( square[4] );
        r := refine( f[2], v[1] );
        s := refine( PreCompose( r[1], f[1] ), u[1] );
        t := refine( PreCompose( s[2], u[2] ), g[1] );
        a := PreCompose( t[1], s[1] );
        b := PreCompose( a, r[2] );
        e := complete( PreCompose( b, v[2] ), PreCompose( t[2], g[2] ) );
        y := PreCompose( e, b );
        left := MorphismBetweenStandardConeObjects( y, PreCompose( [ e, a, r[1] ] ), v[1], f[2] );
        right := MorphismBetweenStandardConeObjects( y, PreCompose( e, t[2] ), v[2], g[2] );
        return MorphismConstructor( S, [ left, right ], T );
    end );

    # The homotopy octahedron for y,b transports to the roofs via
    # cf : Cone(y) -> Cone(a) and ch : Cone(y b) -> Cone(h_numerator).
    # If h was supplied independently, align its denominator first.
    octahedron := FunctionWithCache( function( f, g, h )
        local a, b, c, r, p, y, k, z, s, e, cf, ch;
        a := pair( f );
        b := pair( g );
        c := pair( h );
        r := refine( a[2], b[1] );
        p := r[1];
        y := r[2];
        k := PreCompose( y, b[2] );
        z := PreCompose( p, a[1] );
        if IsEqualForObjects( Source( z ), Source( c[1] ) ) and
           IsEqualForMorphisms( z, c[1] ) and IsEqualForMorphisms( k, c[2] ) then
            ch := IdentityMorphism( StandardConeObject( k ) );
        else
            s := refine( z, c[1] );
            e := complete( PreCompose( s[1], k ), PreCompose( s[2], c[2] ) );
            p := PreCompose( [ e, s[1], p ] );
            y := PreCompose( [ e, s[1], y ] );
            k := PreCompose( y, b[2] );
            ch := MorphismBetweenStandardConeObjects( k, PreCompose( e, s[2] ),
                IdentityMorphism( Range( k ) ), c[2] );
        fi;
        cf := MorphismBetweenStandardConeObjects( y, p, b[1], a[2] );
        return rec( y := y, b := b[2], k := k, cf := cf, ch := ch );
    end );

    AddDomainMorphismByOctahedralAxiomWithGivenObjects( D, function( D, S, f, g, h, T )
        local o, d;
        o := octahedron( f, g, h );
        d := DomainMorphismByOctahedralAxiom( o.y, o.b, o.k );
        return MorphismConstructor( S, [ o.cf, PreCompose( d, o.ch ) ], T );
    end );
    AddMorphismIntoConeObjectByOctahedralAxiomWithGivenObjects( D, function( D, S, f, g, h, T )
        local o;
        o := octahedron( f, g, h );
        return MorphismConstructor( S, [ o.ch, MorphismIntoConeObjectByOctahedralAxiom( o.y, o.b, o.k ) ], T );
    end );

    witness := function( S, f, g, h, T )
        local o, d, w, m;
        o := octahedron( f, g, h );
        d := DomainMorphismByOctahedralAxiom( o.y, o.b, o.k );
        w := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( o.y, o.b, o.k );
        m := MorphismBetweenStandardConeObjects( d, IdentityMorphism( Source( d ) ),
            o.ch, numerator( DomainMorphismByOctahedralAxiom( f, g, h ) ) );
        return localize( S, PreCompose( w, m ), T );
    end;
    AddWitnessIsomorphismIntoStandardConeObjectByOctahedralAxiomWithGivenObjects( D,
        { D, S, f, g, h, T } -> witness( S, f, g, h, T ) );
    AddWitnessIsomorphismFromStandardConeObjectByOctahedralAxiomWithGivenObjects( D,
        { D, T, f, g, h, S } -> InverseForMorphisms( witness( S, f, g, h, T ) ) );
end );
