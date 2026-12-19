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

#! @Description
#! For positive p and integer q, compare the p-th power of the right Serre
#! functor with the q-th power of suspension on add(A). Supply an additive
#! generator A of the Hom-finite triangulated category. This checks linear
#! naturality only. The first transformation goes from the Serre power
#! to the shift power and the second is its inverse.
#! @Arguments A, p, q
#! @Returns a pair of natural transformations or fail
DeclareOperation( "SerrePowerIsomorphismOrFail", [ IsCapCategoryObject, IsPosInt, IsInt ] );

#! @Description
#! As for SerrePowerIsomorphismOrFail, with the additional equation for
#! compatibility with suspension. The generator must contain its suspension
#! in its additive closure. For suspension use the negative identity
#! comparison, and for the right Serre functor use the signed trace comparison.
#! Only when add(A) is the entire category does this certify the relation
#! on the entire category. Existence for (p,q) does not imply minimality.
#! @Arguments A, p, q
#! @Returns a pair of natural transformations or fail
DeclareOperation( "ExactSerrePowerIsomorphismOrFail", [ IsCapCategoryObject, IsPosInt, IsInt ] );
