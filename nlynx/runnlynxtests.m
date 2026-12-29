function results = runnlynxtests()
% RUNNLYNXTESTS Run all Neuralynx utility tests.
%
% Usage:
% results = runnlynxtests()
%
% Output:
% results: MATLAB test results for every test in nlynx/tests.

nlynxDir = fileparts( mfilename( 'fullpath' ) );
repoDir = fileparts( nlynxDir );
testsDir = fullfile( nlynxDir, 'tests' );
oldPath = path;
restorePath = onCleanup( @() path( oldPath ) );
addpath( repoDir, genpath( nlynxDir ) )

results = runtests( testsDir );
if nargout == 0 && ( isempty( results ) || ~all( [ results.Passed ] ) )
    error( 'runnlynxtests:failed', 'Neuralynx tests did not all pass.' )

end
end
