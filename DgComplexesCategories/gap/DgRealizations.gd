# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Faithful DG realizations
#! @Section Comparison operations

DeclareAttribute( "DgPresentationData", IsGeneratedDgSubcategory );
DeclareAttribute( "DgPresentationPaths", IsGeneratedDgSubcategory );

#! @Description
#! Return the evaluation cochain map from the presented Hom complex to the
#! generated Hom complex. Requires an acyclic presentation.
#! @Arguments X, Y
#! @Returns a cochain morphism
DeclareOperationWithCache( "DgRealizationOnHom", [ IsGeneratedDgObject, IsGeneratedDgObject ] );

#! @Description
#! Check evaluation in every degree at every ordered pair of vertices.
#! @Arguments S
#! @Returns a boolean
DeclareProperty( "IsFaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Realize the same acyclic presentation using path bounds and full
#! component overlaps. Return S itself if it is already faithful.
#! @Arguments S
#! @Returns a generated DG subcategory
DeclareAttribute( "FaithfulDgRealization", IsGeneratedDgSubcategory );

#! @Description
#! Construct and verify a faithful realization directly from vertex names,
#! arrows with names, endpoints and degrees, and structured relations.
#! The quiver must be finite and acyclic.
#! @Arguments names, arrows, relations
#! @Returns a generated DG subcategory
DeclareOperation( "FaithfulDgRealizationFromGeneratorsAndRelations", [ IsList, IsList, IsList ] );
