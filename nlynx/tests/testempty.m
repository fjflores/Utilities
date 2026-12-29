% Load known connected files
recDir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData');

%% Test connected status
connTst = [ false false false false true ]';
[ emptyFiles, ~ ] = getempty( recDir );
assert( isequal( emptyFiles, connTst ) )

%% Test file names
fnTst =  {...
    'sampleCSC2-17.ncs';...
    'sampleCSC2-28.ncs';...
    'sampleCSC3-23.ncs';...
    'sampleCSC3-25.ncs';...
    'sampleEmptyCSC3-7.ncs' };
[ ~, fName ] = getempty( recDir );
assert( isequal( fnTst, fName ) )

%% Test explicitly empty selection
[ emptyFiles, fName ] = getempty( recDir, {} );
assert( isequal( emptyFiles, false( 0, 1 ) ) )
assert( isequal( fName, cell( 0, 1 ) ) )

%% Test missing file diagnostic
missingFile = 'missing-channel.ncs';
try
    getempty( recDir, { missingFile } );
    error( 'testempty:missingError', 'Expected a missing file error.' )

catch exception
    assert( strcmp( exception.identifier, 'getempty:invalidFile' ) )
    assert( contains( exception.message, missingFile ) )

end

%% Test some file connected
connTst = [ false false true ]';
fnTst =  {...
    'sampleCSC2-17.ncs';...
    'sampleCSC2-28.ncs';...
    'sampleEmptyCSC3-7.ncs' };
[ emptyFiles, ~ ] = getempty( recDir, fnTst );
assert( isequal( emptyFiles, connTst ) )

%% Test some file names
fnTst =  {...
    'sampleCSC2-17.ncs';...
    'sampleCSC2-28.ncs';...
    'sampleEmptyCSC3-7.ncs' };
[ ~, fName ] = getempty( recDir, fnTst );
assert( isequal( fnTst, fName ) )
