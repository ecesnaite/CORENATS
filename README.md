# Project description
This repository holds code for the *"Encoding and Retrieval in Parallel: ERP Correlates of Continuous Recognition Memory for Natural Scenes"* paper by Elena Cesnaite and Niko Busch


## Repository structure
### Preprocess EEG
The folder contains MATLAB scripts used to preprocess and prepare EEG data for further ERP analyses and visualisation. Scripts 01 - 06 were used to clean and epoch the EEG data. Scripts 07 - 09 were used to identify outliers and aggregate behavioral measures (accuracy and reaction times). Scripts 10 - 11 extracts ERPs for different presentation conditions and lags. These scripts also prepare and save aggregated data measures (e.g. mean ERP values for different channels and time windows) for further statistical analyses.

### Predict
The folder contains R code for linear mixed effects models for behavioral (accuracy and reaction times) and ERP (average ampltidude at frontal/parietal channels) measures. 

### Plot
The folder contains R code for visualisations used in the paper.
