% script02
% Detect and remove bad channels
%% Set preferences, configuration and load list of subjects.
clear; clc; close all
restoredefaultpath
%add path to my function directory
addpath('');
cfg = get_cfg;
eeglab

% ------------------------------------------------------------------------
% **Important**: these variables determine which data files are used as
% input and output.
suffix_in  = 'beforeICA_AR';
suffix_out = 'beforeICA_AR_BC';
do_overwrite = true;% if files in the output folder can be overwritten
% ------------------------------------------------------------------------

subjects = get_list_of_subjects(cfg.dir, do_overwrite, suffix_in, suffix_out);

%% Run across subjects.

for isub = 1:length(subjects)

    % --------------------------------------------------------------
    % Import EEG data.
    % --------------------------------------------------------------
    EEG = pop_loadset('filename', subjects(isub).name, 'filepath', subjects(isub).folder);

    % --------------------------------------------------------------
    % Plot power spectral density of all channels (PSD)
    % --------------------------------------------------------------

    % Extract data for channels 1 to 70 without EOG channels
    selected_channels = 1:70;
    EEG_data_selected = EEG.data(selected_channels, :);

    % Visualise channel data to inspect for any broken channels
    figure, plot_spec(EEG_data_selected', EEG.srate, 45);
    title(EEG.setname);
    
    pause(2);
    broken_ch = input('Indx of any broken channels:', 's'); % press 'enter' if no broken channels are found
    close;

%  with all channels _ : 
%     figure, plot_spec(EEG.data',EEG.srate, 45); title(EEG.setname)
%     pause(2)
%     broken_ch = input('Indx of any broken channels:', 's') % press 'enter' if no broken channels are found
%     close

    if isempty(broken_ch) % if no broken channels are found

        % Export PSD to a pdf file in the data/quality/ folder

           figure, plot_spec(EEG_data_selected', EEG.srate, 45);title([EEG.setname, ': 0 broken channels'])

%         figure, plot_spec(EEG.data',EEG.srate, 45); title([EEG.setname, ': 0 broken channels'])
        fig = gcf
        exportgraphics(fig, [cfg.dir.qualitycheck, 'PSD_CORENATS_Before_ICA.pdf'],'Append',true)
        close(fig)
    else % if some broken channels are found

        % Export PSD to a pdf file in the data/quality/ folder
        figure, plot_spec(EEG_data_selected', EEG.srate, 45),title([EEG.setname, ': ', num2str(length(broken_ch)),' broken channel(s)'])
%         figure, plot_spec(EEG.data',EEG.srate, 45); title([EEG.setname, ': ', num2str(length(broken_ch)),' broken channel(s)'])
        fig = gcf
        exportgraphics(fig, [cfg.dir.qualitycheck, 'PSD_CORENATS_Before_ICA.pdf'],'Append',true)
        close(fig)

        % Remove that channel from the data
        broken_chan_indices = regexp(broken_ch, '\d*')
        EEG = pop_select(EEG,'nochannel',broken_chan_indices)
    end


    % --------------------------------------------------------------
    % Save the new EEG file in EEGLAB format.
    % --------------------------------------------------------------
    if ~exist(subjects(isub).outdir, 'dir')
        mkdir(subjects(isub).outdir)
    end

    EEG = func_saveset(EEG, subjects(isub));

end