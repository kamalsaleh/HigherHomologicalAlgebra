# SPDX-License-Identifier: GPL-2.0-or-later
# DerivedCategories: Derived categories of Abelian categories
#
# Declarations
#


DeclareAttribute( "LocalizationFunctor", IsHomotopyCategory );
DeclareAttribute( "UniversalFunctorFromDerivedCategory", IsCapFunctor );

#! @Description
#! Embed the underlying additive category as stalks in degree i.
#! @Arguments C, i
DeclareOperationWithCache( "StalkFunctor", [ IsDerivedCategoryByCochains, IsInt ] );

#! @Description
#! Take cohomology in degree i over an Abelian category.
#! @Arguments C, i
DeclareOperationWithCache( "CohomologyFunctor", [ IsDerivedCategoryByCochains, IsInt ] );

#! @Description
#! Descend the degreewise extension of an exact additive functor to roofs.
#! The caller must ensure exactness, so that quasi-isomorphisms are preserved.
#! @Arguments F
DeclareAttribute( "ExtendExactFunctorToDerivedCategoriesByCochains", IsCapFunctor );

#! @Description
#! Total left derived functor on bounded cochain complexes. The additive
#! functor F must act between Abelian categories and the source must have
#! terminating projective resolutions on the inputs, including roof apices.
#! @Arguments F
DeclareAttribute( "LeftDerivedFunctorByCochains", IsCapFunctor );

#! @Description
#! Total right derived functor under the dual hypotheses with terminating
#! injective resolutions.
#! @Arguments F
DeclareAttribute( "RightDerivedFunctorByCochains", IsCapFunctor );

#! @Description
#! Resolve both variables of a covariant biadditive functor on a product
#! of two Abelian categories. Requires Bicomplexes, terminating projective
#! resolutions in both variables and finite diagonals for totalization.
#! @Arguments F
DeclareAttribute( "LeftDerivedBifunctorByCochains", IsCapFunctor );

#! @Description
#! The derived tensor bifunctor from D^b(A) x D^b(A) to D^b(A).
#! The tensor product must be biadditive. The same finiteness hypotheses
#! as for LeftDerivedBifunctorByCochains apply. For the usual identification
#! with Tor assume right exactness and flat projectives on both sides.
#! @Arguments A
DeclareAttribute( "DerivedTensorProductFunctor", IsCapCategory );

#! @Description
#! Take degree -i cohomology of the derived tensor product of two
#! degree-zero stalks. Requires the hypotheses of DerivedTensorProductFunctor.
#! @Arguments A, i
DeclareOperationWithCache( "TorFunctor", [ IsCapCategory, IsInt ] );
