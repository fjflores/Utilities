function csc = readcsc( fileName, epoch, dec )
% READCSC reads neuralynx continuously sampled channels.
%
% Syntax:
% csc = readcsc( fileName )
% csc = readcsc( fileName, epoch )
% csc = readcsc( fileName, epoch, dec )
%
% Description:
% csc = readcsc(fileName) reads all valid samples in a Neuralynx CSC file.
%
% csc = readcsc(fileName,epoch) where epoch is a two element vector,
% passes [startUs endUs] to Nlx2MatCSC timestamp-range mode. Both bounds
% are absolute acquisition-clock timestamps in microseconds. The importer
% selects whole records, so samples can extend beyond the bounds.
% tStamps contains absolute microseconds. relTs contains microseconds since
% the first returned sample. (tStamps - recordingStartUs) / 1e6 gives
% seconds since the first valid EEG sample in the full file.
%
% csc = readcsc(fileName,epoch,dec) where dec is an integer scalar,
% decimates the signal by the dec factor.
%
% Examples:
% csc = readcsc('CSC15.ncs') returns all the data from file CSC15,
% without downsampling.
%
% csc = readcsc('CSC15.ncs',eventUs + [-2 2]*1e6) reads records around
% an event whose absolute timestamp is eventUs.
%
% csc = readcsc('CSC15.ncs',[],10) returns all the data, downsampled by
% a factor of 10.
%
% Dependencies:
% parsehdrnlynx.m
% Nlx2MatCSC.m and mex files.

% Check user input.
[ ~, fn, ext ] = fileparts( fileName );
if isempty( ext )
    ext = '.ncs';
    fileName = strcat( fileName, ext );
    
end

if nargin < 2
    epoch = [ ];
    
end

if nargin < 3
    dec = 1;
    
end

% Check file not empty. If < 16384 bytes, discard.
fInfo = dir( fileName );
minBytes = 16384; % from actual empty files
if fInfo.bytes > minBytes
    flagFull = true;
    
else
    flagFull = false;
    
end

if isempty( epoch ) && flagFull
    paramVec = [ 1 1 1 1 1 ];
    parm4 = 1; % extract all data
    [ rawTs, chNum, Fs, valSamps, rawData, rawHdr ] = Nlx2MatCSC(...
        fileName, paramVec, 1, parm4, [ ] );
    
elseif ~isempty( epoch ) && flagFull
    paramVec = [ 1 1 1 1 1 ];
    parm4 = 4; % extract only given records
    [ rawTs, chNum, Fs, valSamps, rawData, rawHdr ] = Nlx2MatCSC(...
        fileName, paramVec, 1, parm4, epoch );
    
else
    rawHdr = getrawhdr( fileName );
    rawTs = [];
    chNum = [];
    Fs = [];
    valSamps = [];
    rawData = [];
    
end

% Parse header
hdr = parsehdrnlynx( rawHdr );

recordingStartUs = rawTs(find(valSamps > 0, 1));
if flagFull && ~isempty(epoch)
    % Indexing starts at 0 in v4 and 1 in v5. Both include the first
    % record in this range (v5 clamps the lower bound).
    [starts, counts] = Nlx2MatCSC(fileName, [1 0 0 1 0], 0, 2, [0 1]);
    if ~any(counts)
        [starts, counts] = Nlx2MatCSC(fileName, [1 0 0 1 0], 0, 1, []);
    end
    recordingStartUs = starts(find(counts > 0, 1));
end

nSamples = sum(valSamps);
tempData = zeros(nSamples, 1);
tempTs = zeros(1, nSamples);
offset = 0;
for k = 1:numel(rawTs)
    count = valSamps(k);
    if count > 0
        idx = offset + (1:count);
        tempData(idx) = rawData(1:count, k);
        tempTs(idx) = rawTs(k) + round((0:count-1) * 1e6 / Fs(k));
        offset = offset + count;
    end
end
tempData = tempData * hdr.convFactor * 1e6;

% decimate if desired
if ~isempty(tempTs)
    if dec > 1
        disp( ' Decimating data...' )
        tempData = decimate( tempData, dec, 'fir' );
        tStamps = downsample( tempTs, dec );
        
    else
        tStamps = tempTs;
        
    end
    
else
    tStamps = [];
    
end

% Create relative timestamps just to have everything ready.
if ~isempty(tStamps)
    relTs = tStamps - tStamps( 1 );
    
else
    relTs = [];
    
end


% get Fs, and throw a warning if not integer.
if ~isempty(Fs)
    Fs = Fs( 1 ) ./ dec;
    if rem( Fs, dec ) > 0
        warning( 'sampling frequency not integer' )
        
    end
    
end

% invert data if recorded with positive upwards.
if hdr.inverted
%     disp( ' Data converted to positive downwards.' )
    data = tempData * -1;
    
else
%     disp( ' Data recorded with positive downwards. No conversion.' )
    data = tempData;
    
end

% Create structure
csc = struct(...
    'fileName', strcat( fn, ext ),...
    'data', data, ...
    'rawTs', rawTs,...
    'tStamps', tStamps,...
    'relTs', relTs,...
    'valSamps', valSamps,...
    'Fs', Fs,...
    'hdr', hdr,...
    'dataUnits', 'uV', ...
    'tsUnits', 'us', ...
    'recordingStartUs', recordingStartUs );

% disp('Done!')
% disp( ' ' )
