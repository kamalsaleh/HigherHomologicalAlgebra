# SPDX-License-Identifier: GPL-2.0-or-later
# Run after both packages have loaded in a clean GAP process.
Assert( 0, IsIdenticalObj( SetLabel, Setter( Label ) ) );
Assert( 0, Label( RightQuiver( "q(2)[a:1->2]" ) ) = "q" );

TestLazyLabels := function( )
    local Q, L, m, cell;
    Q := HomalgFieldOfRationals( );
    L := LazyCategory( MatrixCategory( Q ) );
    m := HomalgMatrix( [ [ 1, 0 ] ], Q ) / L;
    for cell in [ Source( m ), m ] do
        SetLabel( cell, "first" );
        Assert( 0, HasLabel( cell ) and Label( cell ) = "first" );
        SetLabel( cell, "second" );
        Assert( 0, Label( cell ) = "second" and GetLabel( cell ) = "second" );
    od;
    Assert( 0, VisualizationOfComputation( m ).nodes[1].label = "second" );
end;;
TestLazyLabels( );
