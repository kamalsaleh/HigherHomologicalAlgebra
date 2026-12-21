# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Odd shifts and nonunique representatives
#! Use the injection into the first summand in two adjacent degrees. A sign on the second component gives mutually inverse shifted maps. Changing the representative by a boundary preserves its class.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
V := CategoryOfRows( HomalgFieldOfRationals( ) );;
dg := DgCochainComplexCategory( V );;
U := CategoryOfRowsObject( V, 1 );;
u := IdentityMorphism( U );;
i := InjectionOfCofactorOfDirectSum( [ U, U ], 1 );;
p := ProjectionInFactorOfDirectSum( [ U, U ], 1 );;
v := IdentityMorphism( Range( i ) );;
a := DgCochainComplex( dg, [ i ], 0 );;
b := DgCochainComplex( dg, [ i ], 1 );;
f := DgCochainComplexMorphism( a, b, 1, [ u, -v ], 0 );;
g := DgCochainComplexMorphism( b, a, -1, [ u, -v ], 1 );;
IsClosedDgComplexMorphism( f ) and IsClosedDgComplexMorphism( g );
#! true
phi := HomotopyClassOfDgMorphism( f );;
psi := HomotopyClassOfDgMorphism( g );;
IsWellDefinedForMorphisms( phi ) and IsWellDefinedForMorphisms( psi );
#! true
DgRepresentativeOfHomotopyClass( phi, 1 ) = f;
#! true
DgRepresentativeOfHomotopyClass( psi, -1 ) = g;
#! true
composite := PreCompose( phi, ShiftOfMorphismByInteger( psi, 1 ) );;
IsCongruentForMorphisms( composite, IdentityMorphism( Source( phi ) ) );
#! true
h := DgCochainComplexMorphism( a, b, 0, [ p ], 1 );;
boundary := Differential( h );;
IsExactDgComplexMorphism( boundary ) and not IsExactDgComplexMorphism( f );
#! true
Differential( DgWitnessFromNullHomotopy( boundary ) ) = boundary;
#! true
IsCongruentForMorphisms( phi, HomotopyClassOfDgMorphism( f + boundary ) );
#! true
alpha := DgHomCohomologyIsomorphism( a, b, 1 );;
IsIsomorphism( alpha );
#! true
IsIsomorphism( DgHomCohomologyIsomorphism( b, a, -1 ) );
#! true
IsIsomorphism( DgHomCohomologyIsomorphism( a, a, 0 ) );
#! true
eta := DgHomCohomologyClass( f );;
eta = DgHomCohomologyClass( f + boundary );
#! true
PreCompose( eta, alpha ) = HomStructure( phi );
#! true
PreCompose( HomStructure( phi ), InverseForMorphisms( alpha ) ) = eta;
#! true
r := DgRepresentativeOfCohomologyClass( a, b, 1, eta );;
IsClosedDgComplexMorphism( r ) and DgHomCohomologyClass( r ) = eta;
#! true
IsCongruentForMorphisms( HomotopyClassOfDgMorphism( r ), phi );
#! true
Differential( DgWitnessFromNullHomotopy( f - r ) ) = f - r;
#! true
#! @EndExample
