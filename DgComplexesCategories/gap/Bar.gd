# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter The DG bar resolution
#! @Section The normalized two-sided bar construction

DeclareAttribute( "DgBarVertexWeights", IsCapCategory );
DeclareOperationWithCache( "DgBarData", [ IsCapCategory, IsInt ] );

#! @Description
#! The subcomplex of the normalized bar bimodule with at most p
#! interior letters. Requires finite homogeneous rational bases containing
#! the vertex identities. Increase p to obtain successive filtration stages.
#! @Arguments C, p
DeclareOperationWithCache( "DgBarResolution", [ IsCapCategory, IsInt ] );

#! @Description
#! Multiply the outer arrows at length zero and vanish at positive lengths.
#! @Arguments C, p
DeclareOperationWithCache( "DgBarAugmentation", [ IsCapCategory, IsInt ] );

#! @Section Hochschild cochains
#! @Description
#! Return the cochain complex of rational rows obtained by applying
#! bimodule Hom into the diagonal to the bar stage through length p.
#! @Arguments C, p
DeclareOperationWithCache( "DgHochschildCochains", [ IsCapCategory, IsInt ] );

#! @Description
#! Ordered coordinate labels for degree n. Each triple gives the initial
#! vertex, list of interior arrows and output basis arrow.
#! @Arguments C, p, n
DeclareOperationWithCache( "DgHochschildBasisLabels", [ IsCapCategory, IsInt, IsInt ] );

#! @Description
#! Return the degree n cohomology object only when the bar length
#! is certified sufficient. Otherwise return fail.
#! @Arguments C, p, n
DeclareOperation( "DgHochschildCohomologyAtOrFail", [ IsCapCategory, IsInt, IsInt ] );

#! @Description
#! Return a basis of cocycle representatives as maps from the row unit
#! into cochain degree n, or fail without a length certificate.
#! @Arguments C, p, n
DeclareOperation( "DgHochschildRepresentativesOrFail", [ IsCapCategory, IsInt, IsInt ] );

#! @Description
#! Find a primitive of a generalized degree n cochain in the supplied
#! cochain complex K, or return fail if it is not a boundary there.
#! @Arguments K, n, f
DeclareOperation( "DgHochschildPrimitiveOrFail", [ IsCochainComplex, IsInt, IsCapCategoryMorphism ] );

#! @Section The normalized two-sided bar construction
#! @Description
#! Include stage p into stage p+1 as a closed bimodule map.
#! @Arguments C, p
DeclareOperationWithCache( "DgBarInclusion", [ IsCapCategory, IsInt ] );

#! @Description
#! At X,Y return the degree-zero section of the augmentation into stage
#! p+1 and the degree minus one homotopy from stage p to stage p+1.
#! These are pointwise maps of graded rows, without a bimodule naturality claim.
#! @Arguments X, Y, p
DeclareOperation( "DgBarContraction", [ IsCapCategoryObject, IsCapCategoryObject, IsInt ] );

#! @Section Hochschild cochains
#! @Description
#! Extend the generalized element f from the row unit into degree n of
#! the cochain complex to a degree n map from the bar stage to the diagonal.
#! @Arguments C, p, n, f
DeclareOperation( "DgHochschildBimoduleMap", [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism ] );
