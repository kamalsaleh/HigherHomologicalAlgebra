# SPDX-License-Identifier: GPL-2.0-or-later

DeclareCategory( "IsStableCategory", IsQuotientCategory );
DeclareProperty( "IsStableCategoryFromExactStructure", IsStableCategory );
DeclareCategory( "IsStableCategoryCell", IsCapCategoryCell );
DeclareCategory( "IsStableCategoryObject", IsStableCategoryCell and IsQuotientCategoryObject );
DeclareCategory( "IsStableCategoryMorphism", IsStableCategoryCell and IsQuotientCategoryMorphism );

#! @Chapter Stable categories
#! @Section Constructors
#! @Description
#! Quotient of a finalized additive category by a two-sided additive ideal.
#! The predicate tests membership of an ambient morphism in the ideal.
#! @Arguments C, predicate
DeclareOperation( "StableCategory", [ IsCapCategory, IsFunction ] );

#! @Description
#! Use the lifting system installed on the finalized additive category C.
#! @Arguments C
DeclareOperation( "StableCategoryByClassOfLiftingObjects", [ IsCapCategory ] );

#! @Description
#! Pass a right approximation of each target. Its source belongs to the
#! chosen class and every map from that class factors through it.
#! @Arguments C, approximation
DeclareOperation( "StableCategoryByClassOfLiftingObjects", [ IsCapCategory, IsFunction ] );

#! @Description
#! Use the colifting system installed on the finalized additive category C.
#! @Arguments C
DeclareOperation( "StableCategoryByClassOfColiftingObjects", [ IsCapCategory ] );

#! @Description
#! Dually, pass a left approximation of each source.
#! @Arguments C, approximation
DeclareOperation( "StableCategoryByClassOfColiftingObjects", [ IsCapCategory, IsFunction ] );

#! @Description
#! Use the exact operations installed on a finalized Frobenius category.
#! @Arguments C
DeclareOperation( "StableCategoryOfFrobeniusCategory", [ IsCapCategory ] );

#! @Description
#! Compatibility form for finalized categories without an installed exact structure.
#! The caller certifies a Frobenius exact structure. Supply stable choices
#! of inflations into injectives and deflations from projectives.
#! Ambient kernels, cokernels, pushouts, lifts and colifts must compute
#! the corresponding exact constructions on these maps.
#! @Arguments C, inflation, deflation
DeclareOperation( "StableCategoryOfFrobeniusCategory", [ IsCapCategory, IsFunction, IsFunction ] );

DeclareOperation( "StableCategoryObject", [ IsStableCategory, IsCapCategoryObject ] );
DeclareOperation( "StableCategoryMorphism", [ IsStableCategory, IsCapCategoryMorphism ] );
DeclareOperation( "StableCategoryMorphism", [ IsStableCategoryObject, IsCapCategoryMorphism, IsStableCategoryObject ] );
DeclareAttribute( "CongruencyTestFunction", IsStableCategory );
