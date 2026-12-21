# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Finitely supported graded morphisms
#! @Section The total category
DeclareCategory( "IsTotalDgCategory", IsCapCategory );
DeclareCategory( "IsTotalDgObject", IsCapCategoryObject );
DeclareCategory( "IsTotalDgMorphism", IsCapCategoryMorphism );

#! @Description
#! Form the Ab-category of bounded DG cochain complexes with finite sums
#! of homogeneous maps. Use ObjectConstructor to wrap a complex and
#! ObjectDatum to recover it. The outer degree n of a coefficient is
#! independent of its position i in the complex.
#! @Arguments D
#! @Returns a CAP category
DeclareOperationWithCache( "TotalDgCategory", [ IsDgCochainComplexCategory ] );

#! @Description
#! Sum parallel homogeneous maps from the underlying complexes of X to Y.
#! Repeated degrees are added. An empty list gives the zero map.
#! MorphismDatum returns a pair consisting of a finite degree hull and
#! a Z-function. The constructor restricts the function to the hull.
#! @Arguments X, maps, Y
#! @Returns a total morphism
DeclareOperation( "TotalDgMorphism", [ IsTotalDgObject, IsList, IsTotalDgObject ] );

#! @Description
#! Return the degree n projection in the total category.
#! To obtain its homogeneous coefficient with degree retained even
#! for zero, evaluate HomogeneousComponentsOfMorphism at n.
#! @Arguments f, n
#! @Returns a total morphism
DeclareOperation( "HomogeneousComponentOfMorphism", [ IsTotalDgMorphism, IsInt ] );

#! @Description
#! Multiply the degree n component by the parity sign of n.
#! @Arguments f
#! @Returns a total morphism
DeclareAttribute( "GradingInvolution", IsTotalDgMorphism );

#! @Description
#! The unique nonzero degree, or fail for zero and mixed maps.
#! @Arguments f
#! @Returns an integer or fail
DeclareAttribute( "DegreeOfHomogeneousMorphismOrFail", IsTotalDgMorphism );

#! @Description
#! Test whether the support has at most one element.
#! @Arguments f
DeclareProperty( "IsHomogeneousMorphism", IsTotalDgMorphism );

#! @Description
#! A finite sorted list containing the support, possibly including canceled terms.
#! @Arguments f
DeclareAttribute( "DegreeHullOfMorphism", IsTotalDgMorphism );

#! @Description
#! The sorted degrees with nonzero coefficients.
#! @Arguments f
DeclareAttribute( "NonZeroDegreesOfMorphism", IsTotalDgMorphism );

#! @Description
#! The Z-function of homogeneous coefficients, extended by typed zeros.
#! @Arguments f
DeclareAttribute( "HomogeneousComponentsOfMorphism", IsTotalDgMorphism );

#! @Description
#! Apply the cochain differential to each coefficient and raise its degree by one.
#! @Arguments f
DeclareAttribute( "Differential", IsTotalDgMorphism );
