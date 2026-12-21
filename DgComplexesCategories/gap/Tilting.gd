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
