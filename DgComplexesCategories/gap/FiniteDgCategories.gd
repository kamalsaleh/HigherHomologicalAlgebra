# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Finite DG categories and endomorphism algebras
#! @Section Full DG subcategories

DeclareCategory( "IsFiniteFullDgSubcategory", IsCapFullSubcategoryGeneratedByFiniteNumberOfObjects );
DeclareCategory( "IsDgEndomorphismAlgebra", IsFiniteFullDgSubcategory );

#! @Description
#! Form the full DG subcategory on a nonempty list of bounded DG complexes
#! in the same category. Use <C>S[i]</C> to access the generators and
#! <C>UnderlyingCell</C> to recover their ambient objects or morphisms.
#! @Arguments L
#! @Returns a CAP full subcategory
DeclareOperation( "FullDgSubcategory", [ IsDenseList ] );

DeclareAttribute( "DegreeOfDgComplexMorphism", IsMorphismInAFullSubcategory );
DeclareAttribute( "Differential", IsMorphismInAFullSubcategory );

#! @Description
#! Interpret a basis of generalized elements of the degree-$n$ Hom object
#! as homogeneous maps. The maps need not be closed.
#! @Arguments X, Y, n
#! @Returns a list of homogeneous morphisms
DeclareOperationWithCache( "BasisOfHomogeneousDgMorphisms", [ IsDgCochainComplex, IsDgCochainComplex, IsInt ] );
DeclareOperation( "BasisOfHomogeneousDgMorphisms", [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt ] );

#! @Description
#! Return the tensor map for left-to-right composition of degree-$p$
#! maps from X to Y and degree-$q$ maps from Y to Z.
#! @Arguments X, Y, Z, p, q
#! @Returns a morphism in the base Hom range
DeclareOperationWithCache( "DgCompositionMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsDgCochainComplex, IsInt, IsInt ] );
DeclareOperation( "DgCompositionMorphism", [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt, IsInt ] );

#! @Description
#! Compose cohomology classes by lifting basis elements to cycles,
#! composing the lifts and taking classes in degree $p+q$.
#! @Arguments X, Y, Z, p, q
#! @Returns a morphism in the base Hom range
DeclareOperationWithCache( "DgCohomologyCompositionMorphism", [ IsDgCochainComplex, IsDgCochainComplex, IsDgCochainComplex, IsInt, IsInt ] );

DeclareOperation( "DgCohomologyCompositionMorphism",
    [ IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsObjectInAFullSubcategory, IsInt, IsInt ] );

#! @Section The one-object case

#! @Description
#! Construct the one-object full DG category on X. Its unique Hom
#! complex with composition and identity is the DG endomorphism algebra.
#! @Arguments X
#! @Returns a DG endomorphism algebra
DeclareAttribute( "DgEndomorphismAlgebra", IsDgCochainComplex );

#! @Description
#! Return the underlying cochain complex of the algebra in the DG Hom range.
#! @Arguments E
#! @Returns a DG complex
DeclareAttribute( "DgAlgebraComplex", IsDgEndomorphismAlgebra );

#! @Description
#! Return the degree-zero element corresponding to the identity.
#! @Arguments E
#! @Returns a morphism from the distinguished object
DeclareAttribute( "DgAlgebraUnit", IsDgEndomorphismAlgebra );

#! @Description
#! Multiply degrees p and q in E by graded composition.
#! @Arguments E, p, q
#! @Returns a morphism from the tensor product to degree $p+q$
DeclareOperation( "DgAlgebraMultiplication", [ IsDgEndomorphismAlgebra, IsInt, IsInt ] );
