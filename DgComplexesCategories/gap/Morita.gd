# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Derived Morita comparison
#! @Section Full embeddings and Hochschild restriction

#! @Description
#! Match the external bases in their given order on each Hom. Check
#! injectivity on vertices, units, degrees, differentials and products.
#! Return a strict full DG embedding or fail.
#! @Arguments A, C, images
DeclareOperation( "DgFullEmbeddingByBasisOrFail", [ IsCapCategory, IsCapCategory, IsList ] );

#! @Description
#! Restrict normalized cochains along a fully faithful linear DG functor.
#! Return fail for a noninjective object map or a noninvertible Hom map.
#! @Arguments F, p
DeclareOperationWithCache( "DgHochschildRestrictionOrFail", [ IsCapFunctor, IsInt ] );

#! @Description
#! Induced restriction on degree n cohomology. Require a bar length
#! certificate on both sides.
#! @Arguments F, p, n
DeclareOperationWithCache( "DgHochschildRestrictionAtOrFail", [ IsCapFunctor, IsInt, IsInt ] );

#! @Description
#! Transport from the source of F to the source of G through their common
#! target. Require both restrictions to be isomorphisms in degree n.
#! This tests cohomology and does not decide generation by a tilting object.
#! @Arguments F, G, p, n
DeclareOperation( "DgMoritaComparisonAtOrFail", [ IsCapFunctor, IsCapFunctor, IsInt, IsInt ] );

#! @Description
#! Lift a row cocycle along the actual restriction of cycle objects at
#! stage p. Return fail for a noncycle or if the lift does not exist.
#! @Arguments F, p, n, f
DeclareOperation( "DgHochschildCocycleLiftOrFail", [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism ] );

#! @Section Mixed cup products
#! @Description
#! For two slice embeddings into the same category, invert their joint
#! degree-one restriction. Return fail unless the restriction is invertible.
#! @Arguments F, G, p
DeclareOperation( "DgHochschildSliceInverseOrFail", [ IsCapFunctor, IsCapFunctor, IsInt ] );

#! @Description
#! Take the mixed cup product of the two degree-one summands obtained
#! from the slice inverse. The source has the Cartesian basis order,
#! second index fastest. Require an isomorphism onto degree two.
#! @Arguments F, G, p
DeclareOperation( "DgHochschildMixedCupIsomorphismOrFail", [ IsCapFunctor, IsCapFunctor, IsInt ] );
