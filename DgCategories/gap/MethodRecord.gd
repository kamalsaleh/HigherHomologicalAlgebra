# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Graded and differential graded categories
#! @Section Categorical properties

#! @Description
#! An Ab-category with a direct sum grading on each Hom group,
#! degree-zero identities and composition of degree zero.
#! @Arguments C
DeclareProperty( "IsZGradedCategory", IsCapCategory );
AddCategoricalProperty( [ "IsZGradedCategory", "IsZGradedCategory" ] );
InstallTrueMethod( IsAbCategory, IsZGradedCategory );

#! @Description
#! A graded category with a square-zero differential of degree one
#! satisfying the signed Leibniz rule.
#! @Arguments C
DeclareProperty( "IsDgCategory", IsCapCategory );
# The ordinary opposite lacks the Koszul sign on composition.
AddCategoricalProperty( [ "IsDgCategory", fail ] );
InstallTrueMethod( IsZGradedCategory, IsDgCategory );

CAP_INTERNAL_CONSTRUCTIVE_CATEGORIES_RECORD.IsZGradedCategory := Concatenation(
    ListOfDefiningOperations( "IsAbCategory" ),
    [ "DegreeHullOfMorphism", "HomogeneousComponentOfMorphism" ] );
CAP_INTERNAL_CONSTRUCTIVE_CATEGORIES_RECORD.IsDgCategory := Concatenation(
    ListOfDefiningOperations( "IsZGradedCategory" ), [ "DifferentialOfMorphism" ] );

#! @Section Operations on morphisms

#! @Description
#! Return a sorted finite set containing the support. Canceled degrees may remain.
#! @Arguments f
DeclareAttribute( "DegreeHullOfMorphism", IsCapCategoryMorphism );

#! @Description
#! Return the projection in degree n, with the same endpoints as f.
#! @Arguments f, n
DeclareOperation( "HomogeneousComponentOfMorphism", [ IsCapCategoryMorphism, IsInt ] );

#! @Description
#! Return the sorted list of degrees with nonzero projections.
#! @Arguments f
DeclareAttribute( "NonZeroDegreesOfMorphism", IsCapCategoryMorphism );

#! @Description
#! Test whether the support has at most one element, including the empty support.
#! @Arguments f
DeclareProperty( "IsHomogeneousMorphism", IsCapCategoryMorphism );

#! @Description
#! Return the unique degree of a nonzero homogeneous morphism and fail otherwise.
#! @Arguments f
DeclareAttribute( "DegreeOfHomogeneousMorphismOrFail", IsCapCategoryMorphism );

#! @Description
#! Negate the odd projections and preserve the even projections.
#! @Arguments f
DeclareAttribute( "GradingInvolution", IsCapCategoryMorphism );

#! @Description
#! Apply the differential of the Hom complex to the total arrow f.
#! @Arguments f
DeclareAttribute( "DifferentialOfMorphism", IsCapCategoryMorphism );

#! @Description
#! Test whether the differential vanishes in every degree.
#! @Arguments f
DeclareProperty( "IsClosedDgMorphism", IsCapCategoryMorphism );
