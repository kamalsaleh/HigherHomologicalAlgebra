# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG opposites and tensor products
#! @Section Signed opposites

DeclareCategory( "IsDgOppositeCategory", IsCapCategory );
DeclareCategory( "IsDgOppositeObject", IsCapCategoryObject );
DeclareCategory( "IsDgOppositeMorphism", IsCapCategoryMorphism );

#! @BeginGroup
#! @Description
#! Reverse arrows with the Koszul sign on composition. Apply the same
#! operation to an object, morphism or strict DG functor. Applying it
#! twice recovers the original input. The differential is unchanged.
#! @Arguments C
DeclareAttribute( "DgOpposite", IsCapCategory );
#! @Arguments X
DeclareAttribute( "DgOpposite", IsCapCategoryObject );
#! @Arguments f
DeclareAttribute( "DgOpposite", IsCapCategoryMorphism );
#! @EndGroup
