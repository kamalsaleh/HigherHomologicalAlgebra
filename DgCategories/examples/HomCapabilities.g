# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section The extra data needed for exactness
#! The cubic category supplies a differential but no realization
#! of its Hom complexes in a ground category. CAP can decide closedness
#! here without claiming the additional lift and basis algorithms.
#! @BeginExample
LoadPackage( "DgCategories", false );
#! true
A := CubicGradedCategory( true );;
CanCompute( A, "IsClosedDgMorphism" );
#! true
List( [ "IsExactDgMorphism", "WitnessForExactnessOfDgMorphismOrFail",
    "BasisOfExternalHom", "CoefficientsOfMorphism" ], op -> CanCompute( A, op ) );
#! [ false, false, false, false ]
#! @EndExample
