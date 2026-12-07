%% Set preferences, configuration and load list of subjects.
clear; clc; close all

restoredefaultpath
prefs = get_prefs('eeglab_all', 1);
addpath('');
cfg = get_cfg;
eeglab
%
% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output. 
suffix_in  = 'ica_weights_hp1';
suffix_out = 'icaclean';
do_overwrite = true;
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

% ------------------------------------------------------------------------
% Set defaults for ICA rejection fields in case they are not set in the
% cfg. This makes processing easier in the main loop.
% ------------------------------------------------------------------------
icareject_fields = {'do_iclabel'};
for i = 1:length(icareject_fields)
    if ~isfield(cfg.icareject, icareject_fields{i})
        cfg.icareject = setfield(cfg.icareject, icareject_fields{i}, false);
    end
end

%% Run across subjects.
for isub = 1:length(subjects) % Use this if you do NOT use manual confirmation
     
    % --------------------------------------------------------------
    % Load the dataset and initialize the list of bad ICs.
    % --------------------------------------------------------------
    
    EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);

    bad_ics_iclabel = deal(zeros(length(EEG.reject.gcompreject), 1)); % set a variable, where bad IC components will be stored. At the moment, all are 0
    
    [ALLEEG, EEG, CURRENTSET] = eeg_store( ALLEEG, EEG, 0 );

    
    % --------------------------------------------------------------
    % Detect bad ICs with IC label.
    % --------------------------------------------------------------
    if cfg.icareject.do_iclabel==true
        fprintf('Detecting ICs with IClabel.\n')
        [EEG, bad_ics_iclabel] = func_icareject_iclabel(EEG, cfg.icareject);
    end
    
    % --------------------------------------------------------------
    % Now that all detection procedures are finished, update the list 
    % of bad ICs. This is important so that the manual inspection shows 
    % bad ICs flagged by any of the procedures.
    % --------------------------------------------------------------
    EEG.reject.gcompreject = bad_ics_iclabel;
    
    % --------------------------------------------------------------
    % Manual inspection. cfg.icareject.confirm_manual should be set to 1
    % --------------------------------------------------------------
    if cfg.icareject.confirm_manual
        [ALLEEG EEG CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        EEG = func_icareject_manualinspect(EEG);
    end
    
    
    % --------------------------------------------------------------
    % Finally subtract all bad components.
    % --------------------------------------------------------------
    remove_ics = find(EEG.reject.gcompreject);
    fprintf('Removing %d components:\n', length(remove_ics))
    fprintf(' %g', remove_ics)
    fprintf('.\n')
    
    if cfg.icareject.confirm_manual        
        EEG = pop_subcomp(EEG, [], 1);
    else
        EEG = pop_subcomp(EEG, remove_ics, 0);
    end

    % --------------------------------------------------------------
    % Save clean data.
    % --------------------------------------------------------------
    EEG = func_saveset(EEG, subjects(isub));

end

disp('Done.')
