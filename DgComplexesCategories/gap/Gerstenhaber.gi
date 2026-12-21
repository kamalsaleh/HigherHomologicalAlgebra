# SPDX-License-Identifier: GPL-2.0-or-later

# Work on sparse pairs of normalized basis cochains. A label records
# the initial vertex even when its input word is empty.
BindGlobal( "_DG_HH_SUPPORT", function ( C, p, n, f )
    local labels, c;
    if Source( f ) <> CategoryOfRowsObject( _dgcomplexes_PresentationRows, 1 ) or
       Range( f ) <> DgHochschildCochains( C, p )[n] then
        Error( "expected a row element of the indicated cochain degree" );
    fi;
    labels := DgHochschildBasisLabels( C, p, n );
    c := CoefficientsOfMorphism( f );
    return List( Filtered( [1..Length( c )], i -> not IsZero( c[i] ) ),
        i -> [ c[i], labels[i] ] );
end );

BindGlobal( "_DG_HH_BINARY", function ( C, p, m, f, n, g, degree, operation )
    local left, right, labels, U, V, B, coefficients, emit, a, b;
    left := _DG_HH_SUPPORT( C, p, m, f );
    right := _DG_HH_SUPPORT( C, p, n, g );
    labels := DgHochschildBasisLabels( C, p, degree );
    U := Source( f );
    V := DgHochschildCochains( C, p )[degree];
    B := BasisOfExternalHom( U, V );
    coefficients := ListWithIdenticalEntries( Length( labels ), 0 );
    emit := function ( label, c )
        local i;
        i := Position( labels, label );
        coefficients[i] := coefficients[i] + c;
    end;
    for a in left do
        for b in right do
            operation( a[2], b[2], a[1]*b[1], emit );
        od;
    od;
    return LinearCombinationOfMorphisms( _dgcomplexes_PresentationRows, U, coefficients, B, V );
end );

InstallMethod( DgHochschildCupProduct,
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ],
  function ( C, p, m, f, n, g )
    local cup;
    cup := function ( a, b, scalar, emit )
        local r, s, word, sign, product, basis, c, i;
        r := Length( a[2] );
        s := Length( b[2] );
        if r+s > p or Range( a[3] ) <> b[1] then
            return;
        fi;
        word := Concatenation( a[2], b[2] );
        sign := (-1)^(r*n + (n-s)*_DG_BAR_DEGREE( a[2] ));
        product := PreCompose( a[3], b[3] );
        basis := BasisOfExternalHom( Source( product ), Range( product ) );
        c := CoefficientsOfMorphism( product );
        for i in [1..Length( c )] do
            if not IsZero( c[i] ) then
                emit( [ a[1], word, basis[i] ], sign*scalar*c[i] );
            fi;
        od;
    end;
    return _DG_HH_BINARY( C, p, m, f, n, g, m+n, cup );
end );

InstallMethod( DgHochschildInsertion,
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ],
  function ( C, p, m, f, n, g )
    local insert;
    insert := function ( a, b, scalar, emit )
        local r, s, i, prefix, word, sign;
        r := Length( a[2] );
        s := Length( b[2] );
        if r+s-1 > p then
            return;
        fi;
        # Only a matching input slot contributes. An identity output
        # never matches an interior letter of a normalized word.
        for i in [1..r] do
            if a[2][i] = b[3] then
                prefix := a[2]{[1..i-1]};
                word := Concatenation( prefix, b[2], a[2]{[i+1..r]} );
                sign := (-1)^((s-1)*(i-1) + (n-s)*(r-1+_DG_BAR_DEGREE( prefix )));
                emit( [ a[1], word, a[3] ], scalar*sign );
            fi;
        od;
    end;
    return _DG_HH_BINARY( C, p, m, f, n, g, m+n-1, insert );
end );

InstallMethod( DgGerstenhaberBracket,
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ],
    { C, p, m, f, n, g } -> DgHochschildInsertion( C, p, m, f, n, g )
        - (-1)^((m-1)*(n-1)) * DgHochschildInsertion( C, p, n, g, m, f ) );

InstallMethod( DgHochschildClassOrFail, [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism ],
  function ( C, p, n, f )
    local K, cycle;
    if DgHochschildCohomologyAtOrFail( C, p, n ) = fail then
        return fail;
    fi;
    K := DgHochschildCochains( C, p );
    cycle := LiftOrFail( f, CocyclesEmbeddingAt( K, n ) );
    if cycle = fail then
        return fail;
    fi;
    return PreCompose( cycle, _DG_HH_PROJECTION( K, n ) );
end );

BindGlobal( "_DG_HH_ON_CLASSES", function ( C, p, m, x, n, y, degree, operation )
    local K, lift;
    if ForAny( [ m, n, degree ], i -> DgHochschildCohomologyAtOrFail( C, p, i ) = fail ) then
        return fail;
    fi;
    K := DgHochschildCochains( C, p );
    lift := { i, z } -> PreCompose( Lift( z, _DG_HH_PROJECTION( K, i ) ), CocyclesEmbeddingAt( K, i ) );
    return DgHochschildClassOrFail( C, p, degree, operation( C, p, m, lift( m, x ), n, lift( n, y ) ) );
end );

InstallMethod( DgHochschildCupProductOnCohomologyOrFail,
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ],
    { C, p, m, x, n, y } -> _DG_HH_ON_CLASSES( C, p, m, x, n, y, m+n, DgHochschildCupProduct ) );

InstallMethod( DgGerstenhaberBracketOnCohomologyOrFail,
    [ IsCapCategory, IsInt, IsInt, IsCapCategoryMorphism, IsInt, IsCapCategoryMorphism ],
    { C, p, m, x, n, y } -> _DG_HH_ON_CLASSES( C, p, m, x, n, y, m+n-1, DgGerstenhaberBracket ) );
