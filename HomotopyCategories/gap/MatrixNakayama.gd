# SPDX-License-Identifier: GPL-2.0-or-later
#! @Description
#! Construct the triangle in the additive model, using transport
#! when direct Nakayama construction is unavailable. The second argument is a bounded
#! complex over the additive closure of the given algebroid.
DeclareOperation( "PerfectYonedaTriangleEndingInOrFail", [ IsCapCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "PerfectYonedaTriangleStartingInOrFail", [ IsCapCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "PerfectYonedaAuslanderReitenComponent", [ IsCapCategory, IsHomotopyCategoryObject, IsInt ] );

#! @Description
#! Nakayama and its inverse on bounded complexes of formal sums.
#! For a split directed algebroid use the finite normalized bar resolution.
#! Unsupported inputs return fail. The presheaf methods also support
#! certified finite global dimension and self-injectivity.
DeclareAttribute( "MatrixNakayamaFunctorOrFail", IsCapCategory );
DeclareAttribute( "InverseMatrixNakayamaFunctorOrFail", IsCapCategory );
#! @Description
#! Return a nonzero map from X to a simplified representative of its
#! Nakayama image, or dually from its simplified inverse image to X.
#! Return fail if the required functor or indecomposability is uncertified.
DeclareOperation( "MatrixAlmostVanishingMorphismOrFail", [ IsCapCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "InverseMatrixAlmostVanishingMorphismOrFail", [ IsCapCategory, IsHomotopyCategoryObject ] );
DeclareOperation( "MATRIX_TRIANGLE_BOUNDARY", [ IsCapCategory, IsHomotopyCategoryObject, IsBool ] );
