# VisualizationsForCAP

VisualizationsForCAP turns a CAP computation into an interactive HTML diagram.

## Try it without GAP

1. Open [Pushout-3D.html](gallery/Pushout-3D.html) on GitHub, choose **Download raw file** and open the downloaded file in your browser.
2. Press **Play** to watch the construction or select **Result** to see the finished diagram.
3. Click P to inspect the quotient projection. Click j₁ to see the matrix of the first induced map. Choose **Enlarge value** for a larger view or expand **LaTeX source** to copy the formula. The diagram stays in place.
4. Choose **Open matrices** to replay the matrix calculation. **Return** takes you back to the same step. **Go to step** moves playback to the construction of the selected value.
5. Rotate the diagram by dragging it. **Math labels** keeps formulas facing you. Choose **Export tikz-cd** at any diagram step to copy its LaTeX or download a snippet.

Each [HTML gallery file](gallery/) runs offline. You only need GAP to generate or change a computation.

## What do I supply?

| Your goal | You supply | What happens automatically |
| --- | --- | --- |
| Run a supplied example | Choose one example file and run it in GAP. | The example creates the category and inputs, calls CAP and writes the HTML file. |
| Visualize your own construction | Create inputs in a lazy category, call the CAP operations and pass the outputs you want to display to `VisualizationOfComputation`. Choose a filename for `ExportVisualizationToHTML`. | The package follows the recorded operations, identifies dependencies and generates the steps. The player places the vertices and arrows and fades temporary cells after their last use by default. |
| Typeset a construction | Choose the outputs as usual. | The player builds formulas from the recorded operations and arguments. |
| Label a diagram | Optionally call `SetLabel` before building the graph. Use names such as P₁, Ω² or X⁻¹. | The player typesets labels in 2D and 3D. No TeX input is required. |
| Export a diagram | Select a step in Diagram view and choose **Export tikz-cd**. | The player converts the visible vertices and arrows to a flat grid. |
| Inspect typeset values | Pass `latex := true` to the graph constructor. The gallery examples already do this. | GAP evaluates the cells and calls the existing `LaTeXOutput` methods. No TeX installation or network connection is needed. |
| Inspect matrix values | For rational matrices, use the `details` and `expand` options in the [pushout example](#create-your-own-diagram). For presheaf resolutions, supply the vertices in the desired order. | GAP evaluates the requested values and embeds the matrices in the HTML. Clicking a cell reads the saved data. |
| Rotate a triangle or construct an octahedron | Supply a standard exact triangle or two composable maps in a supported triangulated category. | CAP computes the rotation or the four triangles. The player tracks shared vertices and maps. |
| Compute a resolution, Hom or Ext | Choose M and the highest projective degree. Supply N for Hom and a degree n for Ext. Request through n + 1 unless the resolution ends earlier. | CAP builds the resolution, stops at a zero syzygy, computes the requested Hom maps and forms the quotient of cycles by boundaries for Ext. |

You do not need to write animation steps or assign coordinates. Labels, custom explanations and timings are optional. For VisualizationOfComputation, the graph reflects operations recorded by the lazy category. To show additional outputs such as both pushout injections, request them explicitly. To change the mathematical inputs, rerun GAP and reopen the new export.

## Installation

Use the `visualizations-for-cap` branch of both repositories.

- [HigherHomologicalAlgebra-DEV](https://github.com/kamalsaleh/HigherHomologicalAlgebra-DEV/tree/visualizations-for-cap/VisualizationsForCAP) provides VisualizationsForCAP.
- [CategoricalTowers-dev](https://github.com/kamalsaleh/CategoricalTowers-dev/tree/visualizations-for-cap/LazyCategories) provides LazyCategories `2026.12-06` or later with the `operation_basis` option used to expand pushouts.

Make both package directories available on GAP's package search path and
restart GAP. If you have multiple copies of LazyCategories installed, check
which copy GAP loads with `DirectoriesPackageLibrary( "LazyCategories", "gap" )`.

## Regenerate an example

Load VisualizationsForCAP and run **one** of the `ReadPackage` lines below.
The matrix examples use LinearAlgebraForCAP. The snake lemma also uses
GeneralizedMorphismsForCAP. The resolution and Ext examples use FunctorCategories.
The example files write to the current directory and replace files of the same name.

```gap
LoadPackage( "VisualizationsForCAP" );
ReadPackage( "VisualizationsForCAP", "examples/Pushout.g" );
ReadPackage( "VisualizationsForCAP", "examples/Kernel.g" );
ReadPackage( "VisualizationsForCAP", "examples/Snake.g" );
# These two examples use HomotopyCategories.
ReadPackage( "VisualizationsForCAP", "examples/Triangle.g" );
ReadPackage( "VisualizationsForCAP", "examples/Octahedron.g" );
# The remaining examples also require FunctorCategories.
ReadPackage( "VisualizationsForCAP", "examples/Resolution.g" );
ReadPackage( "VisualizationsForCAP", "examples/PeriodicResolution.g" );
ReadPackage( "VisualizationsForCAP", "examples/Ext2.g" );
ReadPackage( "VisualizationsForCAP", "examples/Ext.g" );
# Also requires ComplexesCategories.
ReadPackage( "VisualizationsForCAP", "examples/ComplexResolution.g" );
```

Open any export locally and select **Result** in the step list. Click the
labels below to inspect values without moving the playhead.

| Export | What to inspect |
| --- | --- |
| [Kernel-3D.html](gallery/Kernel-3D.html) | Compare the rows of ι with the kernel of a. |
| [Pushout-3D.html](gallery/Pushout-3D.html) | Select P for the quotient projection, then j₁ or j₂ for the induced map. |
| [Snake.html](gallery/Snake.html) | Inspect δ and open its generalized path. |
| [Resolution.html](gallery/Resolution.html) | Compare d₁ at u, v and w with its induced map δ⁰. |
| [PeriodicResolution.html](gallery/PeriodicResolution.html) | Compare the repeated projectives and inspect d₆ and δ⁵. |
| [Ext2.html](gallery/Ext2.html) | Compare Z² and B², then inspect the projection π of rank 2. |
| [Ext.html](gallery/Ext.html) | Inspect the rank-one quotient of the cycles by the boundaries in degree 3. |
| [ComplexResolution.html](gallery/ComplexResolution.html) | Compare the three rows, then inspect q⁻¹ and δ⁰. |
| [Triangle.html](gallery/Triangle.html) | Select **Cone of f**, then **Rotation**. Inspect the sign of −Σf. |
| [Octahedron.html](gallery/Octahedron.html) | Select **Fourth triangle**, then **All four triangles**. Expand C₃ to see the composite in its differential. |

**Open matrices** shows the full replay. For compositions and sums the
inspector previews the result while the replay begins with both operands.
For cokernels the preview shows the projection and the replay begins with
the defining map.

Tests used CAP_project `66350643d16cc45df91741eae2f286bcc6c4aca5` and LinearAlgebraForCAP. The tests run in a fresh GAP
process with `gap -q VisualizationsForCAP/tst/testall.g` from the mono-repo root.

## Create your own diagram

Run this complete example in GAP and open `demo.html` in your browser.

```gap
LoadPackage( "LinearAlgebraForCAP" );
LoadPackage( "VisualizationsForCAP" );
Q := HomalgFieldOfRationals( );;
L := LazyCategoryForVisualization( MatrixCategory( Q ) );;
f := HomalgMatrix( [ [ 1, 0 ] ], Q ) / L;;
g := HomalgMatrix( [ [ 0, 1, 1 ] ], Q ) / L;;
D := [ f, g ];;
P := Pushout( D );;
J := List( [ 1, 2 ], i -> InjectionOfCofactorOfPushout( D, i ) );;
V := VisualizationOfComputation( Concatenation( [ P ], J ) :
    latex := true, details := MatrixVisualizationDetails, expand := RationalMatrixVisualization );;
# Optional display label for the pushout object
SetLaTeXLabel( V, P, "\\mathcal{P}" );
ExportVisualizationToHTML( V, "demo.html" );
```

Requesting P alone gives the object construction. Requesting the legs too
adds the maps needed to display the resulting square. The universal morphism
requires another compatible cocone and an explicit call to CAP. Use SetLabel
before extracting the graph. The optional `details := func` callback accepts an
evaluated cell and returns a UTF-8 string. It forces evaluation, which may be
expensive. The example uses row matrices. All details are embedded in the file.

## Construction and value

Open [Ext.html](gallery/Ext.html), choose **Compute Ext³**, and step forward.
The formula below the diagram describes the current construction. For example,
the cycles are $Z^3 = \ker(\delta^3)$ and the boundaries are
$B^3 = \operatorname{im}(\delta^2)$. At **Result**, inspect π to see the
actual quotient map. Clicking a different cell leaves the playback step unchanged.

For your own lazy cell `c`, the smallest example is

```gap
V := VisualizationOfComputation( c : latex := true );;
ExportVisualizationToHTML( V, "cell.html" );
```

- **Construction** is automatic. The player uses the recorded arguments,
  the current labels and standard notation for common operations. Other
  steps show the operation name or the source and target of a map. Labels
  are ordinary text. No custom TeX is required.
- **Evaluated value** is optional because evaluating all cells can be expensive.
  With `latex := true`, GAP calls `LaTeXOutput` on each evaluated object and
  requests `OnlyDatum := true` for morphisms. The same option works on
  `VisualizationOfProjectiveResolution` and `GeneralizedPathVisualization`.
  For a reversed generalized factor the inspector identifies the original
  forward map. Omit the option for a construction without these extra values.
- **Fallback** keeps the existing details and matrix replay. Cells without an
  applicable method omit the LaTeX value. Unsupported TeX remains available
  as source. If an installed GAP method itself raises an error, rerun without
  `latex := true` to skip it.

Each export embeds [KaTeX 0.16.47](https://github.com/KaTeX/KaTeX/tree/v0.16.47)
with its [MIT license](web/KaTeX-LICENSE). The bundled module uses a browser
wrapper and renders native MathML. Use a recent browser with MathML support.
The renderer adds about 260 KB to each standalone file.

## Export the current diagram to LaTeX

Select **Diagram**, pause at a step and choose **Export tikz-cd**. Copy
the snippet or choose **Download .tex**. Save the snippet as
`diagram.tex` alongside a document like this one.

```latex
\documentclass{article}
\usepackage{amsmath,amssymb,tikz-cd}
\begin{document}
\noindent\input{diagram.tex}
\end{document}
```

The [gallery](gallery/) includes a .tex snippet for each final diagram.
The current step and visibility policy determine which cells appear.
Export uses the flat layout before camera rotation, zoom and pan. Adjust
spacing or bends for crowded diagrams. Matrix replays and dependency
views have no diagram export. Nested diagrams do.

For a custom mathematical diagram label, call `SetLaTeXLabel` after
building the graph and before exporting it. Pass a lazy cell or a node ID
and a short formula without dollar signs. In GAP strings double each
backslash. The step list and plain mode keep the original short name.
Simple expressions such as `\\mathcal{X}^{-1}` are exported directly.
For unsupported commands the snippet uses the ordinary name instead.

Select a cell before exporting to include its available `LaTeXOutput`
as a comment. Review the source before using it as a formula. Labels
outside the supported notation get a stable cell identifier in TeX.
The browser uses literal text for unsupported labels. Uncheck **Math
labels** to use plain labels throughout the scene.

## Rotate a triangle and compare three cones

The [triangle example](examples/Triangle.g) puts the vertices of the quiver
u → v → w in degree zero in the homotopy category of cochain complexes
over the additive closure of the path category linearized over the rationals.
There is no relation killing the path of length two.

Supply a map f and a second map g starting at the target of f. For rotation
alone you only need f. With HomotopyCategories and VisualizationsForCAP loaded,
use the following calls in the example category.

```gap
t := StandardExactTriangle( f );;
tr := VisualizationOfExactTriangle( t : latex := true, coneComponents := true );;
ExportVisualizationToHTML( tr, "Triangle.html" );
oct := VisualizationOfOctahedron( f, g : latex := true, coneComponents := true );;
ExportVisualizationToHTML( oct, "Octahedron.html" );
```

CAP computes the rotation with witnesses. Follow the maps Y → C₁ → ΣX
as they move into the first two positions. The last map is −Σf.
For the [octahedron](examples/Octahedron.g), CAP forms h via
`PreCompose( f, g )` and constructs the standard triangles of f, g and h.
`ExactTriangleByOctahedralAxiom` supplies the fourth triangle
C₁ → C₃ → C₂ → ΣC₁. Choose **All four triangles** to see all twelve maps.

**Follow triangles** focuses on one triangle during playback. Click a cone
and choose **Expand construction** to inspect its terms and differentials.
**Return** restores your previous step. Use `coneComponents := true` only
for bounded cochain representatives in this homotopy category. Omit it for
other categories. These views use the entries of CAP's triangles directly,
so they show the mathematical construction without recording every internal
operation in a lazy category.

## Resolve a complex over a bound quiver

Open [ComplexResolution.html](gallery/ComplexResolution.html) and select
**Resolution**, then **Apply Hom(−, N)**. Drag to separate the planes or
turn off 3D to read the commutative square.

1. The bottom row is the two-term complex $X^{-1}\to X^0$ of presheaves
   on $u\to v\to w$ with $ab=0$. Its differential includes the kernel of
   the projective cover of $S_3$ into the cover.
2. The middle row is a bounded projective replacement $P$ with a
   quasi-isomorphism $q:P\to X$. The vertical arrows are its components.
3. The top row is $C^i=\operatorname{Hom}(P^{-i},N)$ for the sum $N$ of
   the three projective covers. Both induced maps are nonzero and their
   composite vanishes. No vertical maps to the Hom row are implied.

For your own example supply a bounded cochain complex `CX`, a target
object `N` and the vertices of the underlying algebroid `A`.

```gap
nu := QuasiIsomorphismFromProjectiveResolution( CX, true );;
g := VisualizationOfResolvedCochainComplex( nu, N :
    vertices := SetOfObjects( A ), latex := true );;
ExportVisualizationToHTML( g, "ComplexResolution.html" );
```

Use the `true` option only when you know the projective resolution terminates.
The example has finite global dimension. The renderer expects both upper
bounds to be zero and the lower bound of P to be at most that of X.
It displays components of the supplied replacement and computes Hom
degree by degree with CAP. It does not trace the internal algorithm of
ComplexesCategories. This is a projective replacement up to quasi-isomorphism,
not a resolution by projective objects in the abelian category of complexes.

## Architecture and limits

* `LazyCategory` accepts an optional `operation_basis` filter when
  `optimize := 0`. This avoids overrides that otherwise hide derived operations.
  LazyCategoryForVisualization chooses an additive basis with kernels and
  cokernels. Unsupported operations may be unavailable. Plain LazyCategory
  also works if a coarser explanation is desired. CAP chooses the derivations.
  This is a dependency explanation, not a profiler or a reconstruction of
  backend code. Different bases can produce different representatives.
* The graph builder uses GenesisOfCellOperation, GenesisOfCellArguments, Source and Range.
  The graph stores one-based IDs, ordered arguments including multiplicity,
  endpoint IDs, dependency sets and output IDs. Cells must be in one lazy
  category. Supported arguments are cells, lists, strings, rationals and
  the category itself. Inputs retain GAP identity. Equal constructions share
  a node with the first nonempty label. A label never determines equality.
  Two roles for the same object may therefore share one vertex.
* The exporter embeds the versioned graph as JSON. The browser builds the timeline from
  dependency order. Compact mode groups inputs and skips auxiliary identity
  steps. All cells mode exposes individual inputs and intermediate maps.
  The dependency view is local to the selected cell. Timing edits are stored
  by cell ID in a newly downloaded copy. The layout uses small-diagram
  heuristics. Dense graphs, loops and long labels can overlap. Layout and
  drawing are separate from the graph. The renderer uses SVG for both orthogonal 2D and perspective 3D views.
* The renderer uses operation-level rules for sums, structural maps, composition,
  addition, negation, kernels and cokernels. Other operations fall back to
  their name and arguments. There is no pushout timeline or pushout renderer.
  A one-summand direct sum is retained when CAP constructs one.

The package is a development snapshot. The automated test file checks the
matrix examples and an unmodified lazy constructor. Other categories and
the full mono-repository test suite have not been validated.

## Interactive player

Use **3D** to switch between flat coordinates and perspective projection.
Drag to orbit, use Shift and drag to pan, and use the mouse wheel or +/−
to zoom. Reset restores the camera. The depth coordinate in diagram mode
reflects dependency levels among the displayed objects. In **Dependency
layers**, columns represent two preceding generations and the chosen cell.
Edges in that view describe dependencies, including endpoints. They need
not be morphisms in the category. Choose **Diagram** for categorical arrows.
The inputs and result frames always show the diagram.

The browser interpolates retained IDs in world coordinates, fades entering
and leaving cells and recomputes routes and label positions. Motion defaults
to the operating system's preference. New steps interrupt ongoing transitions.
Dense projections can still have crossings and overlapping labels. Switch
to 2D or rotate to disambiguate. Choose Current dependencies for a local view.
Step durations are preserved by Save timed HTML. Camera and playback
position are transient. Rendering is offline SVG with a perspective camera.
No WebGL library is required.

### Defining GAP rules

Pass a record keyed by exact GenesisOfCellOperation names. Each function
receives a copy of the node after structural sharing and optional evaluation.
An empty record preserves defaults. A callback can return any subset of
title, label, note, seconds (integer 1–120) and depth (integer −200 to 200).
The depth field sets the world coordinate for object vertices in Diagram
view and cell vertices in Dependency layers. Rule metadata is per export.
User labels and notes are treated as text. Rules never change CAP operations.

```gap
rules := rec(
    CokernelObject := n -> rec(
        title := "Quotient", seconds := 5, depth := 130,
        note := "Divide the target by the image." )
);;
V := VisualizationOfComputation( Concatenation( [ P ], J ) : rules := rules );;
ExportVisualizationToHTML( V, "custom.html" );
```

### Snake lemma

Run the Snake.g example in a fresh GAP process with GeneralizedMorphismsForCAP
installed. It reads LazyCategories/examples/SnakeInAbelianPrimitive.g, which
sets the generalized morphism convention to cospans and enables evaluation
logging. The displayed chain is j, δ, k, with δ the honest representative
of the generalized composite. The final two roots are the homology objects
at the source and target of δ. Their vanishing verifies exactness at these
two positions for this example. The lazy graph records the underlying
constructions retained in the honest representative. The generalized
pseudo-inverses are not separate lazy vertices. This example keeps the
original primitive basis, so pushouts may be single operations.

## Nested computations

In Snake.html choose **Pushout · 23**, then **Quotient matrix · 22**.
The buttons are generated from cells carrying expansions. The first span
is replayed through a direct sum and cokernel. Press Play to see elimination
steps, the actual CAP projection and the zero composite. Return or Escape
restores the parent step, detail mode, view and camera. Each branch has
its own timings. A cell marked ↘ opens through the button above the scene.
Click a vertex or arrow to pause and inspect its value in the sidebar.
The visible diagram, camera, timing controls and playback position stay
on the current step. Select a dependency to inspect it in the same panel.
**Go to step** explicitly seeks to the selected cell. **Open matrices**
enters a child view and **Return** restores the original step and selection.
Escape closes the inspector first, then leaves a child view.

The generalized path shortcut opens the signed factorization supplied by
the example. Dashed arrows denote pseudo-inverses of generalized morphisms.
Their matrix children show the original maps in their forward direction.
The signs and names are explicit data. They cannot in general be recovered
from the honest representative. GAP recomputes the signed composite with
PseudoInverse, PreCompose and HonestRepresentative and checks its value.

### Expansion API

The optional expand callback in VisualizationOfComputation receives a lazy
cell and its node record. Return fail for leaves, a graph with kind set to
"graph", or a record of kind "matrix" carrying frames. The exporter eagerly
serializes descendants. Limit recursion explicitly and override inherited
GAP options in nested calls. IDs are local to each graph. Web navigation
keeps parent and child scopes separate even when IDs coincide.

PushoutVisualizationExpander( C, details ) is for rational MatrixCategory
examples. It uses GenesisOfCellArguments, changes the lazy operation basis,
and recomputes Pushout and its injections. UniversalMorphismFromPushout
induces a comparison, checked by both inverse identities and the leg
equations. The comparison matrix is serialized in the child graph.
RationalMatrixVisualization uses exact rational row reduction in GAP for
education. It does not instrument the backend elimination routine. For
cokernels the exporter independently checks the projection's rank, the
dimension formula and the zero composite. Matrices use row vectors.
Projection and matrix replay may differ by choices of bases. Components
and matrix frames are best suited to small examples.

### Projective resolution

With LazyCategories 2026.12-06 or later you can load FunctorCategories and
VisualizationsForCAP in either order. Both use GAP's shared `Label` attribute
setter. Use `SetLabel` to change the display label of a lazy cell, and
`GetLabel` to read it. The test suite checks both orders in separate GAP
processes when FunctorCategories is installed.

Run the example from the repository root with both packages on GAP's
package search path.

```gap
Read( "VisualizationsForCAP/examples/Resolution.g" );
```

Open Resolution.html and select **Apply Hom(−, N)**. Step forward to see
each Hom object move into the parallel plane. Click an arrow to see
its component matrices in the sidebar. **Both complexes** jumps
to the result. Drag to rotate, Shift-drag to pan and use the wheel to zoom.

The simple at w for u → v → w with ab = 0 has a length-two resolution.
For N the direct sum of the three projective covers, CAP computes Hom
spaces of ranks 1, 2 and 2. Both induced arrows are nonzero and their
composite vanishes. For a periodic example over the dual numbers, run
`Read( "VisualizationsForCAP/examples/PeriodicResolution.g" );` and open
PeriodicResolution.html.

Given an object X and a fixed object N in C, choose the largest projective
degree to compute. For example, to request degrees 0 through 10 use

```gap
L := LazyCategory( C : optimize := 0 );;
R := ProjectiveResolutionForVisualization( X / L, 10 : homTarget := N );;
g := VisualizationOfProjectiveResolution( R : latex := true );;
ExportVisualizationToHTML( g, "Hom.html" );
```

CAP supplies each short exact sequence via `ProjectiveResolutionStep`.
The next cover followed by the preceding kernel embedding gives the
differential. The computation stops early when the next syzygy vanishes.
Check `R.complete` before treating the leftmost map as injective. A bound
of zero requests only the augmentation. The category must support these
steps and zero testing. No termination bound is inferred.

`R.maps` starts with the augmentation. `R.terms` starts with P₀. Omit
`homTarget` for the resolution alone. Otherwise CAP computes `R.homTerms`
and `R.homMaps` using its homomorphism structure on objects and morphisms.
The second plane starts at C⁰ = Hom(P₀,N), omitting the augmentation.
The map δⁱ sends f to f ∘ dᵢ₊₁. These are cochains before taking cohomology.

For matrix-valued presheaves on A, pass `vertices := SetOfObjects( A )`
to `VisualizationOfProjectiveResolution` to expand each lower map at all
vertices. A custom `expand` callback takes precedence. Hom arrows expose
their underlying homalg matrices when available.

### Computing Ext on the Hom plane

Run `Read( "VisualizationsForCAP/examples/Ext.g" );` and open Ext.html.
Choose **Compute Ext³** to start with the kernel. For the simple module M
over the dual numbers and N = M ⊕ P₀, the cycles have rank 2 and the
boundaries have rank 1. The quotient has rank 1.

For another degree n, include the outgoing differential by computing
through at least degree n + 1.

```gap
R := ProjectiveResolutionForVisualization( M / L, n + 1 : homTarget := N );;
g := VisualizationOfProjectiveResolution( R : extDegree := n, latex := true );;
ExportVisualizationToHTML( g, "Ext.html" );
```

The computation uses a second lazy category in the range of the Hom
structure. KernelEmbedding gives the cycles and ImageEmbedding gives the
boundaries. KernelLift factors the boundary inclusion through the cycles.
CokernelProjection then exhibits Ext as their quotient. Select π to inspect
the actual quotient matrix when available.

At degree zero the incoming map is from the zero object. At the final
degree of a complete resolution the outgoing map goes to zero. A truncated
final degree and degrees outside the computed terms are rejected. The
example assumes a Hom structure valued in vector spaces with the usual
abelian category operations.

To check the inspector with Playwright and Chromium installed, run
`python3 VisualizationsForCAP/tst/inspection.py Kernel-3D.html Pushout-3D.html Snake.html Resolution.html PeriodicResolution.html Ext2.html Ext.html ComplexResolution.html Triangle.html Octahedron.html` after export.

## Visibility and lifetimes

In Diagram view select a policy at any point in playback. Save timed HTML
stores the choice separately for each expanded graph.

| GAP value | Player label | What remains visible |
| --- | --- | --- |
| persistent_outputs | Keep outputs | Inputs, completed outputs and auxiliaries through last use (default) |
| accumulate | Accumulate | Every displayed cell after introduction |
| last_use | Last use | Cells through their last consumer, with the result as a consumer of the outputs |
| dependencies | Current dependencies | The current cell and its immediate arguments and endpoints |

Use All cells to include identities suppressed in Compact mode. Lifetimes
are computed from the selected level of detail. A visible map always
retains its endpoints. Cells stay at full emphasis while active, become
passive while waiting, and fade on the transition after their last use.
The dedicated dependency views have their own local layouts.

For a chain of output maps use the following pattern.

```gap
V := VisualizationOfComputation( [ p0, d1, d2 ] : visibility := "persistent_outputs" );;
V.layout := "chain";;
KeepVisible( V, M );
HideAfterLastUse( V, i1 );
ExportVisualizationToHTML( V, "chain.html" );
```

The chain layout finds the terminal vertex and follows output arrows
backwards. It reserves positions for all terms and places the auxiliary
syzygies above the maps they factor. The Resolution.g example uses this
layout. Its first kernel inclusion leaves after d₁, while the first
auxiliary cover is still needed for the second kernel inclusion.

KeepVisible, HideAfterLastUse and SetVisibilityInterval accept an original
lazy cell or its one-based ID. The last override for a cell wins.
SetVisibilityInterval( V, p1, 6, 12 ) requests inclusive retention by
cell IDs, with the result numbered one past the last cell. These numbers
are independent of the displayed step numbers. Overrides never hide active
cells, immediate arguments or necessary endpoints. The GAP lookup function
retains references to the original cells while the graph is live in GAP
and is excluded from the exported JSON.

## Explanations from CAP

Select a computed cell and expand **Explanation source** below the playback
controls. Step 5 in Resolution.html illustrates a cover, step 7 an
embedding and step 8 composition. The inspector displays the original local
AutoDoc source (including TeX), formal arguments bound to cell labels,
the operation signature, endpoints and available derivation descriptions.

The exporter looks up the operation in CAP_INTERNAL_METHOD_NAME_RECORD and
the owning package in CAP_INTERNAL_METHOD_NAME_RECORDS_BY_PACKAGE. It indexes
AutoDoc blocks in top-level gap/*.gd files on first use per package. Lookup
uses the exact declaration name and number of non-category arguments.
When two declarations share those keys the first wins. Restart GAP after
editing documentation. A small grammar recognizes simple English output
phrases, unary arguments and documented binary composition. Unsupported
forms fall back to the operation applied to the actual arguments and the
underlying derivation description if available. Labels are resolved at
display time. A rules callback can override title and note independently.

DerivationOfOperation is queried separately for the lazy category and its
underlying category. The descriptions reflect the currently selected
derivations at export time. They are not a trace of backend execution.
No documentation text is evaluated as code. The player inserts explanation
text using textContent. Mathematical notation and layout still have special
cases in the renderer. Matrix frames and signed paths use their own captions.
The resolution example asserts documentation coverage on the tested CAP
revision. Other CAP releases may change their documentation or metadata.
