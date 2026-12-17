# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Stable categories
#! @Section Operations for lifting and colifting systems

#! @Description
#! Test membership in the distinguished class.
#! @Arguments A
DeclareProperty( "IsLiftingObject", IsCapCategoryObject );

#! @Description
#! Test membership in the distinguished class.
#! @Arguments A
DeclareProperty( "IsColiftingObject", IsCapCategoryObject );

#! @Description
#! Return the chosen approximation object of A.
#! @Arguments A
DeclareAttribute( "LiftingObject", IsCapCategoryObject );

#! @Description
#! Return the chosen approximation object of A.
#! @Arguments A
DeclareAttribute( "ColiftingObject", IsCapCategoryObject );

#! @Description
#! Return the chosen approximation of A.
#! @Arguments A
DeclareAttribute( "MorphismFromLiftingObject", IsCapCategoryObject );

#! @Description
#! Return the chosen approximation of A. Use the supplied approximation objects.
#! @Arguments A, U
DeclareOperation( "MorphismFromLiftingObjectWithGivenLiftingObject", [ IsCapCategoryObject, IsCapCategoryObject ] );

#! @Description
#! Return the chosen approximation of A.
#! @Arguments A
DeclareAttribute( "MorphismToColiftingObject", IsCapCategoryObject );

#! @Description
#! Return the chosen approximation of A. Use the supplied approximation objects.
#! @Arguments A, U
DeclareOperation( "MorphismToColiftingObjectWithGivenColiftingObject", [ IsCapCategoryObject, IsCapCategoryObject ] );

#! @Description
#! For A in the class, split its approximation.
#! @Arguments A
DeclareAttribute( "SectionOfMorphismFromLiftingObject", IsCapCategoryObject );

#! @Description
#! For A in the class, split its approximation. Use the supplied approximation objects.
#! @Arguments A, U
DeclareOperation( "SectionOfMorphismFromLiftingObjectWithGivenLiftingObject", [ IsCapCategoryObject, IsCapCategoryObject ] );

#! @Description
#! For A in the class, split its approximation.
#! @Arguments A
DeclareAttribute( "RetractionOfMorphismToColiftingObject", IsCapCategoryObject );

#! @Description
#! For A in the class, split its approximation. Use the supplied approximation objects.
#! @Arguments A, U
DeclareOperation( "RetractionOfMorphismToColiftingObjectWithGivenColiftingObject", [ IsCapCategoryObject, IsCapCategoryObject ] );

#! @Description
#! Complete the approximation square of f. The solution need not be unique.
#! @Arguments f
DeclareAttribute( "LiftingMorphism", IsCapCategoryMorphism );

#! @Description
#! Complete the approximation square of f. The solution need not be unique. Use the supplied approximation objects.
#! @Arguments U, f, V
DeclareOperation( "LiftingMorphismWithGivenLiftingObjects", [ IsCapCategoryObject, IsCapCategoryMorphism, IsCapCategoryObject ] );

#! @Description
#! Complete the approximation square of f. The solution need not be unique.
#! @Arguments f
DeclareAttribute( "ColiftingMorphism", IsCapCategoryMorphism );

#! @Description
#! Complete the approximation square of f. The solution need not be unique. Use the supplied approximation objects.
#! @Arguments U, f, V
DeclareOperation( "ColiftingMorphismWithGivenColiftingObjects", [ IsCapCategoryObject, IsCapCategoryMorphism, IsCapCategoryObject ] );

#! @Description
#! Decide whether f factors through an object of the class.
#! @Arguments f
DeclareProperty( "IsLiftableAlongMorphismFromLiftingObject", IsCapCategoryMorphism );

#! @Description
#! Decide whether f factors through an object of the class.
#! @Arguments f
DeclareProperty( "IsColiftableAlongMorphismToColiftingObject", IsCapCategoryMorphism );

#! @Description
#! For a stably zero f, return its factorization through the chosen approximation.
#! @Arguments f
DeclareAttribute( "WitnessForBeingLiftableAlongMorphismFromLiftingObject", IsCapCategoryMorphism );

#! @Description
#! For a stably zero f, return its factorization through the chosen approximation.
#! @Arguments f
DeclareAttribute( "WitnessForBeingColiftableAlongMorphismToColiftingObject", IsCapCategoryMorphism );
