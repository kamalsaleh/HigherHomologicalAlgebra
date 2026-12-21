# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Normal coordinates of a mixed loop
#! The degree-one generator satisfies $D(x)=x^2$ and $x^3=0$. The differential from degree one to degree two is invertible.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
loops := [ [ "x", [ "V", "V" ], 1 ] ];;
rels := [ [ "d", "x", [ [ 1, [ "x", "x" ] ] ] ],
          [ "zero", [ [ 1, [ "x", "x", "x" ] ] ] ] ];;
P := PresentedDgCategory( [ "V" ], loops, rels );;
v := DgGenerator( P, "V" );;
x := DgGenerator( P, "x" );;
xx := PreCompose( x, x );;
f := IdentityMorphism( v ) + x - 2 * xx;;
NonZeroDegreesOfMorphism( f );
#! [ 0, 1, 2 ]
DifferentialOfMorphism( f ) = xx and IsZeroForMorphisms( DifferentialOfMorphism( xx ) );
#! true
F := DgRealizationFunctor( P );;
G := InverseDgRealizationFunctor( P );;
RespectsDgStructureOnMorphism( F, f ) and ApplyFunctor( G, ApplyFunctor( F, f ) ) = f;
#! true
w := ApplyFunctor( F, v );;
ForAll( BasisOfExternalHom( w, w ), b ->
    RespectsDgStructureOnMorphism( G, b ) and ApplyFunctor( F, ApplyFunctor( G, b ) ) = b );
#! true
PresentedDgCategoryOrFail( [ "V" ], loops, [ [ "d", "x", [] ] ] ) = fail;
#! true
#! @EndExample
