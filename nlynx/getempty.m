function [ emptyFiles, fName ] = getempty( recDir, fList )
% GETEMPTY find empty csc/ncs files and returns boolean list.
% 
% Usage:
% [ emptyFiles, fName ] = getempty( recDir )
% [ emptyFiles, fName ] = getempty( recDir, fList )
% 
% Input:
% recDir: path to directory with csc/ncs files.
% fList: Optional. List of files to process as cell array.
% 
% Output:
% emptyFiles: boolean list with true for each empty csc/ncs file.
% fName: file names.


ext = '*.ncs';
if nargin == 1
    files = dir( fullfile( recDir, ext ) );
    % throw an exception if the dir contains no ncs files.
    if isempty( files )
        error( 'getempty:noncsfiles', 'No .ncs files in this directory' )
        
    end
    
    sizes = [ files.bytes ]';
    fName = { files.name }';
else
    nFiles = numel( fList );
    sizes = zeros( nFiles, 1 );
    fName = cell( nFiles, 1 );
    for iFile = 1 : nFiles
        filePath = fullfile( recDir, fList{ iFile } );
        entry = dir( filePath );
        if ~isscalar( entry ) || entry.isdir
            error( 'getempty:invalidFile', ...
                   'Expected one CSC file at %s.', filePath )

        end
        sizes( iFile ) = entry.bytes;
        fName{ iFile } = entry.name;

    end
end

HEADER_BYTES = 16384;
emptyFiles = sizes <= HEADER_BYTES;
