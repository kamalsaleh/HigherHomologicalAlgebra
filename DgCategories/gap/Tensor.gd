# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG opposites and tensor products
#! @Section Tensor products over a common ring

DeclareCategory( "IsDgTensorProductCategory", IsCapCategory );
DeclareCategory( "IsDgTensorObject", IsCapCategoryObject );
DeclareCategory( "IsDgTensorMorphism", IsCapCategoryMorphism );
DeclareAttribute( "DgTensorFactors", IsDgTensorProductCategory );
DeclareAttribute( "DgTensorFactors", IsDgTensorObject );
DeclareAttribute( "DgTensorCoordinates", IsDgTensorMorphism );

#! @BeginGroup
#! @Description
#! Form the external tensor product of two DG categories over the
#! same commutative ring with computable finite free external Homs.
#! Applied to objects or morphisms this forms a pair or a pure tensor.
#! The second index varies fastest in the external basis.
#! @Arguments A, B
DeclareOperationWithCache( "DgTensorProduct", [ IsCapCategory, IsCapCategory ] );
#! @Arguments X, Y
DeclareOperation( "DgTensorProduct", [ IsCapCategoryObject, IsCapCategoryObject ] );
#! @Arguments f, g
DeclareOperation( "DgTensorProduct", [ IsCapCategoryMorphism, IsCapCategoryMorphism ] );
#! @EndGroup

#! @Description
#! The strict DG functor exchanging the factors of T with the Koszul sign.
#! @Arguments T
DeclareAttribute( "DgTensorSwap", IsDgTensorProductCategory );

#! @Description
#! Form the tensor product of the signed opposite of A with A, in that order.
#! @Arguments A
DeclareAttribute( "DgEnvelopingCategory", IsCapCategory );
