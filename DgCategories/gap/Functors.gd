# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter DG functors and transformations
#! @Section Strict functors
#! @Description
#! A CAP functor known to be additive, preserve each degree and commute
#! with the differential. Only set this property after establishing the laws.
#! @Arguments F
DeclareProperty( "IsDgFunctor", IsCapFunctor );

#! @Description
#! Test preservation of degree projections and the differential on f.
#! This local test does not certify additivity or functoriality.
#! @Arguments F, f
DeclareOperation( "RespectsDgStructureOnMorphism", [ IsCapFunctor, IsCapCategoryMorphism ] );

#! @Description
#! Test signed naturality of the two proposed components u and v
#! at the source and range of f. All three maps can have mixed degrees.
#! @Arguments F, G, f, u, v
DeclareOperation( "IsDgNaturalOnMorphism",
    [ IsCapFunctor, IsCapFunctor, IsCapCategoryMorphism, IsCapCategoryMorphism, IsCapCategoryMorphism ] );
