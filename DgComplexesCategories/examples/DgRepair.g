# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section Recovering a lost composite
#! With no equations on the differentials, disjoint supports kill $ab$. The kernel detects the loss before we rebuild the realization.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ 0, 1 ] ], [ "Z", [ 1, 1 ] ] ];;
arrows := [ [ "a", [ "X", "Y" ], 0, fail ],
            [ "b", [ "Y", "Z" ], 0, fail ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, [] );;
compare := C -> DgRealizationOnHom( DgGenerator( C, "X" ), DgGenerator( C, "Z" ) );;
f := compare( S );;
IsWellDefinedForMorphisms( f );
#! true
not IsZeroForObjects( KernelObject( f[0] ) );
#! true
not IsFaithfulDgRealization( S );
#! true
T := FaithfulDgRealization( S );;
IsFaithfulDgRealization( T );
#! true
g := compare( T );;
IsWellDefinedForMorphisms( g );
#! true
ForAll( [ 0 .. 2 ], n -> IsIsomorphism( g[n] ) );
#! true
ab := PreCompose( DgGenerator( T, "a" ), DgGenerator( T, "b" ) );;
not IsZeroForMorphisms( ab[0] );
#! true
#! @EndExample
