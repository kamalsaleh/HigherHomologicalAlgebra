# SPDX-License-Identifier: GPL-2.0-or-later
# DgComplexesCategories: Category of graded (co)chain complexes of an additive category
#
# This file runs package tests. It is also referenced in the package
# metadata in PackageInfo.g.
#
options := rec(
    exitGAP := true,
    testOptions := rec(
        compareFunction := "uptowhitespace",
    ),
);

# reverse RecNames 50% of the time to detect code relying on the order of RecNames
if ( IsBound( GAPInfo.SystemEnvironment.PJ_RECNAMES ) and
     GAPInfo.SystemEnvironment.PJ_RECNAMES = "reversed" ) or
   ( not IsBound( GAPInfo.SystemEnvironment.PJ_RECNAMES ) and
     Random( RandomSource( IsMersenneTwister, NanosecondsSinceEpoch( ) ), [ false, true ] ) ) then
    
    Display( "Executing with reversed RecNames" );
    
    MakeReadWriteGlobal( "RecNames" );
    
    old_RecNames := RecNames;
    
    RecNames := record -> Reversed( old_RecNames( record ) );
    
    MakeReadOnlyGlobal( "RecNames" );
    
else
    
    Display( "Executing with non-reversed RecNames" );
    
fi;

# The scheduler supplies one relative test path at a time.
if IsBound( GAPInfo.SystemEnvironment.PJ_WORKER ) then
    options.exitGAP := false;
    options.testOptions.reportDiff := function( input, expected, actual, file, line, time )
        Print( "PJ_DIFF ", line, "\n" );
        DefaultReportDiff( input, expected, actual, file, line, time );
    end;
    # Sample inside the child before it exits. No test code runs in probe children.
    if IsBound( GAPInfo.SystemEnvironment.PJ_MEMORY ) then
        PJ_Snapshot := function( )
            local stats, file, lines, values, field, line;
            stats := GasmanStatistics( );
            file := InputTextFile( "/proc/self/smaps_rollup" );
            lines := SplitString( ReadAll( file ), "\n" );
            CloseStream( file );
            values := [ stats.npartial, stats.nfull ];
            for field in [ "Pss:", "Private_Dirty:", "Shared_Dirty:", "Rss:" ] do
                line := First( lines, x -> StartsWith( x, field ) );
                Add( values, Int( SplitString( line, "", " " )[2] ) );
            od;
            Print( "PJ_MEM ", JoinStringsWithSeparator( values, " " ), "\n" );
        end;
    else
        PJ_Snapshot := Ignore;
    fi;

    PJ_TestFile := function( path )
        local passed;
        PJ_Snapshot( );
        passed := TestDirectory( [ path ], options );
        PJ_Snapshot( );
        if passed then
            Print( "PJ_PASS\n" );
        else
            Print( "PJ_FAIL\n" );
        fi;
    end;

    # Load IO only on request. The ordinary runner also works without IO.
    if IsBound( GAPInfo.SystemEnvironment.PJ_FORK ) then
        if LoadPackage( "io", false ) <> true or not IsBoundGlobal( "IO_fork" ) then
            Error( "FORK=1 requires GAP IO with IO_fork" );
        fi;
    fi;
    if IsBound( GAPInfo.SystemEnvironment.PJ_FORK ) then
        # Only the forked child calls this. Keep GAP's own START_TEST,
        # including its cache, random source, option and assertion handling.
        PJ_InstallStart := function( )
            local start;
            start := START_TEST;
            START_TEST := function( name )
                local collect, was_read_only, result;
                collect := CollectGarbage;
                was_read_only := IsReadOnlyGlobal( "CollectGarbage" );
                if was_read_only then
                    MakeReadWriteGlobal( "CollectGarbage" );
                fi;
                CollectGarbage := function( full )
                    if not full then
                        collect( false );
                    fi;
                end;
                result := CALL_WITH_CATCH( start, [ name ] );
                CollectGarbage := collect;
                if was_read_only then
                    MakeReadOnlyGlobal( "CollectGarbage" );
                fi;
                if not result[1] then
                    JUMP_TO_CATCH( result[2] );
                fi;
            end;
        end;

        PJ_Fork := function( stream )
            local fd, pid, paths, path;
            paths := [ ];
            while true do
                path := Chomp( ReadLine( stream ) );
                if path = "" then
                    break;
                fi;
                Add( paths, path );
            od;
            fd := IO_open( Concatenation( GAPInfo.SystemEnvironment.PJ_FORK, Chomp( ReadLine( stream ) ) ), IO.O_WRONLY, 0 );
            if fd = fail then
                Error( "Could not open worker pipe" );
            fi;
            pid := IO_fork( );
            if pid = fail then
                Error( "Could not fork GAP" );
            elif pid = 0 then
                if IO_dup2( fd, 1 ) = fail or IO_dup2( fd, 2 ) = fail then
                    IO_exit( 1 );
                fi;
                IO_close( fd );
                IO_close( 0 );
                if IsBound( GAPInfo.SystemEnvironment.PJ_SKIP_START_GC ) then
                    PJ_InstallStart( );
                fi;
                for path in paths do
                    if StartsWith( path, "PJ_GC_" ) then
                        PJ_Snapshot( );
                        if path = "PJ_GC_flush" then
                            FlushCaches( );
                        elif path = "PJ_GC_start" then
                            START_TEST( "PJ probe" );
                        elif path = "PJ_GC_full" then
                            CollectGarbage( true );
                        elif path = "PJ_GC_partial" then
                            CollectGarbage( false );
                        fi;
                        PJ_Snapshot( );
                    else
                        PJ_TestFile( path );
                    fi;
                od;
                # Do not run the parent's GAP exit hooks in the child.
                IO_exit( 0 );
            fi;
            IO_close( fd );
            Print( "PJ_PID ", pid, "\n" );
        end;
        PJ_Reap := function( pid )
            local result;
            result := IO_WaitPid( pid, true );
            if result = fail or result.status <> 0 then
                Print( "PJ_BAD_EXIT\n" );
            else
                Print( "PJ_EXIT\n" );
            fi;
        end;
    fi;

    PJ_RunTests := function( )
        local stream, path;
        stream := InputTextFile( "*stdin*" );
        Print( "PJ_READY\n" );
        while true do
            path := ReadLine( stream );
            if path = fail then
                FORCE_QUIT_GAP( 0 );
            fi;
            path := Chomp( path );
            if path = "PJ_COLLECT" then
                CollectGarbage( true );
                Print( "PJ_COLLECTED\n" );
            elif path = "PJ_FORK" then
                ValueGlobal( "PJ_Fork" )( stream );
            elif path = "PJ_REAP" then
                ValueGlobal( "PJ_Reap" )( Int( Chomp( ReadLine( stream ) ) ) );
            else
                PJ_TestFile( path );
            fi;
        od;
    end;
    PJ_RunTests( );
fi;

TestDirectory( DirectoriesPackageLibrary( "DgComplexesCategories", "tst" ), options );

FORCE_QUIT_GAP( 1 ); # if we ever get here, there was an error
