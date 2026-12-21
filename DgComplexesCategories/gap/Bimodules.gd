# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG bimodules
#! @Section Bimodules as DG functors

#! @Description
#! The category of DG functors from the tensor product of the signed
#! opposite of A with B to bounded total complexes of rational rows.
#! The same finiteness and basis assumptions apply as for RightDgModules.
#! @Arguments A, B
DeclareOperationWithCache( "DgBimodules", [ IsCapCategory, IsCapCategory ] );

#! @Description
#! Supply functions value(X,Y) on vertex pairs and action(a,b) on pairs
#! of original basis arrows. The first arrow acts contravariantly.
#! Extend linearly and check the module axioms. Return fail for invalid
#! images. Use DgModuleValueCategory to obtain the target category.
#! @Arguments A, B, value, action
DeclareOperation( "DgBimoduleOrFail", [ IsCapCategory, IsCapCategory, IsFunction, IsFunction ] );

#! @Description
#! Evaluate a bimodule on two original objects or two original arrows.
#! @Arguments M, x, y
DeclareOperation( "DgBimoduleAt", [ IsRightDgModule, IsCapCategoryCell, IsCapCategoryCell ] );

#! @Description
#! Evaluate a bimodule map at the indicated pair of vertices.
#! @Arguments t, X, Y
DeclareOperation( "DgComponentAt", [ IsRightDgModuleMorphism, IsCapCategoryObject, IsCapCategoryObject ] );

#! @Section The diagonal
#! @Description
#! The enriched Hom as a strict CAP DG functor on DgEnvelopingCategory(C).
#! ApplyFunctor accepts an arbitrary linear combination of tensor maps.
#! @Arguments C
DeclareAttribute( "DgHomBifunctor", IsCapCategory );

#! @Description
#! The diagonal object in DgBimodules(C,C) represented by DgHomBifunctor(C).
#! @Arguments C
DeclareAttribute( "DiagonalDgBimodule", IsCapCategory );
