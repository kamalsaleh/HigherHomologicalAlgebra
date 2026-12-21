

#! @Chapter Examples and Tests

#! @Section Homomorphism structure on objects

#! The Hom complex occupies degrees -6 through -3. Outside this interval only the zero map remains.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
u := IdentityMorphism( CategoryOfRowsObject( V, 1 ) );;
a := DgCochainComplex( dg, [ u ], 3 );;
b := DgCochainComplex( dg, [ u, ZeroMorphism( Source( u ), Source( u ) ) ], -2 );;
hc := HomStructure( a, b );;
LowerBoundOfDgComplex( hc ) = -6 and UpperBoundOfDgComplex( hc ) = -3;
#! true
h := DgCochainComplexMorphism( a, b, -6, [ u ], 4 );;
f := Differential( h );;
DegreeOfDgComplexMorphism( f ) = -5 and f[3] = u and f[4] = -u;
#! true
IsClosedDgComplexMorphism( f ) and IsExactDgComplexMorphism( f );
#! true
w := WitnessForExactnessOfDgComplexMorphism( f );;
DegreeOfDgComplexMorphism( w ) = -6 and Differential( w ) = f;
#! true
HomStructure( a, b, HomStructure( h ) ) = h;
#! true
z := DgCochainComplexMorphism( a, b, -7, [ ], 3 );;
HomStructure( a, b, HomStructure( z ) ) = z;
#! true
IsExactDgComplexMorphism( z ) and Differential( WitnessForExactnessOfDgComplexMorphism( z ) ) = z;
#! true
t := DgCochainComplexMorphism( a, b, -2, [ ], 3 );;
HomStructure( a, b, HomStructure( t ) ) = t;
#! true
g := DgCochainComplexMorphism( b, a, 6, [ u ], -2 );;
DegreeOfDgComplexMorphism( Differential( g ) ) = 7 and IsClosedDgComplexMorphism( g );
#! true
HomStructure( b, a, HomStructure( g ) ) = g;
#! true
#! @EndExample
