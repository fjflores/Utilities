function rmsAmp = ffrms( lfp, epoch, Fs )
% FFRMS Computes RMS amplitude for each complete epoch of an LFP signal.
%
% Usage:
% rmsAmp = ffrms( lfp, epoch, Fs )
%
% Input:
% lfp:   numeric row or column vector of LFP or EEG samples.
% epoch: positive epoch duration in seconds. The number of samples per
%        epoch is rounded down to a whole sample.
% Fs:    positive sampling rate in Hz.
%
% Output:
% rmsAmp: column vector with one RMS amplitude per nonoverlapping epoch.
%         Trailing samples that do not fill an epoch are discarded. The
%         output is empty if no epoch is complete.

if ~isnumeric( lfp ) || ~( isvector( lfp ) || isempty( lfp ) )
    error( 'ffrms:invalidSignal', 'lfp must be a numeric vector.' )

end

validateattributes( epoch, { 'numeric' }, ...
                    { 'scalar', 'real', 'finite', 'positive' }, ...
                    mfilename, 'epoch', 2 )
validateattributes( Fs, { 'numeric' }, ...
                    { 'scalar', 'real', 'finite', 'positive' }, ...
                    mfilename, 'Fs', 3 )

nPerEpoch = floor( double( epoch ) * double( Fs ) );
if ~isfinite( nPerEpoch ) || nPerEpoch < 1
    error( 'ffrms:invalidEpochSize', ...
           'Samples per epoch must be finite and at least one.' )

end

nEpochs = floor( numel( lfp ) / nPerEpoch );
if nEpochs > 0
    % Place each complete epoch in its own column.
    nUsed = nEpochs * nPerEpoch;
    epochs = reshape( double( lfp( 1 : nUsed ) ), nPerEpoch, nEpochs );
    rmsAmp = vecnorm( epochs, 2, 1 ).' / sqrt( nPerEpoch );

else
    rmsAmp = zeros( 0, 1 );

end
end
