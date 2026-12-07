% 21.11.2024
% By Elena Cesnaite, University of Münster
%
% This code was created to re-reference and epoch the CORENATS data

%% Set preferences, configuration and load list of subjects.
clear; clc; close all

% Load toolboxes
addpath \toolboxes\eeglab2023.1\
eeglab
% addpath Z:\ecesnait\toolboxes\fieldtrip-master\
% fieldtrip

dataDir = '\EEG data\AfterICA\'
data = dir([dataDir, '*set'])

saveDir = '\Corenats\2024\Data\Epoched common ref\'

% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output.
suffix_out = 'epoched';
do_overwrite = true;

%% Run across subjects.
markers = {'18'   '19'    '20'    '21'    '22'    '23'    '24'    '25'    '26'    '27'   '28'    '29'}
for isub = 1:length(data) % start with subject 24

    % load datasets
    EEG = pop_loadset('filename', data(isub).name, 'filepath', dataDir);
    
    %take out some channels from the average reference
     exclude_chan = {'Afp9'    'Afp10'    'IO1' 'IO2'   'M1'    'M2'    'VEOG'    'HEOG'}
     EEG = pop_select(EEG, 'rmchannel', exclude_chan)

    %rereference to common average
    EEG = pop_reref(EEG, []);

    % epoch the data
    EEG_epoched = pop_epoch(EEG, markers,[-0.2 0.8])

    %  baseline correction
    EEG_BS = pop_rmbase(EEG_epoched, [-0.100 0]);

    % Save the new EEG file in EEGLAB format.
    EEG = pop_saveset(EEG_BS, [data(isub).name(1:5),'epoched_cm'], saveDir);
    clearvars EEG EEG_BS EEG_epoched
end
% pop_eegplot(EEG,1,1,1)