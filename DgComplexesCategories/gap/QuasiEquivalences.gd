# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Hochschild transport along DG quasi-equivalences
#! @Section The graph comparison

#! @Description
#! Check a strict DG functor on all Hom complexes. Require every target
#! vertex to be in the image or covered by an explicit pair of closed
#! degree-zero maps inverse modulo boundaries.
#! @Arguments F, witnesses
DeclareOperation( "IsDgQuasiEquivalenceWithWitnesses", [ IsCapFunctor, IsList ] );

#! @Description
#! Return the two cochain maps to cochains with graph coefficients.
#! This construction only needs a strict linear DG functor.
#! @Arguments F, p
DeclareOperationWithCache( "DgHochschildGraphMaps", [ IsCapFunctor, IsInt ] );

#! @BeginGroup
#! @Description
#! Return the forward map in degree n through the graph comparison.
#! Require a verified DG quasi-equivalence, certified end degrees and
#! two invertible maps on cohomology. Omit witnesses for a functor
#! surjective on vertices.
#! @Arguments F, p, n
DeclareOperationWithCache( "DgHochschildTransportAtOrFail", [ IsCapFunctor, IsInt, IsInt ] );
#! @Arguments F, p, n, witnesses
DeclareOperation( "DgHochschildTransportAtOrFail", [ IsCapFunctor, IsInt, IsInt, IsList ] );
#! @EndGroup

#! @BeginGroup
#! @Description
#! Return a transported cocycle and a primitive of the difference
#! of the two graph images, or fail. Supply witnesses for missing vertices.
#! @Arguments F, p, n, f
DeclareOperation( "DgHochschildTransportCocycleOrFail",
    [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism ] );

#! @Arguments F, p, n, f, witnesses
DeclareOperation( "DgHochschildTransportCocycleOrFail",
    [ IsCapFunctor, IsInt, IsInt, IsCapCategoryMorphism, IsList ] );
#! @EndGroup

#! @Section Ordinary tilted endomorphisms
#! @Description
#! Construct the projection to the ordinary degree-zero category of a
#! nonpositive DG category with cohomology concentrated in degree zero.
#! Require nonzero identity classes at every vertex.
#! @Arguments C
DeclareAttribute( "DgH0ProjectionFunctorOrFail", IsCapCategory );

#! @Description
#! Compose the triangular comparison with transport along the projection
#! of the tilted block to its ordinary degree-zero category.
#! @Arguments C, p, n
DeclareOperation( "DgOrdinaryTiltingComparisonAtOrFail", [ IsDgTiltingBlockCategory, IsInt, IsInt ] );
