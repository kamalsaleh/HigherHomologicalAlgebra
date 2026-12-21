# SPDX-License-Identifier: GPL-2.0-or-later

#! @Chapter Constructive formality
#! @Section The two canonical maps

#! @Description
#! Include the good nonpositive truncation into the underlying cochain
#! complex of the DG endomorphism algebra. The component at zero is
#! the kernel embedding of the outgoing differential.
#! @Arguments alg
#! @Returns a cochain morphism
DeclareAttribute( "DgTruncationInclusion", IsDgEndomorphismAlgebra );

#! @Description
#! Project the same truncation onto the stalk of degree-zero cohomology.
#! The only possibly nonzero component is the quotient of cycles by boundaries.
#! @Arguments alg
#! @Returns a cochain morphism
DeclareAttribute( "DgProjectionOntoH0", IsDgEndomorphismAlgebra );

#! @Description
#! Return the pair of cochain maps [ inclusion, projection ] if cohomology
#! vanishes outside degree zero. Otherwise return <C>fail</C>.
#! This tests concentration, not generation or formality in general.
#! @Arguments alg
#! @Returns a pair of quasi-isomorphisms or fail
DeclareAttribute( "DgFormalityZigzagOrFail", IsDgEndomorphismAlgebra );

#! @Section Algebra structures on the two new complexes

#! @Description
#! Restrict the unit to degree-zero cycles.
#! @Arguments alg
#! @Returns a morphism to the degree-zero term of the truncation
DeclareAttribute( "DgTruncationUnit", IsDgEndomorphismAlgebra );

#! @Description
#! Multiply in the ambient algebra and factor through cycles when the
#! output degree is zero. Positive input degrees give zero maps.
#! @Arguments alg, p, q
#! @Returns the product of the truncated terms of degrees p and q
DeclareOperationWithCache( "DgTruncationMultiplication", [ IsDgEndomorphismAlgebra, IsInt, IsInt ] );

#! @Description
#! Return the class of the identity.
#! @Arguments alg
#! @Returns the unit of degree-zero cohomology
DeclareAttribute( "DgH0Unit", IsDgEndomorphismAlgebra );

#! @Description
#! Descend the cycle product along the tensor square of the quotient
#! onto degree-zero cohomology. This tensor square must be an epimorphism.
#! @Arguments alg
#! @Returns the multiplication of degree-zero cohomology
DeclareAttribute( "DgH0Multiplication", IsDgEndomorphismAlgebra );
