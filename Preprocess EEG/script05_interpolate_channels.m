%% Set preferences, configuration and load list of subjects.
clear; clc; close all
restoredefaultpath
cfg   = get_cfg;
eeglab
% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output.
suffix_in  = 'icaclean';
suffix_out = 'interpolate';
do_overwrite = false;
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

% Load one examplary subject with all channels
EEG = pop_loadset('\data\eeg\CN01\CN01_icaclean.set')

% a list of a full channel setup (channel names)
orig_chanlocs = EEG.chanlocs;

%% Run across subjects.

for isub = 1:length(subjects) % Use this if you do NOT use manual confirmation

    % --------------------------------------------------------------
    % Load the dataset
    % --------------------------------------------------------------

    EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);

    % --------------------------------------------------------------
    % Check the number of channels
    % --------------------------------------------------------------

    if EEG.nbchan ~= 72 % Make sure what is the right number for the full channel setup in your subjects at this stage
        % 72 channels including the mastoid channels and the EOG/ VEOG
        % channels
      
        EEG = pop_interp(EEG, orig_chanlocs)

    end

    % --------------------------------------------------------------
    % Save the new EEG file in EEGLAB format.
    % --------------------------------------------------------------
    EEG = func_saveset(EEG, subjects(isub));

end