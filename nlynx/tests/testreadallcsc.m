function tests = testreadallcsc
tests = functiontests( localfunctions );
end

function testunequalchannels( testCase )
root = fileparts( fileparts( mfilename( 'fullpath' ) ) );
results = fullfile( fileparts( root ), 'Results' );
if ~isfolder( results ), mkdir( results ); end
folder = tempname( results );
mkdir( folder );
testCase.addTeardown( @rmdir, folder, 's' );
names = { 'short.ncs', 'long.ncs', 'empty.ncs' };
source = fullfile( root, 'TestData', 'sampleCSC3-23.ncs' );
fid = fopen( source, 'rb' );
header = fread( fid, 16384, '*uint8' );
records = fread( fid, [ 1044 2 ], '*uint8' );
fclose( fid );
recordCounts = [ 1 2 0 ];
for iFile = 1 : numel( names )
    fid = fopen( fullfile( folder, names{ iFile } ), 'wb' );
    fwrite( fid, header, 'uint8' );
    fwrite( fid, records( :, 1 : recordCounts( iFile ) ), 'uint8' );
    fclose( fid );

end
Mat2NlxEV( fullfile( folder, 'Events.nev' ), 0, 1, [], ...
           [ 1 0 0 0 1 0 ], 9000000, { 'start' } );
for order = [ 1 2 3; 3 2 1 ]'
    selected = names( order );
    group = readallcsc( folder, selected );
    verifyEqual( testCase, group.labels, erase( selected, '.ncs' ) );
    verifyEqual( testCase, group.firstEvTs, 9000000 );
    for iFile = 1 : numel( selected )
        csc = readcsc( fullfile( folder, selected{ iFile } ) );
        fields = { 'data', 'ts', 'relTs' };
        values = { csc.data, csc.tStamps, csc.relTs };
        for jField = 1 : numel( fields )
            expected = nan( 1024, 1 );
            expected( 1 : numel( csc.data ) ) = values{ jField };
            verifyEqual( testCase, group.( fields{ jField } )( :, iFile ), ...
                         expected );

        end
    end
end
end
