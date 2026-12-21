# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk DgGradedProduct
#! This time we want the identity to survive in cohomology.
#! Take $A$ in degrees $0,1$ and $B$ in degrees $-1,0$. Give
#! $f:A\to B$ degree $-1$ and $g:B\to A$ degree $1$. Impose
#! closedness and require that the two composites be identities.
#! Since both degrees are odd, the squares for $f$ and $g$ anticommute.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "A", [ 0, 1 ] ], [ "B", [ -1, 0 ] ] ];;
morphisms := [ [ "f", [ "A", "B" ], -1, [ 0, 1 ] ],
               [ "g", [ "B", "A" ], 1, [ -1, 0 ] ] ];;
relations := [ [ "Differential( f )" ], [ "Differential( g )" ],
               [ "PreCompose( f, g ) - IdentityMorphism( A )" ],
               [ "PreCompose( g, f ) - IdentityMorphism( B )" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations(
        objects, morphisms, relations );;
#! @EndExample
#! Restrict to the full DG subcategory on these two objects.
#! A degree-$-1$ map $A\to B$ has two independent components.
#! Closedness ties them together: $d_A^0f^1=-f^0d_B^{-1}$.
#! Compute the differential in the subcategory, then use
#! <C>UnderlyingCell</C> to inspect its only possible nonzero
#! component, from $A^0$ to $B^0$.
#! @BeginExample
S := FullDgSubcategory( [ A, B ] );;
Length( BasisOfHomogeneousDgMorphisms( S[1], S[2], -1 ) );
#! 2
F := AsSubcategoryCell( S, f );;
DegreeOfDgComplexMorphism( F );
#! -1
IsZeroForMorphisms( UnderlyingCell( Differential( F ) )[0] );
#! true
#! @EndExample
#! Now apply the product in bidegree $(-1,1)$ to $[f]\otimes[g]$.
#! We obtain $[1_A]$. Unlike the disk, $A$ has no arrow from $A^1$
#! back to $A^0$ that could contract it.
#! @BeginExample
mu := DgCohomologyCompositionMorphism( S[1], S[2], S[1], -1, 1 );;
pair := TensorProductOnMorphisms( DgHomCohomologyClass( f ), DgHomCohomologyClass( g ) );;
eta := PreCompose( pair, mu );;
eta = DgHomCohomologyClass( IdentityMorphism( A ) ) and not IsZeroForMorphisms( eta );
#! true
#! @EndExample
#! In the homotopy category the first map ends at $B[-1]$.
#! Shift the second map by $-1$ to compose
#! $A\to B[-1]\to A$. The comparison in degree zero sends the
#! product computed above to precisely this composite.
#! @BeginExample
phi := HomotopyClassOfDgMorphism( f );;
psi := HomotopyClassOfDgMorphism( g );;
composite := PreCompose( phi, ShiftOfMorphismByInteger( psi, -1 ) );;
PreCompose( eta, DgHomCohomologyIsomorphism( A, A, 0 ) ) = HomStructure( composite );
#! true
#! @EndExample
#! @EndChunk
