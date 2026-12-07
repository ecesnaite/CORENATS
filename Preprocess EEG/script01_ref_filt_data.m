% script01_import
% This script imports the EEG data from the Biosemi .bdf files and stores
% them in EEGLAB format. We also remove empty EEG channels, import the
% channel coordinates, re-reference data. Beyond that, this
% script does not apply any signal processing or manipulation of the data
% yet.

%% Set preferences, configuration and load list of subjects.
clear; clc; close all
restoredefaultpath
%add path to the functions directory
 addpath('');
cfg = get_cfg;
eeglab 

%% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output.
suffix_in  = 'import';
suffix_out = 'beforeICA';
do_overwrite = true;% if files in the output folder can be overwritten

% ------------------------------------------------------------------------
% ------------------------------------------------------------------------
% Set variables for data quality check and prepare matrices
check_quality_plot = 1;
rec_length = [];
nevent = numel(cfg.epoch.trig_target); %number of trigger types
events(:,1) = cfg.epoch.trig_target; %here we will store the number of occuraces for each trigger
disp(['Will check data for triggers: ', num2str(cfg.epoch.trig_target)])
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

%% Run across subjects.
for isub = 1:length(subjects)

    % --------------------------------------------------------------
    % Import EEG data.
    % --------------------------------------------------------------
    EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);

  % Use this line to verify the accuracy of channel labels and locations.
    %figure; topoplot([],EEG.chanlocs,'style','blank','electrodes','labelpoint','chaninfo',EEG.chaninfo);

    % --------------------------------------------------------------
    % For preprocessing, I recommend using a single reference
    % channel and NOT average reference. A channel near CMS/DRL usually
    % works fine.
    % --------------------------------------------------------------

    EEG = func_import_reref(EEG, joinstructs(cfg.prep, cfg.chans));

     % --------------------------------------------------------------
    % Filter the data.
    % --------------------------------------------------------------
    % Filters should happen before epoching. Also: we want to keep the
    % VEOG/HEOG and eye tracking data unfiltered to make sure they are not
    % distorted by the filter. We keep a copy here and then put it back
    % after filtering.
    tmp = EEG.data;
    nofilt_chans = max(cfg.chans.EEGchans)+1:EEG.nbchan;% indx of channels that should not be filtered
    EEG = func_import_filter(EEG, cfg.prep, cfg.dir);
    EEG.data(nofilt_chans,:) = tmp(nofilt_chans,:);
    EEG.data(nofilt_chans,:) = tmp(nofilt_chans,:);

   % Save the new EEG file in EEGLAB format.
    % --------------------------------------------------------------
    if ~exist(subjects(isub).outdir, 'dir')
        mkdir(subjects(isub).outdir)
    end 
    % save set
    EEG=func_saveset(EEG, subjects(isub));
end 

