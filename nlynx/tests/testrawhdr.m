function tests = testrawhdr
tests = functiontests( localfunctions );

end

% Test that output is cell with normal call
function testiscell( testCase )
fileName = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData', 'sampleCSC3-25.ncs');
hdrRaw = getrawhdr( fileName );
verifyClass( testCase, hdrRaw, 'cell' )

end

% Test without extension but correct file type
function testwoext( testCase )
fileName = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData', 'sampleCSC3-25');
hdrRaw = getrawhdr( fileName );
verifyClass( testCase, hdrRaw, 'cell' )

end

% Test error with incorrect file type with extension
function testwrongtype( testCase )
fileName = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData', 'sampleSE.nse');
actual = @() getrawhdr( fileName );
errType = 'Utilities:Nlynx';
verifyError( testCase, actual, errType )

end

% Test error with incorrect file type wo extension
function testwrongtypenoext( testCase )
fileName = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData', 'sampleSE');
actual = @() getrawhdr( fileName );
errType = 'Utilities:Nlynx';
verifyError( testCase, actual, errType )

end

% Test error with wrong file.
function testwrongfile( testCase )
fileName = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'TestData', 'testHdr1.mat');
actual = @() getrawhdr( fileName );
errType = 'Utilities:Nlynx';
verifyError( testCase, actual, errType )

end