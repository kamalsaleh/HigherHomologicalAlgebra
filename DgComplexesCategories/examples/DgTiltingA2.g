# SPDX-License-Identifier: GPL-2.0-or-later

#! @BeginChunk DgTiltingA2
#! Form $T=X\oplus Y$ from the two complexes above and write
#! $E=\mathrm{End}_{dg}(T)$. By the comparison with shifted maps in
#! Section <Ref Sect="Chapter_Cycles_and_homotopy_classes_Section_Computing_the_natural_isomorphism"/>,
#! $H^n(E)$ measures maps from $T$ to $T[n]$ up to homotopy.
#! To test rigidity we therefore need the cohomology of just one
#! complex, not a separate computation for every shift. We repeat
#! the presentation so this computation can be run on its own.
#! @BeginExample
LoadPackage( "DgComplexesCategories", false );;
objects := [ [ "Xb", [ -1, 0 ], "X" ] ];;
dg := DgCochainComplexCategoryFromGeneratorsAndRelations( objects, [], [] );;
Ya := DgCochainComplex( dg, [ UniversalMorphismIntoZeroObject( Xb[-1] ) ], -1 );;
T := AsDgCochainComplex( DirectSum( List( [ Xb, Ya ], AsCochainComplex ) ) );;
alg := DgEndomorphismAlgebra( T );;
H := DgAlgebraComplex( alg );;
degrees := [ LowerBoundOfDgComplex( H ) .. UpperBoundOfDgComplex( H ) ];;
degrees;
#! [ -1 .. 1 ]
List( degrees, n -> RankOfObject( H[n] ) );
#! [ 0, 5, 2 ]
#! @EndExample
#! Where do the five parameters in degree zero come from?
#! An endomorphism acts by a matrix $M$ on the two copies of $A$
#! and by a scalar $c$ on $B$. In our left-to-right convention the
#! rows of $M$ index the source summands. Write $d$ for the column
#! with entries $x$ and $0$. Subtract the two paths around the square.
#! <Alt Not="HTML noMathJax Text">
#! <Display><![CDATA[
#! \begin{array}{ccc}
#! A\oplus A & \stackrel{d}{\longrightarrow} & B\\
#! {\scriptstyle M}\big\downarrow && \big\downarrow{\scriptstyle c}\\
#! A\oplus A & \stackrel{d}{\longrightarrow} & B
#! \end{array}
#! \qquad
#! D^0(M,c)=dc-Md
#! =\begin{pmatrix}(c-M_{11})x\\-M_{21}x\end{pmatrix}.
#! ]]></Display>
#! </Alt>
#! <Alt Only="HTML noMathJax Text">The differential of T acts by x on the first copy of A and zero on the second. The two components of D(M,c) are (c-M11)x and -M21 x.</Alt>
#! Both entries vary independently, so $D^0$ is onto. There is no
#! nonzero map of degree $-1$ because there is no nonzero map $B\to A$.
#! @BeginExample
RankOfObject( ImageObject( H^0 ) );
#! 2
C := AsCochainComplex( H );;
List( degrees, n -> RankOfObject( CohomologyAt( C, n ) ) );
#! [ 0, 3, 0 ]
ForAll( degrees, n -> IsIsomorphism( DgHomCohomologyIsomorphism( T, T, n ) ) );
#! true
#! @EndExample
#! Thus $T$ is rigid and, by generation, tilting. The square commutes
#! exactly when $M_{21}=0$ and $c=M_{11}$. Hence a cycle is determined
#! by an upper triangular matrix. Its diagonal entries scale $X$ and
#! $Y$; its off-diagonal entry multiplies the map $f:X\to Y$.
#! The dimensions of the four Hom spaces in the homotopy category
#! show the same pattern, with sources indexing rows.
#! @BeginExample
Q := ProjectionOntoDgHomotopyCategory( dg );;
summands := List( [ Xb, Ya ], Z -> ApplyFunctor( Q, AsCochainComplex( Z ) ) );;
List( summands, V -> List( summands, W -> Length( BasisOfExternalHom( V, W ) ) ) );
#! [ [ 1, 1 ], [ 0, 1 ] ]
#! @EndExample
#! Dimensions alone do not determine multiplication. Use the inverse
#! comparison to express each homotopy class in $H^0(E)$ coordinates.
#! The product $\mu_{0,0}$ on cohomology must agree with composition
#! on all nine pairs of basis elements, and the identities must match.
#! @BeginExample
Kobj := ApplyFunctor( Q, AsCochainComplex( T ) );;
basis := BasisOfExternalHom( Kobj, Kobj );;
Length( basis );
#! 3
alpha := DgHomCohomologyIsomorphism( T, T, 0 );;
coords := f -> PreCompose( HomStructure( f ), InverseForMorphisms( alpha ) );;
mu := DgCohomologyCompositionMorphism( T, T, T, 0, 0 );;
tensor := TensorProductOnMorphisms;;
ForAll( basis, f -> ForAll( basis, g ->
    PreCompose( tensor( coords(f), coords(g) ), mu ) = coords( PreCompose( f, g ) ) ) );
#! true
DgHomCohomologyClass( IdentityMorphism( T ) ) = coords( IdentityMorphism( Kobj ) );
#! true
#! @EndExample
#! We can do more than identify the cohomology algebra. Since
#! $E^{-1}=0$, there are no degree-zero boundaries. Each class
#! therefore has a unique cycle representative. Invert the quotient
#! map $q$ and follow it by the inclusion of cycles to obtain $i$:
#! <Alt Not="HTML noMathJax Text">
#! <Display><![CDATA[
#! H^0(E)\xrightarrow{q^{-1}} Z^0(E)\hookrightarrow E^0.
#! ]]></Display>
#! </Alt>
#! <Alt Only="HTML noMathJax Text">The map i takes each degree-zero class to its unique cycle in E.</Alt>
#! @BeginExample
IsZeroForObjects( CoboundariesAt( C, 0 ) );
#! true
cycles := CocyclesEmbeddingAt( C, 0 );;
rel := KernelLiftWithGivenKernelObject( C^0,
         CoboundariesEmbeddingAt( C, 0 ), CocyclesAt( C, 0 ) );;
quot := CokernelProjectionWithGivenCokernelObject( rel, CohomologyAt( C, 0 ) );;
inc := PreCompose( InverseForMorphisms( quot ), cycles );;
IsZeroForMorphisms( PreCompose( inc, H^0 ) );
#! true
#! @EndExample
#! Does this inclusion respect the algebra structure? Multiplying
#! classes and then taking their representatives must give the same
#! result as multiplying the representatives in $E$. Write $\mu$
#! for the product on classes and $m$ for multiplication in $E$.
#! <Alt Not="HTML noMathJax Text">
#! <Display><![CDATA[
#! \begin{array}{ccc}
#! H^0(E)\otimes H^0(E)&\stackrel{\mu}{\longrightarrow}&H^0(E)\\
#! {\scriptstyle i\otimes i}\big\downarrow&&\big\downarrow{\scriptstyle i}\\
#! E^0\otimes E^0&\stackrel{m}{\longrightarrow}&E^0
#! \end{array}
#! ]]></Display>
#! </Alt>
#! <Alt Only="HTML noMathJax Text">Applying i after the product on classes agrees with applying i to both factors before multiplying in E.</Alt>
#! We also check
#! that the unit is closed and is the representative of $[1_T]$.
#! @BeginExample
PreCompose( mu, inc ) =
    PreCompose( tensor( inc, inc ), DgAlgebraMultiplication( alg, 0, 0 ) );
#! true
one := DgAlgebraUnit( alg );;
IsZeroForMorphisms( PreCompose( one, H^0 ) );
#! true
PreCompose( DgHomCohomologyClass( IdentityMorphism( T ) ), inc ) = one;
#! true
#! @EndExample
#! Place the upper triangular algebra in degree zero with zero
#! differential. The map $i$ induces the identity on $H^0$ and both
#! sides have zero cohomology in all other degrees. Thus it is a
#! unital DG algebra quasi-isomorphism. This is what formality gives
#! us here: we can compute products of classes by ordinary matrix
#! multiplication even though the original DG differential is nonzero.
#! @EndChunk
