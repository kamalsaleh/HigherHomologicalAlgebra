# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Graded and differential graded categories
#! @Section Constructive DG Hom structures

#! @Description
#! Read the outgoing ground differential in degree n of the Hom object H.
#! @Arguments H, n
DeclareOperation( "DgHomDifferentialAt", [ IsCapCategoryObject, IsInt ] );

#! @Description
#! Extract the ground map of degree n from a total map from the distinguished object.
#! @Arguments eta, n
DeclareOperation( "DgHomCoordinateAt", [ IsCapCategoryMorphism, IsInt ] );

#! @Description
#! Put the ground map v in degree n of a total map from the unit U to H.
#! @Arguments U, H, n, v
DeclareOperation( "DgHomCoordinateMorphism",
    [ IsCapCategoryObject, IsCapCategoryObject, IsInt, IsCapCategoryMorphism ] );

#! @Description
#! Return the degree n cohomology object of the full Hom complex.
#! @Arguments X, Y, n
DeclareOperationWithCache( "DgHomCohomologyAt", [ IsCapCategoryObject, IsCapCategoryObject, IsInt ] );

#! @Description
#! Project f to degree n and return its class as a generalized element.
#! Return fail if this component is not closed.
#! @Arguments f, n
DeclareOperation( "DgHomCohomologyClassAtOrFail", [ IsCapCategoryMorphism, IsInt ] );

#! @Description
#! Lift a generalized class to a homogeneous cycle. Return fail if the
#! generalized element does not lift along the quotient projection.
#! @Arguments X, Y, n, v
DeclareOperation( "DgRepresentativeOfCohomologyClassOrFail",
    [ IsCapCategoryObject, IsCapCategoryObject, IsInt, IsCapCategoryMorphism ] );
