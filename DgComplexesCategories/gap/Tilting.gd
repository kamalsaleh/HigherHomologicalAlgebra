# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter The common DG category of a tilting complex
#! @Section Construction from complexes

DeclareCategory( "IsDgTiltingBlockCategory", IsCapCategory );
DeclareCategory( "IsDgTiltingVertex", IsCapCategoryObject );
DeclareCategory( "IsDgTiltingMap", IsCapCategoryMorphism );
DeclareAttribute( "DgTiltingIndex", IsDgTiltingVertex );
DeclareAttribute( "DgTiltingCoordinates", IsDgTiltingMap );

#! @BeginGroup
#! @Description
#! Construct the triangular DG category on projective stalks and a
#! nonempty list of bounded DG cochain complexes. Optionally supply
#! the projective objects explicitly. Otherwise use AdditiveGenerators.
#! The one-object overload accepts a single complex. Ordinary cochain
#! complexes are converted by AsDgCochainComplex. Return fail
#! if self-orthogonality fails or automatic generator discovery is
#! unavailable. Generation by the tilted objects is a separate hypothesis.
#! @Arguments T
DeclareOperation( "DgTiltingCategoryOrFail", [ IsDgCochainComplex ] );
#! @Arguments T
DeclareOperation( "DgTiltingCategoryOrFail", [ IsCochainComplex ] );
#! @Arguments summands
DeclareOperation( "DgTiltingCategoryOrFail", [ IsList ] );
#! @Arguments projectives, summands
DeclareOperation( "DgTiltingCategoryOrFail", [ IsList, IsList ] );
#! @EndGroup

#! @Description
#! Return the two full embeddings of the projective and tilted blocks,
#! in that order, into the common category C.
#! @Arguments C
DeclareAttribute( "DgTiltingEmbeddings", IsDgTiltingBlockCategory );

#! @Description
#! The strict DG functor to total complexes. It forgets the vertex tags.
#! @Arguments C
DeclareAttribute( "DgTiltingRealization", IsDgTiltingBlockCategory );

#! @Description
#! Compare the two blocks via the certified restrictions in degree n
#! through normalized bar length p.
#! @Arguments C, p, n
DeclareOperation( "DgTiltingComparisonAtOrFail", [ IsDgTiltingBlockCategory, IsInt, IsInt ] );

#! @Chapter Derived Morita comparison
#! @Section Tensor squares of triangular categories
#! @Description
#! Take the full rational DG block on the two Cartesian squares of
#! disjoint vertex lists in one triangular category. The second index
#! varies fastest. Supply the two presented diagonal squares and
#! the images of their arrows in the ambient tensor product in
#! presentation order. Return the two checked full embeddings, or
#! fail for incompatible bases or relations. Each vertex identity
#! must belong to the ambient homogeneous basis.
#! @Arguments left, right, P, Q, arrowsP, arrowsQ
DeclareOperation( "DgTriangularSquareEmbeddingsOrFail",
    [ IsList, IsList, IsPresentedDgCategory, IsPresentedDgCategory, IsList, IsList ] );
