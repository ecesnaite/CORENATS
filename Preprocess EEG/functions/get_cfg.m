function cfg = get_cfg

% Insert paths fo subfolders with raw data.
cfg.dir.main    = '' % the path where your data is stored. In this path, there should be a folder called 'data', and inside this folder, EEG data should be stored in a folder called 'eeg'
cfg.dir.eeg      = fullfile(cfg.dir.main, 'data', 'eeg/'); %that's where your EEG data should be now (*your path*/data/eeg/)
cfg.dir.grand    = fullfile(cfg.dir.main, 'data', 'grand/'); % once we analyse ERPs, Matlab will create a folder itself and store the output there.
cfg.dir.qualitycheck = fullfile(cfg.dir.main, 'data', 'quality/'); % Matlab will also create another folder in data/quality/ for the plots and reports related to the data processing
cfg.dir.erp = fullfile(cfg.dir.main, 'data', 'erpfigures') % to store the ERP figres of all patients together in one pdf

% Where is the EEGLAB toolbox located?
cfg.dir.eeglab   = fullfile(cfg.dir.main, '/tools/eeglab2023.1'); % Inside your main path there should be a folder called 'tools' that contains EEGLAB folder

addpath('./functions')
addpath('./files')
addpath(cfg.dir.eeglab)
%% Information about channel structure.
% These channels were actually recorded and should include only the channels that are placed to record brain activity.
cfg.chans.EEGchans = 1:70; % 

% Indicate which channel in the EEG structure is VEOG and HEOG channel
cfg.chans.VEOGchan = 71;
cfg.chans.HEOGchan = 72;

%% Preprocessing raw data.
cfg.prep.do_resampling = 1;  % will we downsample the data? 1-yes, 0-no
cfg.prep.new_sampling_rate = 256; % in case we downsample, what's the new sampling frequency range?
cfg.prep.do_rereference = 1; % will we re-reference our data? yes

cfg.prep.reref_chan = 48; % ; 48=channel CZ. 31=Pz. []=average ref

cfg.prep.do_hp_filter = true;% will we use a high-pass filter? Yes
cfg.prep.hp_filter_type = 'eegfiltnew';% type of a high-pass: 'eegfiltnew'; or 'butterworth'?
cfg.prep.hp_filter_limit = 0.1;% high-pass filter cutoff frequency value -> to exclude slow drifts

cfg.prep.do_lp_filter = true;% will we low-pass filter the data? Yes
cfg.prep.lp_filter_limit = 40;% what's the low-pass frequency cutoff value-> against line noise
cfg.prep.lp_filter_tbandwidth = 10;% what's the bandwidth

cfg.prep.do_notch_filter = false; % will we use a notch filter

%% Triggers and epochs 
cfg.epoch.tlims = [-0.2 0.8]; % how big should our epochs be? This is the start and the end of the epoch in seconds
cfg.epoch.trig_target = [19 22 25 28];% indices of a target stimulus in our experimental setup
cfg.epoch.trigger_device = 'lowbyte-PC';% CFG.trigger_device = 'lowbyte-PC'; % can be [],'lowbyte-PC' or 'highbyte-VPixx' ??? becauuse stimuli were calibrated LCD monitor (VIEWPixx/EEG)


% you may also want to delete just a few specific trials; e.g., the training
% trials at the beginning. Be cautios, this omits trials solely in EEG and may
% result in different trial orders in logfiles and EEG. Only use this parameter
% to delete trials that are in the EEG but not in the logfiles.
cfg.epoch.trial_omit = []; 

% remove epochs, that contain the target-trigger but not all of the triggers
% specified here. 
cfg.epoch.trig_omit_inv_mode = 'OR';% CFG.trig_omit_inv_mode = 'AND'; % 'AND' or 'OR'. Should trials that do not include all of these triggers (AND) or trials that do not include any of these triggers be removed?
cfg.epoch.trig_omit_inv = [];
cfg.epoch.trig_omit = [];

%% ICA parameters   
% % ------------------------------------------
cfg.ica.ica_chans = cfg.chans.EEGchans; % Typicaly, ICA is computed on all channels, unless one channel is not really EEG.
cfg.ica.ica_ncomps = numel(cfg.chans.EEGchans)-1; % if ica_ncomps==0, determine data rank from the ...
% data (EEGLAB default). Otherwise, use a fixed number of components. Note:
% subject-specific settings will override this parameter.


% Do you want to do an extra run of high-pass filtering before ICA (i.e.,
% after segmentation)? see Olaf Dimigen's OPTICAT. The data as filtered
% below are only used to compute the ICA. The activation is then
% reprojected to the original data filtered as indicated % above in the
% section 'filters'.
cfg.ica.do_ICA_hp_filter = true; 
cfg.ica.hp_ICA_filter_type = 'eegfiltnew';% ; % 'butterworth' or 'eegfiltnew' or kaiser - not recommended
cfg.ica.hp_ICA_filter_limit = 1;% high-pass filter cutoff value only for ICA training% was at 2 before


% % Olaf Dimigen recommends to overweight spike potentials using his OPTICAT
% % approach. Do you want to do this prior to computung ICA?
cfg.ica.ica_overweight_sp = true;
cfg.ica.opticat_saccade_before = -0.02; % time window to overweight (-20 to 10 ms)
cfg.ica.opticat_saccade_after = 0.01;
cfg.ica.opticat_ow_proportion = 0.5; % overweighting proportion
cfg.ica.opticat_rm_epochmean = true;% subtract mean from overweighted epochs? (recommended)
%
% ------------------------------------------
% ICA rejection parameters
% ------------------------------------------
cfg.icareject.confirm_manual   = true; % would you like to confirm the ICA components that are related to artifact manually?
cfg.icareject.do_correlate_eog = true; % should we correlate those components with the EOG channel? It's done for a better eye-blink artifact removal
cfg.icareject.do_eyetrackerica = false; % same can be done using eye-tracker data, but we don't have it in this experiment.
cfg.icareject.thresh_correlate_eog = 0.7; % if correlation with the EOG channel is preferred, what's the threshold?

cfg.icareject.eyetracker_ica_varthresh = 1.1; % variance ratio threshold (var(sac)/var(fix))
cfg.icareject.eyetracker_ica_sactol = [5, 0]; % Extra temporal tolerance around saccade onset and offset
cfg.icareject.eyetracker_ica_feedback = 4; % do you want to see plots of (1) all selected bad components (2) all good (3) bad & good or (4) no plots?

cfg.icareject.do_iclabel       = true; % Select components based on IClabel classifier?

% IC Label:
% What types of ICs do you want to remove? Classes are:
%'Brain', 'Muscle', 'Eye', 'Heart', 'Line Noise', 'Channel Noise', 'Other'
% IMPORTANT: we should not include "brain" here.
cfg.icareject.iclabel_rm_ICtypes = {'Eye','Muscle', 'Heart','Channel Noise'}; 

% Minimum classification accuracy to believe an ICs assigned label is true.
% Can be a vector with one accuracy per category or a single value for all
% categories.
cfg.icareject.iclabel_min_acc = 0.9;% the threshold can be determined after visual inspection.???

%% ------------------------------------------
% Final preprocessing after ICA.
% ------------------------------------------
cfg.final.do_channel_interp = true; % if we exclude channels, should they be interpolated? YES
cfg.final.channel_interp_zthresh = 3.0; % interpolation threshold 
cfg.final.channel_interp_method = 'spherical'; % interpolation method


