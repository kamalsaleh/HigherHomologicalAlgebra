# SPDX-License-Identifier: GPL-2.0-or-later
# HomotopyCategories: Homotopy categories of additive categories
#
# Implementations
#


##################################
##
## Constructors
##
#################################

# Only overlapping supports can contribute. Shift(Y,n)^i = Y^(i+n).
BindGlobal( "HC_CHECK_FAMILY", function( objects )
    local K;
    if IsEmpty( objects ) or not IsHomotopyCategoryByCochainsObject( objects[1] ) then
        Error( "expected a nonempty list of cochain complexes in a homotopy category" );
    fi;
    K := CapCategory( objects[1] );
    if not ForAll( objects, X -> IsHomotopyCategoryByCochainsObject( X ) and
        IsIdenticalObj( K, CapCategory( X ) ) and LowerBound( X ) <> -infinity and
        UpperBound( X ) <> infinity ) or not IsFieldForHomalg( CommutativeSemiringOfLinearCategory( K ) ) then
        Error( "expected bounded complexes in one homotopy category over a field" );
    fi;
    return K;
end );

BindGlobal( "HC_FIRST_NONZERO_SHIFT", function( K, X, Y, include_zero )
    if LowerBound( X ) > UpperBound( X ) or LowerBound( Y ) > UpperBound( Y ) then
        return fail;
    fi;
    return First( [ LowerBound( Y ) - UpperBound( X ) .. UpperBound( Y ) - LowerBound( X ) ],
        n -> ( n <> 0 or include_zero ) and DimensionOfExternalHom( K, X, Shift( Y, n ) ) <> 0 );
end );

BindGlobal( "HC_NO_SHIFTED_MAPS", { K, X, Y, include_zero } ->
    HC_FIRST_NONZERO_SHIFT( K, X, Y, include_zero ) = fail );

InstallMethod( IsExceptionalSequenceOfObjects, [ IsList ],
  function( objects )
    local K;
    K := HC_CHECK_FAMILY( objects );
    return ForAll( [ 1 .. Length( objects ) ], i ->
        DimensionOfExternalHom( K, objects[i], objects[i] ) = 1 and
        ForAll( [ 1 .. i ], j -> HC_NO_SHIFTED_MAPS( K, objects[i], objects[j], i <> j ) ) );
end );

InstallMethod( IsStrongExceptionalSequenceOfObjects, [ IsList ],
  function( objects )
    return IsExceptionalSequenceOfObjects( objects ) and
        ForAll( [ 1 .. Length( objects ) ], j -> ForAll( [ 1 .. j-1 ],
            i -> HC_NO_SHIFTED_MAPS( CapCategory( objects[i] ), objects[i], objects[j], false ) ) );
end );

InstallGlobalFunction( CreateStrongExceptionalSequence,
  function ( list_of_objects )
    local seq, I, K, objects;

    objects := list_of_objects;
    if IsEmpty( objects ) then
        Error( "expected a nonempty sequence" );
    fi;
    K := CapCategory( objects[1] );
    if IsHomotopyCategoryByCochains( K ) then
        if not IsStrongExceptionalSequenceOfObjects( objects ) then
            Error( "expected a strong exceptional sequence in the supplied order" );
        fi;
    elif not ForAll( [ 1 .. Length( objects ) ], i ->
        IsIdenticalObj( K, CapCategory( objects[i] ) ) and
        DimensionOfExternalHom( K, objects[i], objects[i] ) = 1 and
        ForAll( [ 1 .. i-1 ], j -> DimensionOfExternalHom( K, objects[i], objects[j] ) = 0 ) ) then
        Error( "expected scalar endomorphisms and no backwards morphisms" );
    fi;

    seq := FullSubcategoryGeneratedByListOfObjects( list_of_objects );
    
    # DerivedCategories also passes ordinary objects, for which the
    # caller supplies higher Ext vanishing. Only certify complexes here.
    if IsHomotopyCategoryByCochains( K ) then
        SetFilterObj( seq, IsStrongExceptionalSequence );
    fi;
    SetIsObjectFiniteCategory( seq, true );
    SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( seq, true );

    seq!.Name := Concatenation( "A strong exceptional sequence in ", Name( AmbientCategory( seq ) ) );
    
    # Some Tweaks to Improve Performance
    I := InclusionFunctor( seq );

    #= comment for Julia
    DeactivateCachingObject( ObjectCache( I ) );
    DeactivateCachingObject( MorphismCache( I ) );
    # =#
    
    return seq;
    
end );

##
InstallMethod( IrreducibleMorphismsOp, [ IsCapFullSubcategory, IsList ],
  function( seq, indices )
    local A, F;
    A := AbstractionAlgebroid( seq );
    F := IsomorphismFromAbstractionAlgebroid( seq );
    return List( Filtered( SetOfGeneratingMorphisms( A ), f ->
        ObjectIndex( Source( f ) ) = indices[1] and ObjectIndex( Range( f ) ) = indices[2] ),
        f -> ApplyFunctor( F, f ) );
end );

##
InstallMethod( DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence,
          [ IsCapFullSubcategory, IsCapCategoryObject ],
  
  function ( seq, A )
    local ambient_cat, object_func, morphism_func;
    
    ambient_cat := AmbientCategory( seq );
    
    if not IsIdenticalObj( ambient_cat, CapCategory( A ) ) then
        Error( "The object passed to 'DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence' must live in the ambient category of the strong exceptional sequence!\n" );
    fi;
    
    object_func := i -> HomomorphismStructureOnObjects( ambient_cat, UnderlyingCell( seq[i] ), A );
    
    morphism_func := { i, k, j } -> HomomorphismStructureOnMorphismsWithGivenObjects(
                                                  ambient_cat,
                                                  object_func(j),
                                                  UnderlyingCell( IrreducibleMorphisms( seq, [ i, j ] )[k] ),
                                                  IdentityMorphism( ambient_cat, A ),
                                                  object_func(i) );
    
    return Pair( object_func, morphism_func );
    
end );

##
InstallMethod( DataOfYonedaEmbeddingOnMorphismRelativeToStrongExceptionalSequence,
          [ IsCapFullSubcategory, IsCapCategoryMorphism ],
  
  function ( seq, alpha )
    local ambient_cat, s_func, r_func;
    
    ambient_cat := AmbientCategory( seq );
    
    if not IsIdenticalObj( ambient_cat, CapCategory( alpha ) ) then
        Error( "The morphism passed to 'DataOfYonedaEmbeddingOnMorphismRelativeToStrongExceptionalSequence' must live in the ambient category of the strong exceptional sequence!\n" );
    fi;
    
    s_func := DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence( seq, Source( alpha ) )[1];
    r_func := DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence( seq,  Range( alpha ) )[1];
    
    return i -> HomomorphismStructureOnMorphismsWithGivenObjects(
                              ambient_cat,
                              s_func(i),
                              UnderlyingCell( IdentityMorphism( seq, seq[i] ) ),
                              alpha,
                              r_func(i) );
    
end );

##
InstallMethod( DataOfExceptionalCover,
          [ IsCapFullSubcategory, IsCapCategoryObject ],
  
  function( seq, A )
    local ambient_cat, range_cat, distinguished_object, nr_objects, data, u;
    
    ambient_cat := AmbientCategory( seq );
    
    range_cat := RangeCategoryOfHomomorphismStructure( ambient_cat );
    
    distinguished_object := DistinguishedObjectOfHomomorphismStructure( ambient_cat );
    
    nr_objects := Length( SetOfKnownObjects( seq ) );
    
    data := DataOfYonedaEmbeddingOnObjectRelativeToStrongExceptionalSequence( seq, A );
    
    u := List( [ 1 .. nr_objects ],
            i -> Concatenation( List( [ i + 1 .. nr_objects ],
              j -> List( [ 1 .. Length( IrreducibleMorphisms( seq, [i,j] ) ) ],
                k -> data[2]( i, k, j ) ) ) ) );
    
    u := ListN( [ 1 .. nr_objects ], u,
            { i, tau } -> PreInverseForMorphisms( range_cat, CokernelProjection( range_cat, UniversalMorphismFromDirectSum( range_cat, data[1](i), tau ) ) ) );
    
    u := List( u,
            pre_inverse -> List( BasisOfExternalHom( range_cat, distinguished_object, Source( pre_inverse ) ),
              b -> PreCompose( range_cat, b, pre_inverse ) ) );
    
    return ListN( [ 1 .. nr_objects ], u,
              { i, ell } -> List( ell, eta -> InterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( ambient_cat, UnderlyingCell( seq[i] ), A, eta ) ) );
    
end );


##
InstallOtherMethod( ExceptionalCover,
          [ IsCapFullSubcategory, IsCapCategoryObject, IsList ],
  
  { seq, A, cover_data } -> UniversalMorphismFromDirectSum( AmbientCategory( seq ), A, Concatenation( cover_data ) )
);

##
InstallMethod( ExceptionalCover,
          [ IsCapFullSubcategory, IsCapCategoryObject ],
  
  { seq, A } -> ExceptionalCover( seq, A, DataOfExceptionalCover( seq, A ) )
);

##
InstallMethod( PossibileExceptionalShifts,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  function( seq, A )
    local nr_objects, u_seq, l_seq;
    
    if not IsIdenticalObj( AmbientCategory( seq ), CapCategory( A ) ) then
        Error( "the object passed to 'PossibileExceptionalShifts' does not belong to the ambient category of the strong exceptional sequence!\n" );
    fi;
     
    nr_objects := Length( SetOfKnownObjects( seq ) );
    
    if LowerBound( A ) > UpperBound( A ) then
        return [];
    fi;
    u_seq := Maximum( List( [ 1 .. nr_objects ], i -> UpperBound( UnderlyingCell( seq[i] ) ) ) );
    l_seq := Minimum( List( [ 1 .. nr_objects ], i -> LowerBound( UnderlyingCell( seq[i] ) ) ) );
    
    return [ LowerBound( A ) - u_seq .. UpperBound( A ) - l_seq ];
    
end );

##
InstallMethod( ExceptionalShifts,
           [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  function ( seq, A )
    local ambient_cat, nr_objects, possible_shifts, shifts_A;
    
    ambient_cat := AmbientCategory( seq );
    
    nr_objects := Length( SetOfKnownObjects( seq ) );
    
    possible_shifts := PossibileExceptionalShifts( seq, A );
    
    shifts_A := List( possible_shifts, i -> ApplyShift( A, i ) );
    
    return possible_shifts{ Filtered( [ 1 .. Length( possible_shifts ) ],
                                          j -> ForAny( [ 1 .. nr_objects ],
                                            i -> not IsZeroForObjects( HomomorphismStructureOnObjects( ambient_cat, UnderlyingCell( seq[i] ), shifts_A[j] ) ) ) ) };
    
end );

##
InstallMethod( MaximalExceptionalShift,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  function( seq, A )
    local ambient_cat, nr_objects, possible_shifts, shift_A, j, i;
    
    ambient_cat := AmbientCategory( seq );
    
    nr_objects := Length( SetOfKnownObjects( seq ) );
    
    possible_shifts := Reversed( PossibileExceptionalShifts( seq, A ) );
    
    for j in [ 1 .. Length( possible_shifts ) ] do
      
      shift_A := ApplyShift( A, possible_shifts[j] );
      
      for i in [ 1 .. nr_objects ] do
        
        if not IsZeroForObjects( HomomorphismStructureOnObjects( ambient_cat, UnderlyingCell( seq[i] ), shift_A ) ) then
            return possible_shifts[j];
        fi;
        
      od;
      
    od;
    
    return -infinity;
    
end );

#
#          -> R_i
#  q^i-1  /      \ r^i
#        /        \
#   X_im1          -> X_i
#
#   i -> [ q_im1, r^i ]
#

##
InstallOtherMethod( DataOfExceptionalReplacement,
         [ IsCapFullSubcategory, IsHomotopyCategoryObject, IsObject ],
  
  function( seq, A, max_shift )
    local ambient_cat, data;
    
    ambient_cat := AmbientCategory( seq );
    
    data :=
      AsZFunction(
        function( i )
          local r_i, q_im1, X_i, dec;
          
          if i > max_shift then
            
            r_i := UniversalMorphismFromZeroObject( ambient_cat, ApplyShift( A, i ) );
            
            q_im1 := UniversalMorphismIntoZeroObject( ambient_cat, ApplyShift( A, i-1 ) );
            
            return [ q_im1, r_i, [] ];
            
          else
            
            X_i := Source( data[i+1][1] );
            
            dec := Concatenation( DataOfExceptionalCover( seq, X_i ) );
            
            r_i := UniversalMorphismFromDirectSum( AmbientCategory( seq ), X_i, dec );
            
            q_im1 := MorphismFromStandardCoConeObject( r_i );
            
            return [ q_im1, r_i, dec ];
            
          fi;
          
        end );
        
    return data;
    
end );

##
InstallMethod( DataOfExceptionalReplacement,
         [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  { seq, A } -> DataOfExceptionalReplacement( seq, A, MaximalExceptionalShift( seq, A ) )
);

##
InstallMethodWithCache( ExceptionalReplacement,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject, IsBool ],
  
  function ( seq, A, is_bounded )
    local ambient_cat, homotopy_cat, max_shift, data, objs, diffs, GA, zero_object, i, u;
    
    ambient_cat := AmbientCategory( seq );
    
    homotopy_cat := HomotopyCategoryByCochains( ambient_cat );
    
    if is_bounded = false then
      
      max_shift := MaximalExceptionalShift( seq, A );
      
      data := DataOfExceptionalReplacement( seq, A, max_shift );
      
      objs := ApplyMap( data, pair -> Source( pair[2] ) ); # i.e., i -> Source( data[i][2] )
      
      diffs := AsZFunction( i -> PreCompose( ambient_cat, data[i][2], data[i+1][1] ) );
      
      return CallFuncListAtRuntime( CreateComplex, [ homotopy_cat, [ objs, diffs, -infinity, max_shift ] ] );
      
    else
      
      GA := ExceptionalReplacement( seq, A, false );
      
      data := BaseZFunctions( Objects( GA ) )[1];
      
      zero_object := ZeroObject( ambient_cat );
      
      if UpperBound( GA ) = -infinity then
          u := 0;
      else
          u := UpperBound( GA );
      fi;
      
      i := u + 1;
      
      while true do
        
        i := i - 1;
        
        if IsEqualForObjects( GA[i], zero_object ) and MaximalExceptionalShift( seq, Range( data[i][2] ) ) = -infinity then
            break;
        fi;
        
      od;
      
      return CallFuncListAtRuntime( CreateComplex, [ homotopy_cat, [ Objects( GA ), Differentials( GA ), i + 1, u ] ] );
      
    fi;
    
end );

##
# Express a map between sums of exceptional objects in their additive closure.
BindGlobal( "HC_REPLACEMENT_MATRIX", function( seq, S, f, T )
    local X, Y, injs, projs;
    X := List( ObjectList( S ), UnderlyingCell );
    Y := List( ObjectList( T ), UnderlyingCell );
    injs := List( [ 1 .. Length( X ) ], i ->
        InjectionOfCofactorOfDirectSumWithGivenDirectSum( X, i, Source( f ) ) );
    projs := List( [ 1 .. Length( Y ) ], j ->
        ProjectionInFactorOfDirectSumWithGivenDirectSum( Y, j, Range( f ) ) );
    return AdditiveClosureMorphism( S, List( injs, a -> List( projs, b ->
        AsSubcategoryCell( seq, PreComposeList( AmbientCategory( seq ), [ a, f, b ] ) ) ) ), T );
end );

##
InstallMethod( InterpretExceptionalReplacementAsObjectInHomotopyCategoryOfAdditiveClosure,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  function( seq, GA )
    local additive_closure, homotopy_category, data, objs, diffs;
    
    additive_closure := AdditiveClosure( seq );
    
    homotopy_category := HomotopyCategoryByCochains( additive_closure );
    
    data := BaseZFunctions( Objects( GA ) )[1];
    
    objs := ApplyMap( data, triple -> AdditiveClosureObject( additive_closure, List( triple[3], m -> AsSubcategoryCell( seq, Source( m ) ) ) ) );
    
    diffs := AsZFunction( i -> HC_REPLACEMENT_MATRIX( seq, objs[i], GA^i, objs[i+1] ) );

    return CallFuncListAtRuntime( CreateComplex, [ homotopy_category, [ objs, diffs, LowerBound( GA ), UpperBound( GA ) ] ] );
    
end );

##
InstallMethod( RemainderOfObjectRelativeToStrongExceptionalSequence,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  
  function( seq, A )
    local GA;
    
    GA := ExceptionalReplacement( seq, A, true );
    
    return Source( BaseZFunctions( Objects( GA ) )[1][LowerBound( GA )][1] );
    
end );

##
InstallMethod( TriangulatedSubcategory,
          [ IsCapFullSubcategory ],
  
  function( seq )
    local name, ambient_cat, has_zero_remainder;
    
    name := Concatenation( "TriangulatedSubcategory( ", Name( seq ), " )" );
    
    ambient_cat := AmbientCategory( seq );
    
    has_zero_remainder := { ambient_cat, A } -> IsZeroForObjects( ambient_cat, RemainderOfObjectRelativeToStrongExceptionalSequence( seq, A ) );
    
    return FullSubcategoryByObjectMembershipFunction( ambient_cat, has_zero_remainder : name_of_full_subcategory := name );
    
end );

##
# In Section 6.4 of my PhD thesis, I prove that A belongs to the
# triangulated hull of the exceptional sequence if and only if
# Conv(Rep(A)) is isomorphic to A. The proof constructs a morphism
#
#     Conv(Rep(A)) -> A
#
# by applying the octahedral axiom successively to the approximation
# triangles of A and the Postnikov system of its replacement.
# For arbitrary A this morphism is the counit of the adjunction.
#
# The proof assumes that the maximal exceptional shift of A is zero.
# Here we allow any upper bound for Rep(A), since adding zero terms
# above the complex should leave the counit unchanged.
BindGlobal( "COUNIT_OF_CONVOLUTION_REPLACEMENT_ADJUNCTION",
  
  function( GA, upper )
    local GA_data, data;

    GA_data := BaseZFunctions( Objects( GA ) )[1];
    
    data :=
      AsZFunction(
        function ( i )
          local X_im1, r_i, std_r_i, shift_std_r_i, j_i, std_j_i, shift_std_j_i;
          
          if i > upper then
            
            X_im1 := Range( GA_data[i-1][2] );
            
            # Shift the object back to A before forming the triangle.
            # Shifting the entire triangle by -i instead would give
            # (-1)^i id_A in place of -id_A on the last arrow.
            return Shift( StandardExactTriangle(
                UniversalMorphismIntoZeroObject( Shift( X_im1, 1-i ) ) ), -1 );
            
          else
            
            r_i := GA_data[i][2];
            std_r_i := StandardExactTriangle( r_i );
            shift_std_r_i := CallFuncListAtRuntime( Shift, [ std_r_i, -i-1 ] );
            
            j_i := PostnikovSystemAt( GA, i+1 )^i;
            std_j_i := StandardExactTriangle( j_i );
            shift_std_j_i := CallFuncListAtRuntime( Shift, [ std_j_i, -i-1 ] );
            
            return ExactTriangleByOctahedralAxiom( shift_std_r_i, data[i+1], shift_std_j_i : compute_witnesses := true );
            
          fi;
          
        end );
    
    return data[LowerBound( GA )]^1;
    
end );


##
InstallMethodWithCache( IsomorphismFromConvolutionOfExceptionalReplacement,
          [ IsCapFullSubcategory, IsHomotopyCategoryObject ],
  function( seq, A )
    local GA;
    GA := ExceptionalReplacement( seq, A, true );
    return COUNIT_OF_CONVOLUTION_REPLACEMENT_ADJUNCTION( GA, UpperBound( GA ) );
end );

##
BindGlobal( "HC_INCLUDE_EXCEPTIONAL_COMPLEXES", seq ->
    ExtendFunctorToHomotopyCategoriesByCochains(
        ExtendFunctorToAdditiveClosureOfSource( InclusionFunctor( seq ) ) ) );

##
InstallMethod( ConvolutionFunctor,
          [ IsCapFullSubcategory ],
  
  function ( seq )
    local ambient_cat, additive_closure, homotopy_cat, I, name, F;
    
    ambient_cat := AmbientCategory( seq );
    
    additive_closure := AdditiveClosure( seq );
    
    homotopy_cat := HomotopyCategoryByCochains( additive_closure );
    
    I := HC_INCLUDE_EXCEPTIONAL_COMPLEXES( seq );

    name := "Convolution functor";
    
    F := CapFunctor( name, homotopy_cat, ambient_cat );
    
    AddObjectFunction( F, C -> Convolution( ApplyFunctor( I, C ) ) );
    
    AddMorphismFunction( F, { S, alpha, R } -> Convolution( ApplyFunctor( I, alpha ) ) );
    
    # Unsigned reindexing leaves the Postnikov system unchanged except
    # for its indices. The final shift of its convolution thus increases
    # by one. Remove the sign on the outer differential first, with
    # component +id on X^0 (degree -1 in the shifted complex).
    SetShiftComparisonByComponents( F, function( s, X, t )
        local shifted, unsigned, change;
        shifted := ShiftOfObject( homotopy_cat, X );
        unsigned := ApplyUnsignedShift( X, 1 );
        change := CreateComplexMorphism( homotopy_cat, shifted,
            i -> (-1)^(i+1) * IdentityMorphism( shifted[i] ), unsigned );
        return ApplyFunctor( F, change );
    end );

    return F;
    
end );

##
# Restrict f to successive tails of the standard Postnikov system. At
# degree i the tail is C_i = CoCone(j_i) = S_i + C_{i+1}[-1].
# Keep a graded map B_i : C_i -> X^{i-1} with
# d B_i - B_i d = (-1)^(i+1) inclusion f_i.
# Its first component is the lift h_i. The second is the homotopy
# witnessing that lift, extended by B_{i+1} on the tail.
BindGlobal( "HC_LIFT_TAIL", function( K, term, j, f, t, next, sign )
    local D, C, X, R, first, b, h, w, B;
    D := DefiningCategory( K );
    C := Source( f );
    X := Range( f );
    R := Source( t );
    if next = fail then
        b := sign * f;
    else
        first := n -> InjectionOfCofactorOfDirectSumWithGivenDirectSum(
            [ term[n], Range( j )[n-1] ], 1, C[n] );
        b := CreateComplexMorphism( K, term, n ->
            sign * PreCompose( D, first( n ), f[n] ) + PreCompose( D, j[n], next[n] ), X );
    fi;
    h := Lift( K, b, t );
    w := WitnessForBeingHomotopicToZeroMorphism( b - PreCompose( K, h, t ) );
    B := AsZFunction( function( n )
        local target, column;
        target := StandardCoConeObject( t )[n];
        column := UniversalMorphismIntoDirectSumWithGivenDirectSum( D,
            [ R[n], X[n-1] ], term[n], [ h[n], w[n] ], target );
        if next = fail then
            return column;
        fi;
        return UniversalMorphismFromDirectSumWithGivenDirectSum( D,
            [ term[n], Range( j )[n-1] ], target,
            [ column, PreCompose( D, next[n-1], MorphismIntoStandardConeObject( t )[n-1] ) ], C[n] );
    end );
    return [ h, B ];
end );

BindGlobal( "HC_RECURSIVE_UNIT", function( seq, S, T )
    local K, H, C, Y, l, u, lower, i, data, tails, j, inc, next, maps, t, step, a;
    K := AmbientCategory( seq );
    H := CapCategory( S );
    lower := Maximum( LowerBound( S ), LowerBound( T ) );
    if lower > Minimum( UpperBound( S ), UpperBound( T ) ) then
        return ZeroMorphism( H, S, T );
    fi;
    C := ApplyFunctor( HC_INCLUDE_EXCEPTIONAL_COMPLEXES( seq ), S );
    Y := Convolution( C );
    l := LowerBound( S );
    u := UpperBound( S );
    data := BaseZFunctions( Objects( ExceptionalReplacement( seq, Y, true ) ) )[1];
    # Restrict the identity on Y to each shifted tail of the convolution.
    tails := [ IdentityMorphism( K, Shift( Y, l ) ) ];
    j := [];
    for i in [ l .. u-1 ] do
        Add( j, PostnikovSystemAt( C, i+1 )^i );
        Add( tails, PreCompose( K, MorphismIntoStandardConeObject( Last( j ) ), ShiftOfMorphism( Last( tails ) ) ) );
    od;
    Add( j, fail );
    # inc embeds Y[i] into the residual object of its replacement tower.
    inc := IdentityMorphism( K, Shift( Y, UpperBound( T ) ) );
    for i in Reversed( [ u+1 .. UpperBound( T ) ] ) do
        inc := InverseShiftOfMorphism( PreCompose( K, inc, MorphismIntoStandardConeObject( data[i][2] ) ) );
    od;
    maps := [];
    next := fail;
    for i in Reversed( [ lower .. u ] ) do
        t := data[i][2];
        a := tails[i-l+1];
        if i <= UpperBound( T ) then
            a := PreCompose( K, a, inc );
        fi;
        step := HC_LIFT_TAIL( K, C[i], j[i-l+1], a, t, next, (-1)^i );
        Add( maps, HC_REPLACEMENT_MATRIX( seq, S[i], step[1], T[i] ) );
        next := step[2];
        if i > lower and i <= UpperBound( T ) then
            inc := InverseShiftOfMorphism( PreCompose( K, inc, MorphismIntoStandardConeObject( t ) ) );
        fi;
    od;
    return CreateComplexMorphism( H, S, Reversed( maps ), lower, T );
end );

##
# Descend through the approximation triangles. Standard cone maps keep
# the homotopy witnessing each square, including across zero terms.
BindGlobal( "HC_LIFT_REPLACEMENT", function( seq, H, S, alpha, T, Y, offset )
    local K, lower, upper, source_data, target_data, v, maps, i, r, t, h;
    K := AmbientCategory( seq );
    lower := Maximum( LowerBound( S ), LowerBound( T ) );
    upper := Maximum( UpperBound( S ), UpperBound( T ) );
    if lower > Minimum( UpperBound( S ), UpperBound( T ) ) or IsZeroForMorphisms( K, alpha ) then
        return ZeroMorphism( H, S, T );
    fi;

    source_data := BaseZFunctions( Objects( ExceptionalReplacement( seq, Source( alpha ), true ) ) )[1];
    target_data := BaseZFunctions( Objects( ExceptionalReplacement( seq, Y, true ) ) )[1];
    v := Shift( alpha, upper );
    maps := [];
    for i in Reversed( [ lower .. upper ] ) do
        r := source_data[i][2];
        t := target_data[i+offset][2];
        h := Lift( PreCompose( K, r, v ), t );
        if i > lower then
            v := InverseShiftOfMorphism( MorphismBetweenStandardConeObjects( r, h, v, t ) );
        fi;
        if offset = 1 and IsOddInt( i ) then
            h := -h;
        fi;
        Add( maps, HC_REPLACEMENT_MATRIX( seq, S[i], h, T[i] ) );
    od;
    return CreateComplexMorphism( H, S, Reversed( maps ), lower, T );
end );

##
InstallMethod( ReplacementFunctor,
          [ IsCapFullSubcategory ],
  
  function ( seq )
    local ambient_cat, additive_closure, homotopy_cat, name, G;
    
    ambient_cat := AmbientCategory( seq );
    
    additive_closure := AdditiveClosure( seq );
    
    homotopy_cat := HomotopyCategoryByCochains( additive_closure );
    
    name := "Replacement functor";
    
    G := CapFunctor( name, ambient_cat, homotopy_cat );
    
    AddObjectFunction( G, A -> InterpretExceptionalReplacementAsObjectInHomotopyCategoryOfAdditiveClosure( seq, ExceptionalReplacement( seq, A, true ) ) );
    
    AddMorphismFunction( G, { S, alpha, R } ->
        HC_LIFT_REPLACEMENT( seq, homotopy_cat, S, alpha, R, Range( alpha ), 0 ) );

    # Compare the tower of Y[1] directly with the reindexed tower of Y.
    # The factor (-1)^i accounts for the negated differential in G(Y)[1]
    # and agrees with the normalized counit and the shift comparison of F.
    SetShiftComparisonByComponents( G, { s, Y, t } ->
        HC_LIFT_REPLACEMENT( seq, homotopy_cat, s,
            IdentityMorphism( ambient_cat, ShiftOfObject( Y ) ), t, Y, 1 ) );

    return G;
    
end );

##
InstallMethod( CounitOfConvolutionReplacementAdjunction,
          [ IsCapFullSubcategory ],
  
  function( seq )
    local ambient_cat, F, G, name, nat;
    
    ambient_cat := AmbientCategory( seq );
    
    F := ConvolutionFunctor( seq );
    
    G := ReplacementFunctor( seq );
    
    name := "Counit ϵ : F ∘ G ⟹  Id of the adjunction F ⊣ G";
    
    nat := NaturalTransformation( name, PreCompose( G, F ), IdentityFunctor( ambient_cat ) );
    
    AddNaturalTransformationFunction( nat,
    
      { FG_A, A, id_A } -> IsomorphismFromConvolutionOfExceptionalReplacement( seq, A )
    );
    
    return nat;
    
end );

##
InstallMethod( UnitOfConvolutionReplacementAdjunction,
          [ IsCapFullSubcategory ],
  
  function( seq )
    local F, G, name, nat;

    F := ConvolutionFunctor( seq );
    G := ReplacementFunctor( seq );
    name := "Unit η : Id ⟹  G ∘ F of the adjunction F ⊣ G";
    
    nat := NaturalTransformation( name, IdentityFunctor( SourceOfFunctor( F ) ), PreCompose( F, G ) );
    
    AddNaturalTransformationFunction( nat,
      
      { id_C, C, GF_C } -> HC_RECURSIVE_UNIT( seq, id_C, GF_C )
    );
    
    return nat;
    
end );

InstallMethod( IsFullStrongExceptionalSequenceOrFail, [ IsStrongExceptionalSequence ],
  function( seq )
    local K, D;
    K := AmbientCategory( seq );
    D := DefiningCategory( K );
    if not CanCompute( D, "AdditiveGenerators" ) then
        return fail;
    fi;
    return ForAll( AdditiveGenerators( D ), x -> IsZeroForObjects( K,
        RemainderOfObjectRelativeToStrongExceptionalSequence( seq, CreateComplex( K, x, 0 ) ) ) );
end );

# The caller has already checked rigidity. Retain the ordering for
# subsequent mutations and for the convolution/replacement adjunction.
BindGlobal( "HC_ORDER_RIGID_SUMMANDS", function( K, objects )
    local remaining, ordered, x, same;
    remaining := Filtered( objects, a -> not IsZeroForObjects( K, a ) );
    if IsEmpty( remaining ) or not ForAll( remaining, a -> DimensionOfExternalHom( K, a, a ) = 1 ) then
        return fail;
    fi;
    # A source in the degree-zero Hom graph must come first. Duplicate
    # exceptional summands do not affect the generated thick subcategory.
    # Between isomorphic bricks every nonzero map is invertible.
    same := { a, b } -> IsIdenticalObj( a, b ) or
        ( DimensionOfExternalHom( K, a, b ) = 1 and DimensionOfExternalHom( K, b, a ) = 1 and
          IsIsomorphism( K, BasisOfExternalHom( K, a, b )[1] ) );
    ordered := [];
    while not IsEmpty( remaining ) do
        x := First( remaining, a -> ForAll( remaining, b ->
            IsIdenticalObj( a, b ) or DimensionOfExternalHom( K, b, a ) = 0 or
            same( a, b ) ) );
        if x = fail then
            return fail;
        fi;
        Add( ordered, x );
        remaining := Filtered( remaining, b -> not same( x, b ) );
    od;
    return CreateStrongExceptionalSequence( ordered );
end );

InstallMethod( IsTiltingComplexOrFail, [ IsList ],
  function( objects )
    local K, seq;
    K := HC_CHECK_FAMILY( objects );
    if not ForAll( objects, a -> ForAll( objects, b -> HC_NO_SHIFTED_MAPS( K, a, b, false ) ) ) then
        return false;
    fi;
    seq := HC_ORDER_RIGID_SUMMANDS( K, objects );
    if seq = fail then
        return fail;
    fi;
    return IsFullStrongExceptionalSequenceOrFail( seq );
end );

InstallMethod( IsTiltingComplexOrFail, [ IsHomotopyCategoryByCochainsObject ],
  function( T )
    local K, dec;
    K := HC_CHECK_FAMILY( [ T ] );
    if not HC_NO_SHIFTED_MAPS( K, T, T, false ) then
        return false;
    fi;
    if CanCompute( K, "IndecomposableSummandsOfObject" ) then
        dec := IndecomposableSummandsOfObject( K, T );
    elif CanCompute( K, "KrullSchmidtDecompositionOfObjectOrFail" ) then
        dec := KrullSchmidtDecompositionOfObjectOrFail( K, T );
        if dec = fail then
            return fail;
        fi;
        dec := List( dec[1], Source );
    else
        return fail;
    fi;
    if IsEmpty( dec ) then
        return fail;
    fi;
    return IsTiltingComplexOrFail( dec );
end );

# In the directed endomorphism algebroid all nonidentity paths out of
# X start with an outgoing arrow, and dually for incoming paths. These
# arrows are independent modulo the radical square. Since End(X) = k,
# they give exactly the components of a minimal approximation.
BindGlobal( "HC_TILTING_MUTATION", function( seq, i, left )
    local K, objects, X, indices, components, approximation, triangle, replacement,
          summands, result, pair, j, h, n, full;

    K := AmbientCategory( seq );
    objects := List( SetOfObjects( seq ), UnderlyingCell );
    if i > Length( objects ) then
        Error( "the summand index exceeds the length of the sequence" );
    fi;
    X := objects[i];
    indices := [ 1 .. Length( objects ) ];
    if left then
        components := List( Concatenation( List( [ i+1 .. Length( objects ) ],
            j -> IrreducibleMorphisms( seq, [ i, j ] ) ) ), UnderlyingCell );
        if IsEmpty( components ) then
            approximation := UniversalMorphismIntoZeroObject( K, X );
        else
            approximation := UniversalMorphismIntoDirectSum( K, List( components, Range ), X, components );
        fi;
        triangle := StandardExactTriangle( approximation );
        replacement := triangle[2];
    else
        components := List( Concatenation( List( [ 1 .. i-1 ],
            j -> IrreducibleMorphisms( seq, [ j, i ] ) ) ), UnderlyingCell );
        if IsEmpty( components ) then
            approximation := UniversalMorphismFromZeroObject( K, X );
        else
            approximation := UniversalMorphismFromDirectSum( K, List( components, Source ), X, components );
        fi;
        triangle := InverseRotation( StandardExactTriangle( approximation ) );
        replacement := triangle[0];
    fi;
    summands := ShallowCopy( objects );
    summands[i] := replacement;
    result := rec( approximation := approximation, components := components, triangle := triangle,
        replacement := replacement, summands := summands, is_tilting := false,
        sequence := fail, replacement_index := fail, obstruction := fail );

    # All pairs of unchanged summands were already checked.
    for pair in Concatenation( List( indices, h -> [ i, h ] ),
            List( Difference( indices, [ i ] ), j -> [ j, i ] ) ) do
        j := pair[1];
        h := pair[2];
        n := HC_FIRST_NONZERO_SHIFT( K, summands[j], summands[h], false );
        if n <> fail then
            result.obstruction := rec( source := j, target := h, shift := n,
                morphism := BasisOfExternalHom( K, summands[j], Shift( summands[h], n ) )[1] );
            return result;
        fi;
    od;
    full := IsFullStrongExceptionalSequenceOrFail( seq );
    result.is_tilting := full;
    result.sequence := HC_ORDER_RIGID_SUMMANDS( K, summands );
    if result.sequence <> fail then
        result.replacement_index := PositionProperty( SetOfObjects( result.sequence ),
            x -> IsEqualForObjects( K, UnderlyingCell( x ), replacement ) );
        if full <> fail then
            SetIsFullStrongExceptionalSequenceOrFail( result.sequence, full );
        fi;
    fi;
    return result;
end );

InstallMethod( LeftTiltingMutation, [ IsStrongExceptionalSequence, IsPosInt ],
    { seq, i } -> HC_TILTING_MUTATION( seq, i, true ) );
InstallMethod( RightTiltingMutation, [ IsStrongExceptionalSequence, IsPosInt ],
    { seq, i } -> HC_TILTING_MUTATION( seq, i, false ) );

InstallMethod( LeftTiltingMutation, [ IsList, IsPosInt ],
    { objects, i } -> LeftTiltingMutation( CreateStrongExceptionalSequence( objects ), i ) );
InstallMethod( RightTiltingMutation, [ IsList, IsPosInt ],
    { objects, i } -> RightTiltingMutation( CreateStrongExceptionalSequence( objects ), i ) );
