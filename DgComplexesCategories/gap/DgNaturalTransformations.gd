# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG functor categories
#! @Section Constructors and operations

DeclareCategory( "IsDgFunctorCategory", IsCapCategory );
DeclareCategory( "IsDgFunctorObject", IsCapCategoryObject );
DeclareCategory( "IsDgNaturalTransformation", IsDgComplexMorphism );

#! @Description
#! Construct the CAP category of strict DG functors by images and
#! homogeneous graded natural transformations.
#! @Arguments S, T
#! @Returns a CAP category
DeclareOperationWithCache( "DgFunctorCategory", [ IsGeneratedDgSubcategory, IsGeneratedDgSubcategory ] );

#! @Description
#! Wrap a CAP functor constructed by images. Recover it with <C>ObjectDatum</C>.
#! @Arguments F
#! @Returns a DG functor object
DeclareOperation( "DgFunctorObject", [ IsCapFunctor ] );

#! @Description
#! Construct a transformation from its homogeneous components in source
#! vertex order. Return fail for incompatible or nonnatural components.
#! @Arguments F, G, n, components
#! @Returns a transformation or fail
DeclareOperation( "DgNaturalTransformationOrFail",
    [ IsDgFunctorObject, IsDgFunctorObject, IsInt, IsList ] );

#! @Description
#! Construct a transformation or raise an error for invalid components.
#! @Arguments F, G, n, components
#! @Returns a homogeneous transformation
DeclareOperation( "DgNaturalTransformation",
    [ IsDgFunctorObject, IsDgFunctorObject, IsInt, IsList ] );

#! @Description
#! Embed the complex of natural transformations in the direct sum of
#! component Hom complexes.
#! @Arguments F, G
#! @Returns a cochain morphism
DeclareOperationWithCache( "EmbeddingOfDgNaturalTransformations", [ IsDgFunctorObject, IsDgFunctorObject ] );

#! @Description
#! Convert a closed transformation of degree zero into a CAP natural transformation.
#! @Arguments eta
#! @Returns a CAP natural transformation
DeclareAttribute( "AsCapNaturalTransformation", IsDgNaturalTransformation );

#! @Description
#! Compute a basis of all graded natural transformations of degree n,
#! including those with nonzero differential.
#! @Arguments F, G, n
#! @Returns a list of transformations
DeclareOperation( "BasisOfHomogeneousDgMorphisms", [ IsDgFunctorObject, IsDgFunctorObject, IsInt ] );
