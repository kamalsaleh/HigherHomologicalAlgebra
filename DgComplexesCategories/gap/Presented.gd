# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Faithful DG realizations
#! @Section Intrinsic path categories
DeclareCategory( "IsPresentedDgCategory", IsWrapperCapCategory );
DeclareAttribute( "DgPathModel", IsPresentedDgCategory );
DeclareAttribute( "DgPresentationData", IsPresentedDgCategory );

#! @Description
#! Construct the rational DG quotient on arrows and formal differentials.
#! Use the same input as FaithfulDgRealizationFromGeneratorsAndRelations.
#! Return fail if FpLinearCategories cannot supply a finite normal path basis.
#! @Arguments names, arrows, relations
DeclareOperation( "PresentedDgCategoryOrFail", [ IsList, IsList, IsList ] );

#! @Description
#! Construct the finite path model, raising an error on failure.
#! @Arguments names, arrows, relations
DeclareOperation( "PresentedDgCategory", [ IsList, IsList, IsList ] );

#! @Description
#! Look up a vertex or the residue class of an arrow by name.
#! @Arguments P, name
DeclareOperation( "DgGenerator", [ IsPresentedDgCategory, IsString ] );

#! @Description
#! Evaluate paths in the total category of the faithful generated realization.
#! @Arguments P
#! @Returns a DG functor
DeclareAttribute( "DgRealizationFunctor", IsPresentedDgCategory );

#! @Description
#! Recover normal path coordinates by inverting evaluation on each external Hom.
#! @Arguments P
#! @Returns a DG functor
DeclareAttribute( "InverseDgRealizationFunctor", IsPresentedDgCategory );
