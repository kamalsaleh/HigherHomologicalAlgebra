# SPDX-License-Identifier: GPL-2.0-or-later

InstallMethod( DgTruncationInclusion, [ IsDgEndomorphismAlgebra ],
  function ( alg )
    local C, ch, V, cycles, diffs, trunc;

    C := AsCochainComplex( DgAlgebraComplex( alg ) );
    ch := CapCategory( C );
    V := UnderlyingCategory( ch );
    cycles := CocyclesEmbeddingAt( C, 0 );

    diffs := AsZFunction( function ( i )
        if i < -1 then
            return C^i;
        elif i = -1 then
            return LiftAlongMonomorphism( cycles, C^(-1) );
        elif i = 0 then
            return UniversalMorphismIntoZeroObject( V, Source( cycles ) );
        fi;
        return ZeroObjectFunctorial( V );
    end );
    trunc := CreateComplex( ch, diffs, LowerBound( C ), 0 );

    return CreateComplexMorphism( ch, trunc, function ( i )
        if i < 0 then
            return IdentityMorphism( V, C[i] );
        elif i = 0 then
            return cycles;
        fi;
        return UniversalMorphismFromZeroObject( V, C[i] );
    end, C );
end );

InstallMethod( DgProjectionOntoH0, [ IsDgEndomorphismAlgebra ],
  function ( alg )
    local inc, C, ch;

    inc := DgTruncationInclusion( alg );
    C := Range( inc );
    ch := CapCategory( C );
    return CreateComplexMorphism( ch, Source( inc ),
        [ _dgcomplexes_ProjectionOntoCohomology( C, 0 ) ], 0,
        CreateComplex( ch, CohomologyAt( C, 0 ), 0 ) );
end );

InstallMethod( DgFormalityZigzagOrFail, [ IsDgEndomorphismAlgebra ],
  function ( alg )
    local C;

    C := AsCochainComplex( DgAlgebraComplex( alg ) );
    if ForAny( CohomologySupport( C ), n -> n <> 0 ) then
        return fail;
    fi;

    return Pair( DgTruncationInclusion( alg ), DgProjectionOntoH0( alg ) );
end );

InstallMethod( DgTruncationUnit, [ IsDgEndomorphismAlgebra ],
    alg -> LiftAlongMonomorphism( DgTruncationInclusion( alg )[0], DgAlgebraUnit( alg ) ) );

InstallMethodWithCache( DgTruncationMultiplication, [ IsDgEndomorphismAlgebra, IsInt, IsInt ],
  function ( alg, p, q )
    local inc, trunc, product;

    inc := DgTruncationInclusion( alg );
    trunc := Source( inc );
    if p > 0 or q > 0 then
        return ZeroMorphism( TensorProductOnObjects( trunc[p], trunc[q] ), trunc[p+q] );
    fi;

    product := PreCompose( TensorProductOnMorphisms( inc[p], inc[q] ),
        DgAlgebraMultiplication( alg, p, q ) );
    if p+q = 0 then
        return LiftAlongMonomorphism( inc[0], product );
    fi;
    return product;
end );

InstallMethod( DgH0Unit, [ IsDgEndomorphismAlgebra ],
    alg -> PreCompose( DgTruncationUnit( alg ), DgProjectionOntoH0( alg )[0] ) );

InstallMethod( DgH0Multiplication, [ IsDgEndomorphismAlgebra ],
  function ( alg )
    local pi, epi;

    pi := DgProjectionOntoH0( alg )[0];
    epi := TensorProductOnMorphisms( pi, pi );
    if not IsEpimorphism( epi ) then
        Error( "the tensor square of the cohomology projection must be epic" );
    fi;
    return ColiftAlongEpimorphism( epi, PreCompose( DgTruncationMultiplication( alg, 0, 0 ), pi ) );
end );
