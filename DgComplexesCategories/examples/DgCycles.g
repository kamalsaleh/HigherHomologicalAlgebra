# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk DgCycles
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "A", [ -2, 2 ] ], [ "B", [ -2, 2 ] ] ];;
morphisms := [ [ "f", [ "A", "B" ], 0, [ -2, 2 ] ],
               [ "h", [ "A", "B" ], -1, [ -1, -1 ] ] ];;
relations := [ [ "Differential( f )" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations(
        objects, morphisms, relations );;
IsClosedDgComplexMorphismInDegreeZero( f );
#! true
a := AsCochainComplex( A );;
AsDgCochainComplex( a ) = A;
#! true
AsCochainComplex( AsDgCochainComplex( a ) ) = a;
#! true
e := IdentityMorphism( A );;
AsCochainComplexMorphism( e ) = IdentityMorphism( a );
#! true
F := AsCochainComplexMorphism( f );;
AsDgCochainComplexMorphism( F ) = f;
#! true
AsCochainComplexMorphism( PreCompose( e + e, f ) ) =
  PreCompose( AsCochainComplexMorphism( e + e ), F );
#! true
g := f + Differential( h );;
IsClosedDgComplexMorphismInDegreeZero( g ) and f <> g;
#! true
G := AsCochainComplexMorphism( g );;
F = G;
#! false
DgHomCohomologyClass( f ) = DgHomCohomologyClass( g );
#! true
Q := ProjectionOntoDgHomotopyCategory( dg );;
phi := ApplyFunctor( Q, F );;
psi := ApplyFunctor( Q, G );;
IsCongruentForMorphisms( phi, psi );
#! true
IsCongruentForMorphisms( phi, HomotopyClassOfDgMorphism( f ) );
#! true
IsZeroForMorphisms( phi );
#! false
r := DgRepresentativeOfHomotopyClass( phi, 0 );;
DgHomCohomologyClass( r ) = DgHomCohomologyClass( f );
#! true
Differential( DgWitnessFromNullHomotopy( g - f ) ) = g - f;
#! true
#! @EndExample
#! @EndChunk
