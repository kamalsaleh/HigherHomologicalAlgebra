# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Naturality in both variables
#! Four closed degree-one generators go from $B$ to $C$.
#! Precomposition by $x$ kills the second row and postcomposition
#! by $y$ kills the second column. Only $xf_{11}y$ survives.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "A", [ -2, 2 ] ], [ "B", [ -2, 2 ] ],
             [ "C", [ -2, 2 ] ], [ "D", [ -2, 2 ] ] ];;
morphisms := [ [ "x", [ "A", "B" ], 0, [ -2, 2 ] ],
               [ "f11", [ "B", "C" ], 1, [ -2, 1 ] ],
               [ "f12", [ "B", "C" ], 1, [ -2, 1 ] ],
               [ "f21", [ "B", "C" ], 1, [ -2, 1 ] ],
               [ "f22", [ "B", "C" ], 1, [ -2, 1 ] ],
               [ "y", [ "C", "D" ], 0, [ -2, 2 ] ] ];;
relations := [ [ "Differential( x )" ], [ "Differential( y )" ],
               [ "Differential( f11 )" ], [ "Differential( f12 )" ],
               [ "Differential( f21 )" ], [ "Differential( f22 )" ],
               [ "PreCompose( x, f21 )" ], [ "PreCompose( x, f22 )" ],
               [ "PreCompose( f12, y )" ], [ "PreCompose( f22, y )" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations(
        objects, morphisms, relations );;
alpha := DgHomCohomologyIsomorphism( B, C, 1 );;
beta := DgHomCohomologyIsomorphism( A, D, 1 );;
left := CohomologyFunctorialAt( AsCochainComplexMorphism( HomStructure( x, y ) ), 1 );;
right := HomStructure( HomotopyClassOfDgMorphism( x ),
    ShiftOfMorphismByInteger( HomotopyClassOfDgMorphism( y ), 1 ) );;
IsIsomorphism( alpha ) and IsIsomorphism( beta );
#! true
not IsZeroForMorphisms( left );
#! true
PreCompose( left, beta ) = PreCompose( alpha, right );
#! true
RankOfObject( Source( alpha ) ) = 4 and RankOfObject( Source( beta ) ) = 1;
#! true
PreCompose( DgHomCohomologyClass( f11 ), left ) =
  DgHomCohomologyClass( PreCompose( PreCompose( x, f11 ), y ) );
#! true
IsIsomorphism( DgHomCohomologyIsomorphism( B, C, -2 ) );
#! true
#! @EndExample
