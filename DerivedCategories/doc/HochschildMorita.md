# Why the smaller comparison gives the derived Morita map

Let A be the category of projective generators and B the endomorphism
category of the mutated collection. Write F and G for their full
embeddings in the category C on their union. Work over a field. Assume
the mutation gives a tilting module and the two cochain restrictions
from C are quasi-isomorphisms, as checked by
`HochschildComparisonForLeftTiltingMutationOrFail`.

**Claim.** For the equivalence taking the representables of B to the
tilted objects over A, the induced comparison from HH(A) to HH(B)
is the one computed through C.

## Identifying the bimodule

The cone replacing a projective has terms in degrees -1 and 0.
The code checks injectivity of the approximation after applying
Hom from every projective generator. Thus its degree -1 cohomology
vanishes. Evaluation on the projectives identifies the tilted modules
with the columns of the bimodule

$$
X(a,b)=C(Fa,Gb).
$$

Precomposition and postcomposition give the two actions. The
identification is natural in both variables. In particular the
degree-zero cross Homs represent the tilting bimodule here. No
vanishing of shifted Homs in the reverse direction is required.

## Comparing the two restriction diagrams

Form the triangular category U with disjoint copies of A and B,
cross Homs X from A to B, and zero reverse Homs. Write s and t for
restriction from U to A and B. By Keller's triangular construction
the map for X is $H(t)H(s)^{-1}$. In [Keller, Sections 4.5 and
4.6](https://webusers.imj-prg.fr/~bernhard.keller/publ/dih.pdf)
our A plays the role of his B. This convention matters because
Hochschild restriction reverses the direction of the equivalence.

The functor forgetting the copy labels need not be fully faithful.
Nevertheless every composable string in U stays in one block or
crosses once from A to B. In all three cases its **endpoint** Hom
maps isomorphically to the corresponding Hom in C. Evaluate a cochain
of C on the image string and use that inverse on its output. This
defines a map $p$ from cochains of C to cochains of U. For a normalized
cochain an input mapping to a scalar identity gives zero. This includes
the arrow between copies of a shared object. In degree zero simply
copy the value to each occurrence of the object.

Composition is preserved, and all substrings have the same endpoint
property. Hence evaluation commutes with the Hochschild differential,
cup product and brace insertions, including their signs. Equivalently
one can first use ordinary cochains and then restrict to normalized
cochains. Normalization removes the degenerate identity inputs.

Writing r and q for restriction from C to A and B gives strict
equalities $sp=r$ and $tp=q$. Both s and t are quasi-isomorphisms
by derived Morita equivalence. Since r is a quasi-isomorphism, so is p.
Cancelling its induced isomorphism gives

$$
H(q)H(r)^{-1}
= H(t)H(p)(H(s)H(p))^{-1}
= H(t)H(s)^{-1}.
$$

The identification is relative to X. Changing the equivalence by an
autoequivalence can change the map. For a general tilting complex the
cross Homs may require a dg model. This argument does not justify
discarding their higher cohomology.

## Reproducing the calculation

Run `ReadPackage( "DerivedCategories", "examples/HochschildMorita.g" );`
after loading FunctorCategories and DerivedCategories. The example
checks both triangles on cochains and compares the induced matrices
degree by degree. The larger triangular calculation serves as a check.
The smaller computation suffices whenever the hypotheses above hold.
