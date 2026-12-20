# SPDX-License-Identifier: GPL-2.0-or-later

# The triangle of X <-s- Z -a-> Y is obtained from the triangle of a
# by changing its first vertex along s. Only the boundary changes.
InstallGlobalFunction( INSTALL_DERIVED_TRIANGLES, function( D )
    local pair, numerator, localize, rotation, inverseRotation, A, K, data, transport, octahedron;

    K := UnderlyingCategory( D );
    A := DefiningCategory( D );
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

    # A square in D need not commute in K. Pass to bounded projective
    # representatives, where equality in D is homotopy in K.
    if not ( HasIsAbelianCategoryWithEnoughProjectives( A ) and IsAbelianCategoryWithEnoughProjectives( A ) )
       or not CanCompute( K, "Lift" ) then
        return;
    fi;

    data := DERIVED_PROJECTIVE_CONE_DATA;
    transport := { S, f, m, g, T } -> MorphismConstructor( S,
        [ data( f ).comparison, PreCompose( m, data( g ).comparison ) ], T );

    AddMorphismBetweenStandardConeObjectsWithGivenObjects( D, function( D, S, square, T )
        local maps;
        maps := List( square, f -> data( f ).map );
        return transport( S, square[1], CallFuncList( MorphismBetweenStandardConeObjects, maps ), square[4], T );
    end );

    # Use the same homotopy in all faces of the projective octahedron.
    # In particular the first map has roof (c_f, d c_h), so the last
    # comparison lands in Cone(d c_h), not in Cone(d).
    AddDomainMorphismByOctahedralAxiomWithGivenObjects( D, { D, S, f, g, h, T } ->
        transport( S, f, DomainMorphismByOctahedralAxiom( data( f ).map, data( g ).map, data( h ).map ), h, T ) );
    AddMorphismIntoConeObjectByOctahedralAxiomWithGivenObjects( D, { D, S, f, g, h, T } ->
        transport( S, h, MorphismIntoConeObjectByOctahedralAxiom( data( f ).map, data( g ).map, data( h ).map ), g, T ) );

    octahedron := function( S, f, g, h, T )
        local a, b, c, d, w, m;
        a := data( f ).map;
        b := data( g ).map;
        c := data( h ).map;
        d := DomainMorphismByOctahedralAxiom( a, b, c );
        w := WitnessIsomorphismIntoStandardConeObjectByOctahedralAxiom( a, b, c );
        m := MorphismBetweenStandardConeObjects( d, IdentityMorphism( Source( d ) ),
            data( h ).comparison, numerator( DomainMorphismByOctahedralAxiom( f, g, h ) ) );
        return MorphismConstructor( S, [ data( g ).comparison, PreCompose( w, m ) ], T );
    end;
    AddWitnessIsomorphismIntoStandardConeObjectByOctahedralAxiomWithGivenObjects( D,
        { D, S, f, g, h, T } -> octahedron( S, f, g, h, T ) );
    AddWitnessIsomorphismFromStandardConeObjectByOctahedralAxiomWithGivenObjects( D,
        { D, T, f, g, h, S } -> InverseForMorphisms( octahedron( S, f, g, h, T ) ) );
end );

# Lift q_X through s, then lift the resulting map to Y through q_Y.
# Both vertical maps in this square are quasi-isomorphisms, hence
# so is the induced map Cone(Pf) -> Cone(a).
InstallMethod( DERIVED_PROJECTIVE_CONE_DATA, [ IsDerivedCategoryByCochainsMorphism ],
  function( f )
    local pair, u, v, a;
    pair := DefiningPairOfMorphisms( f );
    u := Lift( DERIVED_CATEGORIES_AUGMENTATION( Source( f ) ), pair[1] );
    v := DERIVED_CATEGORIES_AUGMENTATION( Range( f ) );
    a := Lift( PreCompose( u, pair[2] ), v );
    return rec( map := a, comparison := MorphismBetweenStandardConeObjects( a, u, v, pair[2] ) );
end );
