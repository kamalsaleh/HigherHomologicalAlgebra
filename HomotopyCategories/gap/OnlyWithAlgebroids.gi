# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Implementations
#


##
InstallMethod( AbstractionAlgebroid,
        [ IsCapFullSubcategory ],
  
  function ( seq )
    local tables, data, B, A, objects, from, into, edges, labels, indices, names, q, P, datum;

    tables := DataTablesOfLinearCategory( seq, SetOfObjects( seq ) );
    data := tables[8];
    B := AlgebroidFromDataTables( tables );
    objects := SetOfObjects( B );

    # Keep the E_i and m_i_j_h labels used by the tilting notebooks.
    # The minimal generators determine both the edges and their order.
    P := MinimalPresentationOfAlgebroid( B );
    edges := List( SetOfGeneratingMorphisms( P ),
        a -> [ ObjectIndex( Source( a ) ), ObjectIndex( Range( a ) ) ] );
    labels := List( [ 1 .. Length( objects ) ], i -> Concatenation( "E", String( i ) ) );
    indices := List( [ 1 .. Length( edges ) ], i -> Concatenation( edges[i],
        [ Number( [ 1 .. i ], j -> edges[j] = edges[i] ) ] ) );
    names := List( indices, t -> Concatenation( "m", JoinStringsWithSeparator( List( t, String ), "_" ) ) );
    q := FinQuiver( [ "q", [ Length( labels ), labels ],
        [ Length( edges ), List( edges, t -> t[1] ), List( edges, Last ), names ] ] );
    SetLaTeXStringsOfObjects( q, List( [ 1 .. Length( labels ) ], i ->
        Concatenation( "E_{", String( i ), "}" ) ) );
    SetLaTeXStringsOfMorphisms( q, List( indices, t ->
        Concatenation( "m_{", String( t[1] ), ",", String( t[2] ), "}^{", String( t[3] ), "}" ) ) );
    # Reuse the path basis and multiplication tables unchanged. The
    # enriched presheaf functors need the very same Hom range as seq.
    datum := ShallowCopy( CategoryDatum( P ) );
    datum[2] := q;
    A := AlgebroidFromDataTables( datum :
        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( seq ) );
    SetRealizationFunctorOfMinimalPresentation( A,
        CreateFunctor( A, objects, MinimalSetOfGeneratingMorphisms( B ), B ) );
    SetInverseOfRealizationFunctorOfMinimalPresentation( A, PreCompose(
        InverseOfRealizationFunctorOfMinimalPresentation( P ),
        CreateFunctor( P, SetOfObjects( A ), SetOfGeneratingMorphisms( A ), A ) ) );

    from := CapFunctor( "Realization of the exceptional sequence", B, seq );
    AddObjectFunction( from, data.embedding_on_objects );
    AddMorphismFunction( from, data.embedding_on_morphisms );

    into := CapFunctor( "Coordinates in the exceptional sequence", seq, B );
    AddObjectFunction( into, x -> objects[data.inverse_on_objects( x )] );
    AddMorphismFunction( into, { s, f, t } -> MorphismConstructor( B, s,
        data.inverse_on_morphisms( ObjectIndex( s ), f, ObjectIndex( t ) ), t ) );

    SetIsomorphismFromAbstractionAlgebroid( seq,
        PreCompose( RealizationFunctorOfMinimalPresentation( A ), from ) );
    SetIsomorphismIntoAbstractionAlgebroid( seq,
        PreCompose( into, InverseOfRealizationFunctorOfMinimalPresentation( A ) ) );
    return A;
end );

##
InstallMethod( IsomorphismIntoAbstractionAlgebroid,
          [ IsCapFullSubcategory ],
  
  function( seq )
    local oid;
    
    # to set the attribute
    oid := AbstractionAlgebroid( seq );
    
    return IsomorphismIntoAbstractionAlgebroid( seq );
    
end );

##
InstallMethod( IsomorphismFromAbstractionAlgebroid,
          [ IsCapFullSubcategory ],
  
  function( seq )
    local oid;
    
    # to set the attribute
    oid := AbstractionAlgebroid( seq );
    
    return IsomorphismFromAbstractionAlgebroid( seq );
    
end );

##
InstallMethod( ConvolutionFunctorFromHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid,
          [ IsCapFullSubcategory ],
  
  function ( seq )
    local I, F;
    
    I := ExtendFunctorToHomotopyCategoriesByCochains( ExtendFunctorToAdditiveClosures( IsomorphismFromAbstractionAlgebroid( seq ) ) );
    
    F := PreCompose( I, ConvolutionFunctor( seq ) );
    
    F!.Name := "Convolution functor";
    # The degreewise change of presentation commutes strictly with shift.
    SetShiftComparisonByComponents( F, { s, X, t } -> ApplyNaturalTransformation(
        CommutativityNaturalTransformationWithShiftFunctor( ConvolutionFunctor( seq ) ),
        ApplyFunctor( I, X ) ) );
    
    return F;
    
end );

##
InstallMethod( ReplacementFunctorIntoHomotopyCategoryOfAdditiveClosureOfAbstractionAlgebroid,
          [ IsCapFullSubcategory ],
  
  function ( seq )
    local I, G;
    
    I := ExtendFunctorToHomotopyCategoriesByCochains( ExtendFunctorToAdditiveClosures( IsomorphismIntoAbstractionAlgebroid( seq ) ) );
    
    G := PreCompose( ReplacementFunctor( seq ), I );
    
    G!.Name := "Replacement functor";
    SetShiftComparisonByComponents( G, { s, Y, t } -> ApplyFunctor( I, ApplyNaturalTransformation(
        CommutativityNaturalTransformationWithShiftFunctor( ReplacementFunctor( seq ) ), Y ) ) );
    
    return G;
    
end );

## Convenience for development

InstallGlobalFunction( RandomStrongExceptionalSequence,
  function( k, nr_vertices, nr_arrows )
    local q, P, kP, oid, Aoid, KAoid, objects;
    
    q := RandomFinQuiver( nr_vertices, nr_arrows, false );
    
    P := PathCategory( q );
    
    kP := LinearClosure( k, P );

    oid := AlgebroidFromDataTables( kP );
    
    Aoid := AdditiveClosure( oid );
    
    KAoid := HomotopyCategoryByCochains( Aoid );
    
    objects := CallFuncListAtRuntime( SetOfObjectsOfCategory, [ oid ] );

    objects := List( objects, o -> CallFuncListAtRuntime( AsAdditiveClosureObject, [ o ] ) );

    objects := List( objects, o -> CallFuncListAtRuntime( CreateComplex, [ KAoid, o, 0 ] ) );
    
    return CallFuncListAtRuntime( CreateStrongExceptionalSequence, [ objects ] );
    
end );

