function [ times, idx ] = findartifacts( Signal, factor )
% FINDARTIFACTS Detects high-amplitude artifacts in a continuous signal.
%
% Usage:
% [ times, idx ] = findartifacts( Signal )
% [ times, idx ] = findartifacts( Signal, factor )
%
% Input:
% Signal: structure or object with data (samples), Fs (sample rate in Hz),
%         and ts (one timestamp per sample, in seconds). Matrix data is read
%         in column order. Use a column vector for ts to get paired times.
% factor: (optional) multiplier of the sample standard deviation used to
%         threshold the smoothed Hilbert envelope. Default is 6.
%
% Output:
% times: start and end timestamps, one pair per row for column-vector ts.
%        For row-vector ts, all starts precede all ends in a single row.
% idx:   two-column matrix of start and end sample indices, one row per
%        artifact. Both outputs are empty when no artifacts are found.
%
% Artifact intervals separated by less than one second are merged. The
% function displays progress while finding artifact boundaries.

% (C) 2011 Francisco J. Flores

DEFAULT_FACTOR = 6;
SMOOTHING_WINDOW_SECONDS = 0.1;
BOUNDARY_FACTOR = 0.5;
MERGE_GAP_SECONDS = 1;

if nargin < 2
    factor = DEFAULT_FACTOR;
    fprintf( ' No amplitude factor provided.\n Using default (%d*sigma)\n', ...
             factor );

end

% Preserve sample order when converting the signal to a column vector.
data = Signal.data;
[ m, n ] = size( data );
if m == 1
    data = data';

elseif n ~= 1
    data = data( : );

end

sampleRateHz = Signal.Fs;
timestampsSeconds = Signal.ts;

% Detect candidate intervals from the smoothed amplitude envelope.
sigma = std( data );
disp( ' Computing envelope...' )
analyticSignal = hilbert( data );
amplitude = sqrt( real( analyticSignal ) .^ 2 + ...
                  imag( analyticSignal ) .^ 2 );
window = hamming( round( sampleRateHz * SMOOTHING_WINDOW_SECONDS ) );
windowArea = cumsum( window );
normalizedWindow = window ./ windowArea( end );
disp( ' Smoothing envelope' )
smoothedAmplitude = filtfilt( normalizedWindow, 1, amplitude );
isAboveThreshold = smoothedAmplitude > factor * sigma;

if any( isAboveThreshold )
    % Pad the mask to mark transitions at either end of the recording.
    transitions = diff( [ 0; isAboveThreshold; 0 ] );
    startIndices = find( transitions == 1 );
    endIndices   = find( transitions == -1 );
    nSamples = numel( amplitude );
    endIndices( end ) = min( endIndices( end ), nSamples );
    nArtifacts = numel( startIndices );
    boundaryThreshold = sigma * BOUNDARY_FACTOR;

    % Search backward for the first sample below the boundary threshold.
    hWaitbar = waitbar( 0, 'Find artifact start point...' );
    adjustedStarts = zeros( nArtifacts, 1 );
    for iArtifact = 1 : nArtifacts
        iSample = startIndices( iArtifact ) - 1;
        while iSample > 0 && ~( amplitude( iSample ) < boundaryThreshold )
            iSample = iSample - 1;

        end

        if iSample == 0
            iSample = startIndices( iArtifact );

        end

        adjustedStarts( iArtifact ) = iSample;
        waitbar( iArtifact / nArtifacts, hWaitbar );

    end

    close( hWaitbar )

    % Search forward for the first sample below the boundary threshold.
    hWaitbar = waitbar( 0, 'Find artifact end point...' );
    adjustedEnds = zeros( nArtifacts, 1 );
    for iArtifact = 1 : nArtifacts
        iSample = endIndices( iArtifact ) + 1;
        while iSample < nSamples && ...
                ~( amplitude( iSample ) < boundaryThreshold )
            iSample = iSample + 1;

        end

        adjustedEnds( iArtifact ) = min( iSample, nSamples );
        waitbar( iArtifact / nArtifacts, hWaitbar );

    end

    close( hWaitbar )

    % Remove the internal boundaries of intervals that should be merged.
    disp( ' Joining close artifacts' )
    for iArtifact = 1 : nArtifacts - 1
        gapSeconds = timestampsSeconds( adjustedStarts( iArtifact + 1 ) ) ...
                     - timestampsSeconds( adjustedEnds( iArtifact ) );
        if gapSeconds < MERGE_GAP_SECONDS
            adjustedStarts( iArtifact + 1 ) = NaN;
            adjustedEnds( iArtifact )       = NaN;

        end

    end

    adjustedStarts( isnan( adjustedStarts ) ) = [];
    adjustedEnds( isnan( adjustedEnds ) )     = [];

    idx   = [ adjustedStarts adjustedEnds ];
    times = [ timestampsSeconds( adjustedStarts ) ...
              timestampsSeconds( adjustedEnds ) ];

else
    disp( ' No artifacts found!' )
    idx   = [];
    times = [];

end
end
