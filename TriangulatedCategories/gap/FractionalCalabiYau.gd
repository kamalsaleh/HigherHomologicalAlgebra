# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Operations
#! @Section Natural isomorphisms on additive generators

#! @Description
#! For linear endofunctors of the same Hom-finite category, return a natural
#! isomorphism from F to G and its inverse, or fail if none exists on add(A).
#! The caller supplies an additive generator A. Evaluation outside add(A)
#! raises an error. The exhaustive fallback uses characteristic zero or a
#! enumerable finite field and can be exponential in the dimension of the solution space.
#! @Arguments F, G, A
#! @Returns a pair of natural transformations or fail
DeclareOperation( "NaturalIsomorphismOnAdditiveGeneratorOrFail",
    [ IsCapFunctor, IsCapFunctor, IsCapCategoryObject ] );
