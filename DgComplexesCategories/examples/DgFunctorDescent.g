# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples and Tests
#! @Section A quotient functor forced by component supports
#! In $S$ the product $ab$ vanishes. The faithful realization $T$ maps to $S$, while the reverse assignment fails the kernel test.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );
#! true
vertices := [ [ "X", [ 0, 0 ] ], [ "Y", [ 0, 1 ] ], [ "Z", [ 1, 1 ] ] ];;
arrows := [ [ "a", [ "X", "Y" ], 0, fail ],
            [ "b", [ "Y", "Z" ], 0, fail ] ];;
S := DgCochainComplexCategoryFromGeneratorsAndRelations( vertices, arrows, [] );;
T := FaithfulDgRealization( S );;
DgFunctorByImagesOrFail( S, T, SetOfObjects( T ), GeneratingDgMorphisms( T ) ) = fail;
#! true
P := DgFunctorByImages( T, S, SetOfObjects( S ), GeneratingDgMorphisms( S ) );;
ab := PreCompose( DgGenerator( T, "a" ), DgGenerator( T, "b" ) );;
not IsZeroForMorphisms( ab[0] );
#! true
IsZeroForMorphisms( HomStructure( ApplyFunctor( P, ab ) )[0] );
#! true
IsWellDefinedForMorphisms( DgFunctorOnHom( P, Source( ab ), Range( ab ) ) );
#! true
a := DgGenerator( T, "a" );;
ApplyFunctor( P, Differential( a ) ) = Differential( ApplyFunctor( P, a ) );
#! true
#! @EndExample
