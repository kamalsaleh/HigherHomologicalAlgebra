# SPDX-License-Identifier: GPL-2.0-or-later
ReadPackage( "VisualizationsForCAP", "examples/Octahedron.g" : skipExport := true );;
h := PreCompose( f, g );;
Assert( 0, not IsZeroForMorphisms( h ) );
rot := Rotation( t : compute_witnesses := true );;
o := ExactTriangleByOctahedralAxiom( t, StandardExactTriangle( g ),
    StandardExactTriangle( h ) : compute_witnesses := true );;
for T in [ t, rot, o ] do
    Assert( 0, IsExactTriangle( T^0, T^1, T^2 ) );
    Assert( 0, IsWellDefined( WitnessIsomorphismIntoStandardExactTriangle( T ) ) );
    Assert( 0, ForAll( [ 0 .. 2 ], j -> IsZeroForMorphisms(
        PreCompose( T^j, [ T^1, T^2, ShiftOfMorphism( T^0 ) ][j+1] ) ) ) );
od;
Assert( 0, IsCongruentForMorphisms( rot^2, -ShiftOfMorphism( f ) ) );
Assert( 0, not IsCongruentForMorphisms( rot^2, ShiftOfMorphism( f ) ) );
Assert( 0, tr.roots{[1,2]} = tr.triangles[1].arrows{[2,3]} );
Assert( 0, Length( Set( oct.roots ) ) = 12 );
Assert( 0, ForAll( oct.octahedron[2], i -> IsBound( oct.nodes[i].child ) ) );
Assert( 0, List( oct.triangles[4].arrows, i -> oct.nodes[i].source ) = oct.octahedron[2] );
Print( "Triangle tests passed\n" );
