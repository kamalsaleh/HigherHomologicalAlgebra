# SPDX-License-Identifier: GPL-2.0-or-later
# TriangulatedCategories: Framework for triangulated categories
#
# Implementations
#

################################################
##
## Derived Methods for Triangulated Categories
##
################################################

##
AddDerivationToCAP( ShiftOfMorphismByInteger,
                    "ShiftOfMorphismByInteger by ShiftOfObjectByInteger & ShiftOfMorphismByIntegerWithGivenObjects",
                [ [ ShiftOfObjectByInteger, 2 ],
                  [ ShiftOfMorphismByIntegerWithGivenObjects, 1 ] ],
  
  function ( homotopy_cat, alpha, n )
    local s, r;
    
    s := ShiftOfObjectByInteger( Source( alpha ), n );
    r := ShiftOfObjectByInteger( Target( alpha ), n );
    
    return ShiftOfMorphismByIntegerWithGivenObjects( homotopy_cat, s, alpha, n, r );
    
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( ShiftOfObject,
                    "ShiftOfObject by ShiftOfObjectByInteger",
              [ [ ShiftOfObjectByInteger, 1 ] ],
  
  function ( homotopy_cat, C )
    
    return ShiftOfObjectByInteger( homotopy_cat, C, 1 );
    
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( InverseShiftOfObject,
                    "InverseShiftOfObject by ShiftOfObjectByInteger",
              [ [ ShiftOfObjectByInteger, 1 ] ],
  
  function ( homotopy_cat, C )
    
    return ShiftOfObjectByInteger( homotopy_cat, C, -1 );
    
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( ShiftOfMorphismWithGivenObjects,
                    "ShiftOfMorphismWithGivenObjects by ShiftOfMorphismByIntegerWithGivenObjects",
              [ [ ShiftOfMorphismByIntegerWithGivenObjects, 1 ] ],
  
  function ( homotopy_cat, s, C, r )
    
    return ShiftOfMorphismByIntegerWithGivenObjects( homotopy_cat, s, C, 1, r );
    
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( InverseShiftOfMorphismWithGivenObjects,
                    "InverseShiftOfMorphismWithGivenObjects by ShiftOfMorphismByIntegerWithGivenObjects",
              [ [ ShiftOfMorphismByIntegerWithGivenObjects, 1 ] ],
  
  function ( homotopy_cat, s, C, r )
    
    return ShiftOfMorphismByIntegerWithGivenObjects( homotopy_cat, s, C, -1, r );
    
end : CategoryFilter := IsTriangulatedCategory );

##
# A comparison with the standard triangle must be invertible. If the
# candidate is exact, every solution is invertible by two-out-of-three
# (the first two components are identities), so one solution suffices.
AddDerivationToCAP( WitnessIsomorphismIntoStandardConeObject,
    "Compare with the standard triangle by solving the two commuting squares",
    [ [ IsEqualForObjects, 3 ], [ ShiftOfObject, 1 ],
      [ MorphismIntoStandardConeObject, 1 ], [ MorphismFromStandardConeObject, 1 ],
      [ IdentityMorphism, 2 ], [ MereExistenceOfSolutionOfLinearSystemInAbCategory, 1 ],
      [ SolveLinearSystemInAbCategory, 1 ], [ IsIsomorphism, 1 ] ],
  function ( cat, alpha, iota, pi )
    local j, q, left, right, rhs, sol;

    if not IsEqualForObjects( cat, Target( alpha ), Source( iota ) ) or
       not IsEqualForObjects( cat, Target( iota ), Source( pi ) ) or
       not IsEqualForObjects( cat, ShiftOfObject( cat, Source( alpha ) ), Target( pi ) ) then
        return fail;
    fi;

    j := MorphismIntoStandardConeObject( cat, alpha );
    q := MorphismFromStandardConeObject( cat, alpha );
    left := [ [ iota ], [ IdentityMorphism( cat, Target( iota ) ) ] ];
    right := [ [ IdentityMorphism( cat, Target( j ) ) ], [ q ] ];
    rhs := [ j, pi ];

    # CAP solvers may require a solvable system as a precondition.
    if not MereExistenceOfSolutionOfLinearSystemInAbCategory( cat, left, right, rhs ) then
        return fail;
    fi;
    sol := SolveLinearSystemInAbCategory( cat, left, right, rhs );
    if sol = fail or not IsIsomorphism( cat, sol[1] ) then
        return fail;
    fi;
    return sol[1];
end : CategoryFilter := IsTriangulatedCategory );

AddDerivationToCAP( IsExactTriangle,
    "Test for an isomorphism into the standard triangle",
    [ [ WitnessIsomorphismIntoStandardConeObject, 1 ] ],
    { cat, alpha, iota, pi } -> WitnessIsomorphismIntoStandardConeObject( cat, alpha, iota, pi ) <> fail
    : CategoryFilter := IsTriangulatedCategory );

AddDerivationToCAP( WitnessIsomorphismFromStandardConeObject,
    "Invert the comparison with the standard triangle",
    [ [ WitnessIsomorphismIntoStandardConeObject, 1 ], [ InverseForMorphisms, 1 ] ],
  function ( cat, alpha, iota, pi )
    local w;
    w := WitnessIsomorphismIntoStandardConeObject( cat, alpha, iota, pi );
    if w = fail then
        return fail;
    fi;
    return InverseForMorphisms( cat, w );
end : CategoryFilter := IsTriangulatedCategory );

# See categories and homological algebra (schapira)
AddFinalDerivation( IsIsomorphism,
                    "IsIsomorphism by deciding if the cone object is zero",
                [
                    [ StandardConeObject, 1 ],
                    [ IsZeroForObjects,  1 ]
                ],
                [
                    IsIsomorphism
                ],
  function( cat, alpha )
  
    return IsZeroForObjects( StandardConeObject( alpha ) );
    
end : CategoryFilter := IsTriangulatedCategory );


AddDerivationToCAP( DomainMorphismByOctahedralAxiomWithGivenObjects,
                    "",
                [
                    [ IdentityMorphism, 1 ],
                    [ MorphismBetweenStandardConeObjectsWithGivenObjects,  1 ]
                ],
  function( cat, s, alpha, beta, gamma, r )
    local A, id_A;
    
    A := Source( alpha );
    
    id_A := IdentityMorphism( A );
    
    return MorphismBetweenStandardConeObjectsWithGivenObjects( s, [ alpha, id_A, beta, gamma ], r );
    
end );

AddDerivationToCAP( MorphismFromConeObjectByOctahedralAxiomWithGivenObjects,
                    "",
                [
                  [ StandardConeObject, 1 ],
                  [ MorphismFromStandardConeObjectWithGivenObjects, 1 ],
                  [ MorphismIntoStandardConeObjectWithGivenStandardConeObject, 1 ],
                  [ ShiftOfObject, 2 ],
                  [ ShiftOfMorphismWithGivenObjects, 1 ],
                  [ PreCompose, 1 ]
                ],
  function( cat, s, alpha, beta, gamma, r )
    local B, pi_beta, cone_alpha, iota_alpha;
    
    B := Range( alpha );
     
    pi_beta := MorphismFromStandardConeObjectWithGivenObjects(
                          s,
                          beta,
                          ShiftOfObject( B )
                      );
    
    cone_alpha := StandardConeObject( alpha );
    
    iota_alpha := MorphismIntoStandardConeObjectWithGivenStandardConeObject(
                          alpha,
                          cone_alpha
                      );
    
    iota_alpha := ShiftOfMorphismWithGivenObjects(
                      ShiftOfObject( B ),
                      iota_alpha,
                      r
                    );
    
    return PreCompose( pi_beta, iota_alpha );
    
end );

##
AddDerivationToCAP( IsSplitEpimorphism,
                    "a morphism is triangulated categories is epi iff it is split epi",
                [
                    [ IsEpimorphism, 1 ]
                ],
  function( cat, alpha )
    return IsEpimorphism( alpha );
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( IsSplitMonomorphism,
                    "a morphism is triangulated categories is mono iff it is split mono",
                [
                    [ IsMonomorphism, 1 ]
                ],
  function( cat, alpha )
    return IsMonomorphism( alpha );
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( ShiftFactoringIsomorphismWithGivenObjects,
                    "ShiftFactoringIsomorphismWithGivenObjects using InjectionOfCofactorOfDirectSum and ShiftOfMorphism",
                [
                    [ InjectionOfCofactorOfDirectSum, 2 ],
                    [ ShiftOfMorphismWithGivenObjects, 2 ],
                    [ ShiftOfObject, 4 ],
                    [ MorphismBetweenDirectSums, 1 ],
                ],
  function( cat, s, L, r  )
    local l, Tl;

    l := List( [ 1..Length( L ) ], i -> InjectionOfCofactorOfDirectSum( L , i ) );
    Tl := List( l, m -> [ ShiftOfMorphism( m ) ] );
    return MorphismBetweenDirectSums( Tl );
    
end : CategoryFilter := IsTriangulatedCategory );

AddDerivationToCAP( ShiftExpandingIsomorphismWithGivenObjects,
                    "ShiftExpandingIsomorphismWithGivenObjects using ProjectionInFactorOfDirectSum and ShiftOfMorphism",
                [
                    [ ProjectionInFactorOfDirectSum, 2 ],
                    [ ShiftOfMorphismWithGivenObjects, 2 ],
                    [ ShiftOfObject, 4 ],
                    [ MorphismBetweenDirectSums, 1 ],
                ],
  function( cat, s, L, r  )
    local l, Tl;

    l := List( [ 1..Length( L ) ], i -> ProjectionInFactorOfDirectSum( L , i ) );
    Tl := List( l, m -> ShiftOfMorphism( m ) );
    return MorphismBetweenDirectSums( [ Tl ] );
    
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( InverseShiftFactoringIsomorphismWithGivenObjects,
                    "InverseShiftFactoringIsomorphismWithGivenObjects using InjectionOfCofactorOfDirectSum and InverseShiftOfMorphism",
                [
                    [ InjectionOfCofactorOfDirectSum, 2 ],
                    [ InverseShiftOfMorphismWithGivenObjects, 2 ],
                    [ InverseShiftOfObject, 4 ],
                    [ MorphismBetweenDirectSums, 1 ],
                ],
  function( cat, s, L, r )
    local l, Tl;

    l := List( [ 1..Length( L ) ], i -> InjectionOfCofactorOfDirectSum( L , i ) );
    Tl := List( l, m -> [ InverseShiftOfMorphism( m ) ] );
    return MorphismBetweenDirectSums( Tl );
    
 end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( InverseShiftExpandingIsomorphismWithGivenObjects,
                    "InverseShiftExpandingIsomorphismWithGivenObjects using ProjectionInFactorOfDirectSum and InverseShiftOfMorphism",
                [
                    [ ProjectionInFactorOfDirectSum, 2 ],
                    [ InverseShiftOfMorphismWithGivenObjects, 2 ],
                    [ InverseShiftOfObject, 4 ],
                    [ MorphismBetweenDirectSums, 1 ],
                ],
  function( cat, s, L, r )
    local l, Tl;

    l := List( [ 1..Length( L ) ], i -> ProjectionInFactorOfDirectSum( L , i ) );
    Tl := List( l, m -> InverseShiftOfMorphism( m ) );
    return MorphismBetweenDirectSums( [ Tl ] );
       
 end : CategoryFilter := IsTriangulatedCategory );

##



##
AddDerivationToCAP( AuslanderReitenTranslateOrFail,
    "Take the first term of the Auslander-Reiten triangle ending in the given object",
    [ [ AuslanderReitenTriangleEndingInOrFail, 1 ] ],
  function ( cat, X )
    local triangle;

    triangle := AuslanderReitenTriangleEndingInOrFail( cat, X );
    if triangle = fail then
        return fail;
    fi;
    return Source( triangle[1] );
end : CategoryFilter := IsTriangulatedCategory );

##
AddDerivationToCAP( InverseAuslanderReitenTranslateOrFail,
    "Take the last term of the Auslander-Reiten triangle starting in the given object",
    [ [ AuslanderReitenTriangleStartingInOrFail, 1 ] ],
  function ( cat, X )
    local triangle;

    triangle := AuslanderReitenTriangleStartingInOrFail( cat, X );
    if triangle = fail then
        return fail;
    fi;
    return Range( triangle[3] );
end : CategoryFilter := IsTriangulatedCategory );

# A linear form on Hom(X,SX) that does not vanish on the almost
# vanishing map induces a perfect pairing. Normalize a nonzero coordinate
# to one. For a direct sum take the sum of these diagonal traces.
BindGlobal( "TRIANGULATED_CATEGORIES_SERRE_COORDINATE", function ( coordinates )
    local j;

    j := PositionProperty( coordinates, c -> not IsZero( c ) );
    if j = fail then
        Error( "the connecting map vanishes" );
    fi;
    return row -> row[j] * coordinates[j]^-1;
end );

##
AddDerivationToCAP( RightSerreObject,
    "Sum the right Serre images of the indecomposable summands",
    [ [ KrullSchmidtDecompositionOfObject, 1 ], [ AuslanderReitenTriangleEndingInOrFail, 2 ], [ DirectSum, 1 ] ],
  function ( cat, X )
    local summands, images;

    summands := KrullSchmidtDecompositionOfObject( cat, X )[1];
    images := List( summands, function ( inclusion )
        local triangle;

        triangle := AuslanderReitenTriangleEndingInOrFail( cat, Source( inclusion ) );
        if triangle = fail then
            Error( "missing Auslander-Reiten triangle" );
        fi;
        return Range( triangle[3] );
    end );
    return DirectSum( cat, images );
end : CategoryFilter := IsCategoryWithRightSerreDuality );

##
AddDerivationToCAP( RightSerrePairing,
    "Evaluate the diagonal Serre trace on composites of basis morphisms",
    [ [ KrullSchmidtDecompositionOfObject, 1 ], [ AuslanderReitenTriangleEndingInOrFail, 2 ],
      [ RightSerreObject, 1 ], [ BasisOfExternalHom, 2 ],
      [ ProjectionInFactorOfDirectSumWithGivenDirectSum, 2 ],
      [ CoefficientsOfMorphism, 6 ], [ PreComposeList, 4 ] ],
  function ( cat, X, Y )
    local d, SX, first, second, maps, images, traces, components, entry;

    d := KrullSchmidtDecompositionOfObject( cat, X );
    SX := RightSerreObject( cat, X );
    first := BasisOfExternalHom( cat, X, Y );
    second := BasisOfExternalHom( cat, Y, SX );
    if IsEmpty( first ) then
        return [ ];
    fi;
    maps := List( d[1], f -> AuslanderReitenTriangleEndingInOrFail( cat, Source( f ) )[3] );
    images := List( maps, Range );
    traces := List( maps, f -> TRIANGULATED_CATEGORIES_SERRE_COORDINATE( CoefficientsOfMorphism( cat, f ) ) );
    components := List( [ 1 .. Length( maps ) ], j ->
        ProjectionInFactorOfDirectSumWithGivenDirectSum( cat, images, j, SX ) );
    entry := { f, g } -> Sum( [ 1 .. Length( maps ) ], j ->
        traces[j]( CoefficientsOfMorphism( cat,
            PreComposeList( cat, [ d[1][j], f, g, components[j] ] ) ) ) );
    return Concatenation( List( first, f -> List( second, g -> entry( f, g ) ) ) );
end : CategoryFilter := IsCategoryWithRightSerreDuality );

##
AddDerivationToCAP( LeftSerreObject,
    "Sum the left Serre images of the indecomposable summands",
    [ [ KrullSchmidtDecompositionOfObject, 1 ], [ AuslanderReitenTriangleStartingInOrFail, 2 ], [ DirectSum, 1 ] ],
  function ( cat, X )
    local summands, images;

    summands := KrullSchmidtDecompositionOfObject( cat, X )[1];
    images := List( summands, function ( inclusion )
        local triangle;

        triangle := AuslanderReitenTriangleStartingInOrFail( cat, Source( inclusion ) );
        if triangle = fail then
            Error( "missing Auslander-Reiten triangle" );
        fi;
        return Source( triangle[1] );
    end );
    return DirectSum( cat, images );
end : CategoryFilter := IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( LeftSerrePairing,
    "Evaluate the diagonal Serre trace on composites of basis morphisms",
    [ [ KrullSchmidtDecompositionOfObject, 1 ], [ AuslanderReitenTriangleStartingInOrFail, 2 ],
      [ LeftSerreObject, 1 ], [ BasisOfExternalHom, 2 ],
      [ InjectionOfCofactorOfDirectSumWithGivenDirectSum, 2 ],
      [ CoefficientsOfMorphism, 6 ], [ PreComposeList, 4 ] ],
  function ( cat, X, Y )
    local d, SX, first, second, maps, images, traces, components, entry;

    d := KrullSchmidtDecompositionOfObject( cat, X );
    SX := LeftSerreObject( cat, X );
    first := BasisOfExternalHom( cat, Y, X );
    second := BasisOfExternalHom( cat, SX, Y );
    if IsEmpty( first ) then
        return [ ];
    fi;
    maps := List( d[1], f -> AuslanderReitenTriangleStartingInOrFail( cat, Source( f ) )[1] );
    images := List( maps, Source );
    traces := List( maps, f -> TRIANGULATED_CATEGORIES_SERRE_COORDINATE( CoefficientsOfMorphism( cat, f ) ) );
    components := List( [ 1 .. Length( maps ) ], j ->
        InjectionOfCofactorOfDirectSumWithGivenDirectSum( cat, images, j, SX ) );
    entry := { f, g } -> Sum( [ 1 .. Length( maps ) ], j ->
        traces[j]( CoefficientsOfMorphism( cat,
            PreComposeList( cat, [ components[j], g, f, d[2][j] ] ) ) ) );
    return Concatenation( List( first, f -> List( second, g -> entry( f, g ) ) ) );
end : CategoryFilter := IsCategoryWithLeftSerreDuality );

# The pairing entries are stored in row-major order. Solve
# B(Y,SX) * S(f) = B(X,Y)^t * f (and the dual equation on the left).
BindGlobal( "TRIANGULATED_CATEGORIES_SERRE_ACTION", function ( first, second, coefficients )
    local n, matrix, solution;

    n := Length( coefficients );
    if Length( first ) <> n^2 or Length( second ) <> n^2 then
        Error( "incompatible dimensions in Serre duality" );
    fi;
    matrix := entries -> List( [ 0 .. n - 1 ], i -> entries{ i * n + [ 1 .. n ] } );
    solution := SolutionMat( TransposedMat( matrix( second ) ), coefficients * matrix( first ) );
    if solution = fail then
        Error( "inconsistent Serre pairings" );
    fi;
    return solution;
end );

##
AddDerivationToCAP( RightSerreMorphismWithGivenObjects,
    "Solve the naturality equation of the right Serre pairing",
    [ [ RightSerrePairing, 2 ], [ CoefficientsOfMorphism, 1 ], [ BasisOfExternalHom, 1 ],
      [ LinearCombinationOfMorphisms, 1 ], [ ZeroMorphism, 1 ] ],
  function ( cat, SX, alpha, SY )
    local X, Y, coefficients, solution;

    X := Source( alpha );
    Y := Range( alpha );
    coefficients := CoefficientsOfMorphism( cat, alpha );
    if IsEmpty( coefficients ) then
        return ZeroMorphism( cat, SX, SY );
    fi;
    solution := TRIANGULATED_CATEGORIES_SERRE_ACTION(
        RightSerrePairing( cat, X, Y ), RightSerrePairing( cat, Y, SX ), coefficients );
    return LinearCombinationOfMorphisms( cat, SX, solution, BasisOfExternalHom( cat, SX, SY ), SY );
end : CategoryFilter := IsCategoryWithRightSerreDuality );

##
AddDerivationToCAP( LeftSerreMorphismWithGivenObjects,
    "Solve the naturality equation of the left Serre pairing",
    [ [ LeftSerrePairing, 2 ], [ CoefficientsOfMorphism, 1 ], [ BasisOfExternalHom, 1 ],
      [ LinearCombinationOfMorphisms, 1 ], [ ZeroMorphism, 1 ] ],
  function ( cat, SX, alpha, SY )
    local X, Y, coefficients, solution;

    X := Source( alpha );
    Y := Range( alpha );
    coefficients := CoefficientsOfMorphism( cat, alpha );
    if IsEmpty( coefficients ) then
        return ZeroMorphism( cat, SX, SY );
    fi;
    solution := TRIANGULATED_CATEGORIES_SERRE_ACTION(
        LeftSerrePairing( cat, Y, X ), LeftSerrePairing( cat, X, SY ), coefficients );
    return LinearCombinationOfMorphisms( cat, SX, solution, BasisOfExternalHom( cat, SX, SY ), SY );
end : CategoryFilter := IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( MinimalRightAlmostSplitMorphism,
    "Take the second arrow of the Auslander-Reiten triangle ending in the given object",
    [ [ AuslanderReitenTriangleEndingInOrFail, 1 ] ],
  function ( cat, X )
    local triangle;

    triangle := AuslanderReitenTriangleEndingInOrFail( cat, X );
    if triangle = fail then
        Error( "expected an indecomposable object with an Auslander-Reiten triangle" );
    fi;
    return triangle[2];
end : CategoryFilter := IsTriangulatedCategory and IsCategoryWithRightAlmostSplitMorphisms );

##
AddDerivationToCAP( MinimalLeftAlmostSplitMorphism,
    "Take the second arrow of the backward rotation of the starting triangle",
    [ [ AuslanderReitenTriangleStartingInOrFail, 1 ] ],
  function ( cat, X )
    local triangle;

    triangle := AuslanderReitenTriangleStartingInOrFail( cat, X );
    if triangle = fail then
        Error( "expected an indecomposable object with an Auslander-Reiten triangle" );
    fi;
    return triangle[2];
end : CategoryFilter := IsTriangulatedCategory and IsCategoryWithLeftAlmostSplitMorphisms );

# For row-major pairings B and D solve D v = B^t id. For the shift
# comparison the rows of D are first transported by suspension.
BindGlobal( "TRIANGULATED_CATEGORIES_SERRE_COMPARISON", function ( B, D, id, transport )
    local n, matrix, rhs, rows, solution;

    n := Length( id );
    if Length( B ) <> n^2 or Length( D ) <> n^2 then
        Error( "incompatible dimensions in the Serre comparison" );
    fi;
    matrix := entries -> List( [ 0 .. n - 1 ], i -> entries{ i * n + [ 1 .. n ] } );
    rhs := id * matrix( B );
    rows := matrix( D );
    if transport <> fail then
        rows := transport * rows;
        rhs := -rhs;
    fi;
    solution := SolutionMat( TransposedMat( rows ), rhs );
    if solution = fail then
        Error( "inconsistent Serre comparison" );
    fi;
    return solution;
end );

##
AddDerivationToCAP( UnitOfSerreAdjunctionWithGivenObject,
    "Represent the left Serre trace by the right Serre pairing",
    [ [ LeftSerreObject, 1 ], [ LeftSerrePairing, 1 ], [ RightSerrePairing, 1 ],
      [ CoefficientsOfMorphism, 1 ], [ IdentityMorphism, 1 ], [ BasisOfExternalHom, 1 ],
      [ ZeroMorphism, 1 ], [ LinearCombinationOfMorphisms, 1 ] ],
  function ( cat, X, Y )
    local id, coordinates;

    id := CoefficientsOfMorphism( cat, IdentityMorphism( cat, X ) );
    if IsEmpty( id ) then
        return ZeroMorphism( cat, X, Y );
    fi;
    coordinates := TRIANGULATED_CATEGORIES_SERRE_COMPARISON(
        LeftSerrePairing( cat, X, X ),
        RightSerrePairing( cat, LeftSerreObject( cat, X ), X ), id, fail );
    return LinearCombinationOfMorphisms( cat, X, coordinates,
        BasisOfExternalHom( cat, X, Y ), Y );
end : CategoryFilter := IsCategoryWithRightSerreDuality and IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( InverseOfUnitOfSerreAdjunctionWithGivenObject,
    "Invert the component of UnitOfSerreAdjunction",
    [ [ UnitOfSerreAdjunctionWithGivenObject, 1 ], [ InverseForMorphisms, 1 ] ],
    { cat, X, Y } -> InverseForMorphisms( cat, UnitOfSerreAdjunctionWithGivenObject( cat, X, Y ) )
    : CategoryFilter := IsCategoryWithRightSerreDuality and IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( CounitOfSerreAdjunctionWithGivenObject,
    "Represent the right Serre trace by the left Serre pairing",
    [ [ RightSerreObject, 1 ], [ RightSerrePairing, 1 ], [ LeftSerrePairing, 1 ],
      [ CoefficientsOfMorphism, 1 ], [ IdentityMorphism, 1 ], [ BasisOfExternalHom, 1 ],
      [ ZeroMorphism, 1 ], [ LinearCombinationOfMorphisms, 1 ] ],
  function ( cat, X, Y )
    local id, coordinates;

    id := CoefficientsOfMorphism( cat, IdentityMorphism( cat, X ) );
    if IsEmpty( id ) then
        return ZeroMorphism( cat, Y, X );
    fi;
    coordinates := TRIANGULATED_CATEGORIES_SERRE_COMPARISON(
        RightSerrePairing( cat, X, X ),
        LeftSerrePairing( cat, RightSerreObject( cat, X ), X ), id, fail );
    return LinearCombinationOfMorphisms( cat, Y, coordinates,
        BasisOfExternalHom( cat, Y, X ), X );
end : CategoryFilter := IsCategoryWithRightSerreDuality and IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( InverseOfCounitOfSerreAdjunctionWithGivenObject,
    "Invert the component of CounitOfSerreAdjunction",
    [ [ CounitOfSerreAdjunctionWithGivenObject, 1 ], [ InverseForMorphisms, 1 ] ],
    { cat, X, Y } -> InverseForMorphisms( cat, CounitOfSerreAdjunctionWithGivenObject( cat, X, Y ) )
    : CategoryFilter := IsCategoryWithRightSerreDuality and IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( RightSerreShiftComparisonWithGivenObjects,
    "Invert the component of RightSerreShiftComparison",
    [ [ InverseOfRightSerreShiftComparisonWithGivenObjects, 1 ], [ InverseForMorphisms, 1 ] ],
    { cat, A, X, B } -> InverseForMorphisms( cat, InverseOfRightSerreShiftComparisonWithGivenObjects( cat, A, X, B ) )
    : CategoryFilter := IsCategoryWithRightSerreDuality );

##
AddDerivationToCAP( InverseOfRightSerreShiftComparisonWithGivenObjects,
    "Represent the negative transported right Serre trace after shifting",
    [ [ RightSerreObject, 1 ], [ RightSerrePairing, 2 ],
      [ ShiftOfObject, 1 ], [ ShiftOfMorphismWithGivenObjects, 2 ],
      [ CoefficientsOfMorphism, 3 ], [ IdentityMorphism, 1 ], [ BasisOfExternalHom, 2 ],
      [ LinearCombinationOfMorphisms, 1 ], [ ZeroMorphism, 1 ] ],
  function ( cat, A, X, B )
    local id, SX, T, transport, coordinates;

    id := CoefficientsOfMorphism( cat, IdentityMorphism( cat, X ) );
    if IsEmpty( id ) then
        return ZeroMorphism( cat, B, A );
    fi;
    SX := RightSerreObject( cat, X );
    T := ShiftOfObject( cat, X );
    transport := List( BasisOfExternalHom( cat, X, SX ), f ->
        CoefficientsOfMorphism( cat, ShiftOfMorphismWithGivenObjects( cat, T, f, B ) ) );
    coordinates := TRIANGULATED_CATEGORIES_SERRE_COMPARISON(
        RightSerrePairing( cat, X, X ), RightSerrePairing( cat, T, B ), id, transport );
    return LinearCombinationOfMorphisms( cat, B, coordinates,
        BasisOfExternalHom( cat, B, A ), A );
end : CategoryFilter := IsCategoryWithRightSerreDuality );

##
AddDerivationToCAP( LeftSerreInverseShiftComparisonWithGivenObjects,
    "Invert the component of LeftSerreInverseShiftComparison",
    [ [ InverseOfLeftSerreInverseShiftComparisonWithGivenObjects, 1 ], [ InverseForMorphisms, 1 ] ],
    { cat, A, X, B } -> InverseForMorphisms( cat, InverseOfLeftSerreInverseShiftComparisonWithGivenObjects( cat, A, X, B ) )
    : CategoryFilter := IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( InverseOfLeftSerreInverseShiftComparisonWithGivenObjects,
    "Represent the negative transported left Serre trace after shifting",
    [ [ LeftSerreObject, 1 ], [ LeftSerrePairing, 2 ],
      [ InverseShiftOfObject, 1 ], [ InverseShiftOfMorphismWithGivenObjects, 2 ],
      [ CoefficientsOfMorphism, 3 ], [ IdentityMorphism, 1 ], [ BasisOfExternalHom, 2 ],
      [ LinearCombinationOfMorphisms, 1 ], [ ZeroMorphism, 1 ] ],
  function ( cat, A, X, B )
    local id, SX, T, transport, coordinates;

    id := CoefficientsOfMorphism( cat, IdentityMorphism( cat, X ) );
    if IsEmpty( id ) then
        return ZeroMorphism( cat, A, B );
    fi;
    SX := LeftSerreObject( cat, X );
    T := InverseShiftOfObject( cat, X );
    transport := List( BasisOfExternalHom( cat, SX, X ), f ->
        CoefficientsOfMorphism( cat, InverseShiftOfMorphismWithGivenObjects( cat, B, f, T ) ) );
    coordinates := TRIANGULATED_CATEGORIES_SERRE_COMPARISON(
        LeftSerrePairing( cat, X, X ), LeftSerrePairing( cat, T, B ), id, transport );
    return LinearCombinationOfMorphisms( cat, A, coordinates,
        BasisOfExternalHom( cat, A, B ), B );
end : CategoryFilter := IsCategoryWithLeftSerreDuality );

##
AddDerivationToCAP( IdentityFactorizationThroughObjectOrFail,
    "Express the identity in the span of composites through the given object",
    [ [ IdentityMorphism, 1 ], [ BasisOfExternalHom, 2 ], [ PreCompose, 4 ],
      [ CoefficientsOfMorphism, 5 ], [ LinearCombinationOfMorphisms, 2 ] ],
  function ( cat, X, A )
    local id, U, V, rows, sol, n, block;

    id := CoefficientsOfMorphism( cat, IdentityMorphism( cat, X ) );
    if ForAll( id, IsZero ) then
        return [ ];
    fi;
    U := BasisOfExternalHom( cat, X, A );
    V := BasisOfExternalHom( cat, A, X );
    if IsEmpty( U ) or IsEmpty( V ) then
        return fail;
    fi;
    rows := Concatenation( List( U, u -> List( V, v ->
        CoefficientsOfMorphism( cat, PreCompose( cat, u, v ) ) ) ) );
    sol := SolutionMat( rows, id );
    if sol = fail then
        return fail;
    fi;
    n := Length( V );
    block := i -> sol{ ( i - 1 ) * n + [ 1 .. n ] };
    return List( Filtered( [ 1 .. Length( U ) ], i -> not ForAll( block( i ), IsZero ) ),
        i -> [ U[i], LinearCombinationOfMorphisms( cat, A, block( i ), V, X ) ] );
end : CategoryFilter := IsHomFiniteLinearCategory );
