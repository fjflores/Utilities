function allData = readallcsc( dirPath, fList )
% READALLCSC Reads Neuralynx CSC channels into samples-by-channels matrices.
%
% Usage:
% allData = readallcsc( dirPath )
% allData = readallcsc( dirPath, fList )
%
% Input:
% dirPath: Folder containing CSC files and Events.nev.
% fList:   Optional cell array of file names in the desired column order.
%          By default, all .ncs files are read in natural sort order.
%
% Output:
% allData: Structure with data (microvolts), ts (absolute microseconds),
%          and relTs (microseconds since each channel's first sample).
%          Each column follows its own timestamps. Shorter channels have
%          trailing NaNs and header-only channels have all-NaN columns.
%          labels, channels, Fs (Hz), loHiFilt (Hz), and emptyFiles describe
%          the channels. dirPath is the input folder and firstEvTs is the
%          first event timestamp (microseconds).

events = readevnlynx( dirPath );
if nargin < 2
    [ emptyFiles, files ] = getempty( dirPath );
    [ files, order ] = natsortfiles( files );
    emptyFiles = emptyFiles( order );

else
    [ emptyFiles, files ] = getempty( dirPath, fList );

end
if all( emptyFiles )
    error( 'nandatmat:allEmpty', 'All csc files are empty.' )

end

% Read just the valid counts to size the matrices before loading samples.
nFiles = numel( files );
nRows = 0;
for iFile = find( ~emptyFiles( : ) )'
    filePath = fullfile( dirPath, files{ iFile } );
    counts = Nlx2MatCSC( filePath, [ 0 0 0 1 0 ], 0, 1, [] );
    nRows = max( nRows, sum( counts ) );

end

allData.data       = nan( nRows, nFiles );
allData.ts         = nan( nRows, nFiles );
allData.relTs      = nan( nRows, nFiles );
allData.labels     = cell( 1, nFiles );
allData.channels   = nan( 1, nFiles );
allData.Fs         = nan( 1, nFiles );
allData.loHiFilt   = nan( nFiles, 2 );
allData.dirPath    = dirPath;
allData.firstEvTs  = events.TimeStamp( 1 );
allData.emptyFiles = emptyFiles;

for iFile = 1 : nFiles
    file = files{ iFile };
    csc = readcsc( fullfile( dirPath, file ) );
    [ ~, allData.labels{ iFile } ] = fileparts( file );
    allData.channels( iFile ) = csc.hdr.ADChan;
    allData.Fs( iFile ) = csc.hdr.Fs;
    allData.loHiFilt( iFile, : ) = [ csc.hdr.lowCut csc.hdr.highCut ];
    if emptyFiles( iFile )
        warning( '%s is empty.', file )

    else
        rows = 1 : numel( csc.data );
        allData.data( rows, iFile ) = csc.data;
        allData.ts( rows, iFile ) = csc.tStamps;
        allData.relTs( rows, iFile ) = csc.relTs;

    end
end
end




