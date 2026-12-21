# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Finitely supported graded morphisms
#! @Section The total category
DeclareCategory( "IsTotalDgCategory", IsCapCategory );
DeclareCategory( "IsTotalDgObject", IsCapCategoryObject );
DeclareCategory( "IsTotalDgMorphism", IsCapCategoryMorphism );

#! @Description
#! Form the Ab-category of bounded DG cochain complexes with finite sums
#! of homogeneous maps. Also accepts generated DG categories and their
#! categories of DG functors. Use ObjectConstructor to wrap a complex and
#! ObjectDatum to recover it. The outer degree n of a coefficient is
#! independent of its position i in the complex.
#! @Arguments D
#! @Returns a CAP category
DeclareAttribute( "TotalDgCategory", IsDgCochainComplexCategory );
DeclareAttribute( "TotalDgCategory", IsGeneratedDgSubcategory );
DeclareAttribute( "TotalDgCategory", IsDgFunctorCategory );
DeclareCategory( "IsTotalDgNaturalTransformation", IsTotalDgMorphism );

#! @Description
#! Sum parallel homogeneous maps from the underlying complexes of X to Y.
#! Repeated degrees are added. An empty list gives the zero map.
#! MorphismDatum returns a pair consisting of a finite degree hull and
#! a Z-function. The constructor restricts the function to the hull.
#! @Arguments X, maps, Y
#! @Returns a total morphism
DeclareOperation( "TotalDgMorphism", [ IsTotalDgObject, IsList, IsTotalDgObject ] );

DeclareAttribute( "DegreeHullOfTotalDgMorphism", IsTotalDgMorphism );

#! @Description
#! The Z-function of homogeneous coefficients, extended by typed zeros.
#! @Arguments f
DeclareAttribute( "HomogeneousComponentsOfMorphism", IsTotalDgMorphism );

#! @Description
#! Apply the cochain differential to each coefficient and raise its degree by one.
#! @Arguments f
DeclareAttribute( "Differential", IsTotalDgMorphism );
