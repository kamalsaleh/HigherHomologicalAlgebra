# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Examples
#! @Section A cubic algebra with and without differential

DeclareAttribute( "CubicExampleCoordinates", IsCapCategoryMorphism );

#! @Description
#! Construct the one-object graded category with endomorphism algebra
#! $\mathbb Q[x]/(x^3)$ and generator in degree one. Set the argument
#! to true to equip it with $D(x)=x^2$. The object datum is 1 and
#! morphism data are triples of rational coefficients in ascending degree.
#! @Arguments with_differential
DeclareOperation( "CubicGradedCategory", [ IsBool ] );

#! @Description
#! Supply an invertible rational matrix whose three rows are the
#! desired basis in the original coordinates. This enables external
#! bases, coordinates and tensor products, even for mixed basis vectors.
#! @Arguments with_differential, basis
DeclareOperation( "CubicGradedCategory", [ IsBool, IsList ] );
