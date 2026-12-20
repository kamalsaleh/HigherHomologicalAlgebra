# SPDX-License-Identifier: GPL-2.0-or-later
#! @Description
#! Normalized bar strings and endpoint pairs over a finite directed
#! split linear category. The first list is in homological degree zero.
#! The minimal version stores the same differential with a universal
#! cancellation plan. Both return fail outside the directed case.
DeclareAttribute( "BarResolutionOrFail", IsCapCategory );
DeclareAttribute( "MinimalBarResolutionOrFail", IsCapCategory );
#! @Description
#! Evaluate at a contravariant and a covariant coefficient functor.
#! The first functor has source Opposite(A). Both take values in
#! the same additive monoidal category. Degree n is cochain degree -n.
DeclareOperation( "TwoSidedBarComplex", [ IsRecord, IsCapFunctor, IsCapFunctor ] );
#! @Description
#! Evaluate on the representables Hom(-,Y) and Hom(X,-), with
#! composition as augmentation in cochain degree zero.
DeclareOperation( "AugmentedBarComplex", [ IsRecord, IsCapCategoryObject, IsCapCategoryObject ] );
DeclareOperation( "IsExactBarResolution", [ IsRecord ] );
DeclareOperation( "BarBettiNumbers", [ IsRecord, IsInt ] );
#! @Description
#! Compare arrows and minimal relations of the minimal presentation
#! with bar homology in degrees one and two. The two comparison maps
#! are expressed in the surviving endpoint bases.
DeclareAttribute( "BarPresentationComparisonOrFail", IsFpAlgebroidFromDataTables );
