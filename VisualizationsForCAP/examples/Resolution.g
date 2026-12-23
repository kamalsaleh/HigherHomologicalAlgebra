# SPDX-License-Identifier: GPL-2.0-or-later
#! @Chunk VisualizeResolution
#! @Example
LoadPackage( "FunctorCategories", false );;
k := HomalgFieldOfRationals( );;
D := k[PathCategory( FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" ) )];;
A := AlgebroidFromDataTables( D / [ PreCompose( D, D.a, D.b ) ] );;
IsAdmissibleAlgebroid( A );
#! true
C := PreSheaves( A );;
S := SimpleObjects( C );;
dimvec := M -> List( SetOfObjects( A ), x -> RankOfObject( M( x ) ) );;
LoadPackage( "VisualizationsForCAP" );;
L := LazyCategory( C : optimize := 0 );;
M := S[3] / L;;
p0 := EpimorphismFromProjectiveCoverObject( M );;
i1 := KernelEmbedding( p0 );;
p1 := EpimorphismFromProjectiveCoverObject( Source( i1 ) );;
d1 := PreCompose( p1, i1 );;
i2 := KernelEmbedding( p1 );;
p2 := EpimorphismFromProjectiveCoverObject( Source( i2 ) );;
d2 := PreCompose( p2, i2 );;
SetLabel( Source( i1 ), "Ω¹" ); SetLabel( Source( i2 ), "Ω²" );
SetLabel( i1, "ι₁" ); SetLabel( i2, "ι₂" );
SetLabel( p1, "p₁" ); SetLabel( p2, "p₂" );
SetLabel( M, "S₃" );
SetLabel( Source( p0 ), "P₃" ); SetLabel( Source( p1 ), "P₂" ); SetLabel( Source( p2 ), "P₁" );
SetLabel( p0, "ε" ); SetLabel( d1, "d₁" ); SetLabel( d2, "d₂" );
resolutionDetail := function( x )
    if IsCapCategoryObject( x ) then return String( dimvec( x ) ); fi;
    return Concatenation( String( dimvec( Source( x ) ) ), " → ", String( dimvec( Range( x ) ) ) );
end;;
vertexMatrices := function( x, n )
    local frames, u, mat;
    if not IsCapCategoryMorphism( x ) then return fail; fi;
    frames := [ ];
    for u in SetOfObjects( A ) do
        mat := VFC_MatrixData( EvaluatedCell( x )( u ) );
        Add( frames, rec( title := Concatenation( "Component at vertex ", String( Length( frames ) + 1 ) ),
            matrix := mat, changed := 0 ) );
    od;
    return rec( kind := "matrix", frames := frames, check := "Presheaf components in vertex order u, v, w." );
end;;
resolution := VisualizationOfComputation( [ p0, d1, d2 ] :
    visibility := "persistent_outputs", details := resolutionDetail, expand := vertexMatrices );;
Assert( 0, ForAll( [ p0, p1, p2 ], p -> IsProjective( Source( EvaluatedCell( p ) ) ) ) );
Assert( 0, IsZeroForObjects( KernelObject( EvaluatedCell( d2 ) ) ) );
Assert( 0, IsEpimorphism( EvaluatedCell( p0 ) ) );
Assert( 0, ForAll( [ [ d2, d1 ], [ d1, p0 ] ], pair ->
    IsZeroForMorphisms( PreCompose( List( pair, EvaluatedCell ) ) ) and
    IsZeroForObjects( HomologyObject( EvaluatedCell( pair[1] ), EvaluatedCell( pair[2] ) ) ) ) );
resolution.layout := "chain";;
resolution.title := "Projective resolution of S₃";;
resolution.check := "Presheaves on 1 → 2 → 3 with ab = 0. CAP checked projectivity and exactness.";;
# Check the actual declaration overloads used by this resolution.
Assert( 0, ForAll( resolution.nodes, n -> n.op = "Input" or n.explanation.origin = "AutoDoc" ) );
Assert( 0, ForAll( Filtered( resolution.nodes, n -> n.op = "PreCompose" ),
    n -> n.explanation.doc.params = [ "alpha", "beta" ] ) );
ExportVisualizationToHTML( resolution, "Resolution.html" );
#! @EndExample
