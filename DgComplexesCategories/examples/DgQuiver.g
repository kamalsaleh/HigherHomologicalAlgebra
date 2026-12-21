# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A degree-one class and a boundary
#! Start with the arrow $A^{-1}\to A^0$. Impose $D(f)=0$ on
#! $f^{-1}:A^{-1}\to B^0$. There is no arrow from $A^0$ to $B^0$
#! to give a homotopy. For target $C$, the only degree-one path
#! is $d_A^{-1}h^0$, which is precisely $D(h)^{-1}$.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "A", [ -1, 0 ] ], [ "B", [ 0, 1 ] ],
             [ "C", [ -1, 0 ] ] ];;
morphisms := [ [ "f", [ "A", "B" ], 1, [ -1, -1 ] ],
               [ "h", [ "A", "C" ], 0, [ 0, 0 ] ] ];;
relations := [ [ "Differential( f )" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations(
        objects, morphisms, relations );;
IsClosedDgComplexMorphism( f ) and not IsExactDgComplexMorphism( f );
#! true
phi := HomotopyClassOfDgMorphism( f );;
not IsZeroForMorphisms( phi );
#! true
alpha := DgHomCohomologyIsomorphism( A, B, 1 );;
IsIsomorphism( alpha ) and not IsZeroForObjects( Source( alpha ) );
#! true
eta := DgHomCohomologyClass( f );;
PreCompose( eta, alpha ) = HomStructure( phi );
#! true
DgRepresentativeOfCohomologyClass( A, B, 1, eta ) = f;
#! true
boundary := Differential( h );;
not IsZeroForMorphisms( boundary[-1] ) and IsExactDgComplexMorphism( boundary );
#! true
IsZeroForObjects( Source( DgHomCohomologyIsomorphism( A, C, 1 ) ) );
#! true
#! @EndExample
