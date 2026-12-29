function tests = test_readcsc_epoch
tests = functiontests(localfunctions);
end

function testPartialRecordAndGap(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
source = fullfile(root, 'TestData', 'sampleCSC3-23.ncs');
results = fullfile(fileparts(root), 'Results');
if ~isfolder(results)
    mkdir(results);
end
file = [tempname(results) '.ncs'];
cleanup = onCleanup(@() delete(file));
fid = fopen(source, 'rb');
header = fread(fid, 16384, '*uint8');
fclose(fid);

starts = [89000000 90000000 90512000 92500000];
counts = [0 512 3 512];
rates = [1000 1000 2000 1000];
fid = fopen(file, 'wb', 'ieee-le');
fwrite(fid, header, 'uint8');
for k = 1:numel(starts)
    fwrite(fid, starts(k), 'uint64');
    fwrite(fid, [1 rates(k) counts(k)], 'uint32');
    fwrite(fid, (1:512) + (k-1)*512, 'int16');
end
fclose(fid);

full = readcsc(file);
part = readcsc(file, starts(3:4));
slice = 513:1027;
verifyEqual(testCase, full.tStamps, [starts(2)+(0:511)*1000, ...
    starts(3)+[0 500 1000], starts(4)+(0:511)*1000]);
expected = [513:1024 1025:1027 1537:2048]' * full.hdr.convFactor * 1e6;
if full.hdr.inverted
    expected = -expected;
end
verifyEqual(testCase, full.data, expected);
verifyEqual(testCase, part.data, full.data(slice));
verifyEqual(testCase, part.tStamps, full.tStamps(slice));
verifyEqual(testCase, part.relTs, part.tStamps - starts(3));
verifyEqual(testCase, full.recordingStartUs, starts(2));
verifyEqual(testCase, part.recordingStartUs, starts(2));
end

function testRecordedEventWindow(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
file = fullfile(root, 'TestData', 'sampleCSC3-23.ncs');
full = readcsc(file);
% Both bounds fall inside the second record of this 1600 Hz fixture.
eventUs = full.recordingStartUs + 480000;
part = readcsc(file, eventUs + [-10000 10000]);
slice = 513:1024;
verifyEqual(testCase, part.data, full.data(slice));
verifyEqual(testCase, part.tStamps, full.tStamps(slice));
verifyEqual(testCase, part.relTs, (0:511)*625);
verifyEqual(testCase, (part.tStamps - part.recordingStartUs)/1e6, ...
    (320000 + (0:511)*625)/1e6);
end

function testDecimatedWindow(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
file = fullfile(root, 'TestData', 'sampleCSC3-23.ncs');
epoch = 2322115666736 + [320000 960000];
part = readcsc(file, epoch);
reduced = readcsc(file, epoch, 4);
verifyEqual(testCase, reduced.data, decimate(part.data, 4, 'fir'));
verifyEqual(testCase, reduced.tStamps, part.tStamps(1:4:end));
verifyEqual(testCase, reduced.relTs, part.relTs(1:4:end));
verifyEqual(testCase, reduced.recordingStartUs, part.recordingStartUs);
verifyEqual(testCase, reduced.Fs, 400);
end
