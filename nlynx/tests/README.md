# Neuralynx tests

From MATLAB with the repository root as the current folder:

```matlab
addpath('nlynx')
results = runnlynxtests();
```

The driver runs every test in this folder and returns MATLAB test results.
It temporarily adds the repository root and all `nlynx` subfolders to the MATLAB
path, so it finds Neuralynx MEX functions placed in a subfolder of `nlynx`.
