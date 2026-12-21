# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Imposing closedness by relations
#! The same pair of complexes admits closed generators of degrees zero and one.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
objects := [ [ "A", [ 0, 2 ], "A" ], [ "B", [ 0, 2 ], "B" ] ];;
maps := [ [ "f", [ "A", "B" ], 0, [ 0, 2 ], "f" ],
          [ "g", [ "A", "B" ], 1, [ 0, 1 ], "g" ] ];;
relations := [ [ "d", "f", [] ], [ "d", "g", [] ] ];;
datum := [ objects, maps, relations ];;
copy := StructuralCopy( datum );;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( datum );;
datum = copy;
#! true
f := DgGenerator( S, "f" );;
g := DgGenerator( S, "g" );;
Source( f ) = DgGenerator( S, "A" ) and Range( g ) = DgGenerator( S, "B" );
#! true
DegreeOfDgComplexMorphism( f ) = 0 and IsClosedDgComplexMorphism( f );
#! true
DegreeOfDgComplexMorphism( g ) = 1 and IsClosedDgComplexMorphism( g );
#! true
#! @EndExample
