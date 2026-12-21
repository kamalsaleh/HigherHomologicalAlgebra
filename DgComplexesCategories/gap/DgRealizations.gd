# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Faithful DG realizations
#! @Section Comparison operations

DeclareAttribute( "DgPresentationData", IsGeneratedDgSubcategory );
DeclareAttribute( "DgPresentationPaths", IsGeneratedDgSubcategory );
DeclareAttribute( "DgPathModel", IsGeneratedDgSubcategory );

#! @Description
#! Return the evaluation cochain map from the presented Hom complex to the
#! generated Hom complex. Requires a finite path quotient.
#! @Arguments X, Y
#! @Returns a cochain morphism
DeclareOperationWithCache( "DgRealizationOnHom", [ IsGeneratedDgObject, IsGeneratedDgObject ] );

#! @Description
#! Check evaluation in every degree at every ordered pair of vertices.
#! @Arguments S
#! @Returns a boolean
DeclareProperty( "IsFaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Realize the same presentation using path bounds and full
#! component overlaps. Return S itself if it is already faithful.
#! @Arguments S
#! @Returns a generated DG subcategory
DeclareAttribute( "FaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Construct and verify a faithful realization directly from vertex names,
#! arrows with names, endpoints and degrees, and structured relations.
#! Cycles are allowed when the quotient has a computable finite normal basis.
#! @Arguments names, arrows, relations
#! @Returns a generated DG subcategory
DeclareOperation( "FaithfulDgRealizationFromGeneratorsAndRelations", [ IsList, IsList, IsList ] );

#! @Description
#! Return fail when the completed path quotient has no finite normal basis.
#! This operation provides no termination guarantee for Groebner completion.
#! @Arguments names, arrows, relations
#! @Returns a generated DG subcategory or fail
DeclareOperation( "FaithfulDgRealizationFromGeneratorsAndRelationsOrFail", [ IsList, IsList, IsList ] );
