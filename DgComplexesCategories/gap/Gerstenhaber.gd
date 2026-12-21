# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Hochschild products and brackets
#! @Section Operations on normalized cochains

#! @Description
#! Multiply cochains of total degrees m and n on the bar stage through
#! length p. Inputs and output are maps from the row unit. The output
#! has degree m+n.
#! @Arguments C, p, m, f, n, g
DeclareOperation( "DgHochschildCupProduct",
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ] );

#! @Description
#! Sum the signed insertions of g into f. Extend inputs by zero above
#! length p before projecting the result back to this stage.
#! @Arguments C, p, m, f, n, g
DeclareOperation( "DgHochschildInsertion",
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ] );

#! @Description
#! The shifted commutator of insertions, of degree m+n-1. The same
#! zero extension convention applies as for DgHochschildInsertion.
#! @Arguments C, p, m, f, n, g
DeclareOperation( "DgGerstenhaberBracket",
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ] );

#! @Section Operations on cohomology

#! @Description
#! Project a degree n cocycle to certified cohomology. Return fail
#! if the cochain is not closed or the length is insufficient.
#! @Arguments C, p, n, f
DeclareOperation( "DgHochschildClassOrFail", [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism ] );

#! @Description
#! Multiply two classes represented by maps from the row unit into
#! the cohomology objects. Require certified input and output degrees.
#! @Arguments C, p, m, x, n, y
DeclareOperation( "DgHochschildCupProductOnCohomologyOrFail",
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ] );

#! @Description
#! Bracket two classes in certified cohomology via lifts to cocycles.
#! Return fail if any of the three degrees lacks a length certificate.
#! @Arguments C, p, m, x, n, y
DeclareOperation( "DgGerstenhaberBracketOnCohomologyOrFail",
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ] );
