%% 代码注释
% 作者: [王志伟]
% 本代码用于数据预处理
% 描述: 以T1为零点，基线校正选取[-0.2 0]这一时间窗口
%% 基本参数设置
% ===================== 初始化环境 ========================================
clear vars; close all; clc; ft_defaults;

% ====================== 被试信息 =========================================
subnames = { 'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11'; ...
             'S13';'S14';'S15';'S16';'S18';'S20';'S23';'S25';'S26';'S27'; ...
             'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36';'S37';'S38'};
                                                                                                                       

% ===================== 时间与频率参数 ====================================
% --------------------- 时间参数 ------------------------------------------
T1peristim = [0.5 2];
t2time     = [0.2 0.5 0.8];   % T2 时间 (不同lag条件)
timeoi     = [-1 2.5];        % 感兴趣时间范围 (相对事件)
timeoi_cue = [-1 1];
timebase   = [-0.2 0];

% --------------------- 频率参数 ------------------------------------------
freqoi      = [1 40];
halfwidth   = 0.055;
N2halfwidth = 0.03;

% ======================= 成分时间窗 ======================================
N2window  = [0.15 0.25];
P3window  = [0.3 0.6];        % P3 时间窗
P3awindow = [0.25 0.35];

% ================== 感兴趣电极 (ROI) =====================================
% ----------------------- P3 ----------------------------------------------
P3ROI         = {'P3','P4','Pz','POz','PO3','PO4'}; 
% ----------------------- P3a ---------------------------------------------
P3aROI = { 'F1','F2','Fz' };
% ----------------------- N2 ----------------------------------------------
N2ROI   = {'PO3';'PO4';'PO7';'PO8';'POz';'O1';'O2';'Oz'};%ROI for N2   后部和目标检测相关
% ======================= 条件与通道 ======================================
connames_1    = { 'Cued'; 'NonCued' };
connames_2    = { 'lag2'; 'lag5'; 'lag8' };
Chans_outlier = { 'IO'; 'TP9'; 'TP10' };

% ====================== 文件路径  ========================================
baseDir = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\';
% ------------------------ 输出数据路径 -----------------------------------
% 📤 输出路径说明：
% destDir_ERP_main           → ERP 主结果
% destDir_ERP_T1correct      → ERP (T1 正确)
% destDir_ERP_diff           → ERP 差异结果
% destDir_ERP_diff_T1correct → ERP 差异结果 (T1 正确)
% destDir_CRP_main           → CRP 主结果
destDir_ERP_ST               = fullfile(baseDir,'ERP','ST');
destDir_ERP_T1correct        = fullfile(baseDir,'ERP','T1correct');
destDir_ERP_T1T2correct      = fullfile(baseDir,'ERP','T1T2correct');
destDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP','diff_T1correct');
destDir_ERP_diff_T1T2correct = fullfile(baseDir,'ERP','diff_T1T2correct');
destDir_CRP_main             = fullfile(baseDir,'CRP','main');
%  ---------------------- 检查并创建文件夹 --------------------------------
if ~exist(destDir_ERP_ST,'dir'),               mkdir(destDir_ERP_ST); end
if ~exist(destDir_ERP_T1correct,'dir'),        mkdir(destDir_ERP_T1correct); end
if ~exist(destDir_ERP_T1T2correct,'dir'),      mkdir(destDir_ERP_T1T2correct); end
if ~exist(destDir_ERP_diff_T1correct,'dir'),   mkdir(destDir_ERP_diff_T1correct); end
if ~exist(destDir_ERP_diff_T1T2correct,'dir'), mkdir(destDir_ERP_diff_T1T2correct); end
if ~exist(destDir_CRP_main,'dir'),             mkdir(destDir_CRP_main); end
% -------------------------- 输入数据路径 ---------------------------------
% 📥 输入路径说明：
% dataDir_PreData       → 预处理数据
% dataDir_ERP_main      → ERP 主数据
% dataDir_ERP_T1correct → ERP (T1 正确)
% dataDir_CRP_main      → CRP 主数据

dataDir_PreData              = fullfile(baseDir,'PreData\');
dataDir_ERP_ST               = fullfile(baseDir,'ERP','ST\');
dataDir_ERP_T1correct        = fullfile(baseDir,'ERP','T1correct\');
dataDir_ERP_T1T2correct      = fullfile(baseDir,'ERP','T1T2correct\');
dataDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP','diff_T1correct\');
dataDir_ERP_diff_T1T2correct = fullfile(baseDir,'ERP','diff_T1T2correct\');
dataDir_CRP_main             = fullfile(baseDir,'CRP','main\');

% ======================= marker提取参数 ==================================
cued_lagval    = [12;15;18];
noncued_lagval = [22;25;28];
dtrespval      = [110 120];         % T1 和 T2 正确
strespval      = 150;
dtRespVal      = [110 210 120 220]; % T1 正确

%% 单目标双目标以及差异波
% --------------Single-target task----------------------------------------
for subn = 1:length(subnames)
    load(fullfile(dataDir_PreData, ['starj_' subnames{subn} '.mat']), 'starjdata');
    st_trial = find(ismember(starjdata.trialinfo(:,4), strespval));
    % ----------Realign to the onset of stimulus stream------------------
    cfg = [];
    cfg.trials = st_trial;
    segdata = ft_redefinetrial(cfg, starjdata);
    % --------------------Bandpass filter---------------------------------
    cfg = [];
    cfg.bpfilter = 'yes';
    cfg.bpfreq = [freqoi(1) freqoi(end)];
    segdata = ft_preprocessing(cfg, segdata);
    % ---------------------重新设置零点-----------------------------------
    for trl = 1:length(segdata.time)
        segdata.time{trl} =  segdata.time{trl} - segdata.trialinfo(trl,3);
    end
    % ------------------Set the time window-------------------------------
    cfg = [];
    cfg.toilim = timeoi;
    segdata = ft_redefinetrial(cfg, segdata);
    % ---------------rereference to TP 9/10-------------------------------
    cfg             = [];
    cfg.reref       = 'yes';
    cfg.refchannel  = {'TP9','TP10'};
    cfg.refmethod   = 'avg';
    cfg.channel     = {'all','-IO'};
    segdata         = ft_preprocessing(cfg, segdata);
    % --------------------ERP analysis------------------------------------
    cfg = [];
    sterfdata = ft_timelockanalysis(cfg, segdata);
    clear('segdata');
    % ---------------Optional: Baseline correction------------------------
    cfg = [];
    cfg.baseline = timebase; % [-0.2 0]
    sterfdata = ft_timelockbaseline(cfg, sterfdata);
    sterfdata.time(501) = 0;
    save(fullfile(destDir_ERP_ST, ['sterf_' subnames{subn} '.mat']), 'sterfdata');
    clear('sterfdata');
    clear('starjdata');
end

% -----------------------------------------------Dual-target task----------------------------------------------
for subn    = 1:length(subnames)
    load([dataDir_PreData 'dtarj_' subnames{subn} '.mat'], 'dtarjdata');   
    % ------------------------------------T1 correct and T2 correct or false----------------------------------------
    for lag = 1:length(connames_2)
        Cued_trial = []; NonCued_trial = [];
        for trln = 1:size(dtarjdata.trialinfo,1)
            if  ismember(dtarjdata.trialinfo(trln,6),cued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtRespVal)
                % dtarjdata.trialinfo(trln,6)是T2的marker，找出这个试次dtarjdata.trialinfo(trln,6)这列是不是在lag列的值中
                Cued_trial       = [Cued_trial trln];
            end
            if  ismember(dtarjdata.trialinfo(trln,6),noncued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtRespVal)
                NonCued_trial     = [NonCued_trial trln];
            end
        end
%     % -------------------------------------------T1 correct and T2 correct----------------------------------------------
%     for lag = 1:length(connames_2)
%         Cued_trial = []; NonCued_trial = [];
%         for trln = 1:size(dtarjdata.trialinfo,1)
%             if  ismember(dtarjdata.trialinfo(trln,6),cued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtrespval)
%                 % dtarjdata.trialinfo(trln,6)是T2的marker，找出这个试次dtarjdata.trialinfo(trln,6)这列是不是在lag列的值中
%                 Cued_trial       = [Cued_trial trln];
%             end
%             if  ismember(dtarjdata.trialinfo(trln,6),noncued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtrespval)
%                 NonCued_trial     = [NonCued_trial trln];
%             end
%         end
        for conn = 1:length(connames_1) % cue condition
            % Realign to the onset of stimulus stream
            cfg             = [];
            cfg.trials      = eval([connames_1{conn} '_trial']); % eval 是MATLAB中的一个函数，用于将字符串作为MATLAB代码执行
            % cfg.offset      = round(0 * dtarjdata.fsample);   % 向前偏移，使刺激对齐
            segdata         = ft_redefinetrial(cfg, dtarjdata);
            % ---------------------滤波----------------------------------
            cfg          = [];
            cfg.bpfilter = 'yes';
            cfg.bpfreq   = [freqoi(1) freqoi(end)];
            segdata      = ft_preprocessing(cfg, segdata);
            % -----------------重新设定零点 以T1为零点-------------------
            for trl = 1:length(segdata.time)
                segdata.time{trl} =  segdata.time{trl} - segdata.trialinfo(trl,5);
            end
            % ------------------set the timewindow-----------------------
            cfg          = [];
            cfg.toilim   = timeoi;
            segdata      = ft_redefinetrial(cfg, segdata);
            % ---------------rereference to TP 9/10----------------------
            cfg             = [];
            cfg.reref       = 'yes';
            cfg.refchannel  = {'TP9','TP10'};
            cfg.refmethod   = 'avg';
            cfg.channel     = {'all','-IO'};
            segdata         = ft_preprocessing(cfg, segdata);
            % ----------------------ERP analysis-------------------------
            cfg            = [];
            dterfdata      = ft_timelockanalysis(cfg, segdata);
            clear('segdata');
            % -----------------baseline correction-----------------------
            cfg            = [];
            cfg.baseline   = timebase; % [-0.2 0]
            dterfdata      = ft_timelockbaseline(cfg, dterfdata);
            
            dterfdata.time(501) = 0;
            % ----------------- T1正确的所有试次-------------------------
            dterfdatafile = [destDir_ERP_T1correct 'dterf_' subnames{subn} '_' ...
                             connames_1{conn} connames_2{lag} '.mat'];
%             % ----------------- T1 T2 都正确-----------------------------
%             dterfdatafile = [destDir_ERP_T1T2correct 'dterf_' subnames{subn} '_' ...
%                              connames_1{conn} connames_2{lag} '.mat'];
%             save(dterfdatafile, 'dterfdata');
            clear('dterfdata');
        end
    end
    clear('dtarjdata');   
end
% --------------------------Dual-Single-target task-----差异波以T1为零点----------------------------------------
for subn    = 1:length(subnames)
    load([dataDir_ERP_ST 'sterf_' subnames{subn} '.mat'], 'sterfdata');
    for lag   = 1:length(connames_2)
        for conn = 1:length(connames_1)
            % ------------- 加载双目标数据：T1正确的试次 ----------------
            load([dataDir_ERP_T1correct 'dterf_' subnames{subn} '_' ...
                 connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
%             % ------------- 加载双目标数据：T1T2都正确的试次 ------------
%             load([dataDir_ERP_T1T2correct 'dterf_' subnames{subn} '_' ...
%                  connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
            cfg = [];
            cfg.operation = 'x1 - x2';
            cfg.parameter = 'avg';  % 你可以根据需要选择 'avg'、'individual' 等
            ERP_differ = ft_math(cfg, dterfdata, sterfdata);
%             ERP_differ = dterfdata;
%             ERP_differ.avg = dterfdata.avg - sterfdata.avg;
            
            % 基线校正  这个在前面已经做过了
            % cfg          = [];
            % cfg.baseline   = timebase;
            % ERP_differ      = ft_timelockbaseline(cfg, ERP_differ);

            % ---------------- 保存结果：T1正确的试次 -------------------
            erfdatafile_differ = [destDir_ERP_diff_T1correct 'erf_differ_' ...
                                  subnames{subn} '_' connames_1{conn} ...
                                  connames_2{lag} '.mat'];
            % ---------------- 保存结果：T1T2都正确的试次 ---------------
%             erfdatafile_differ = [destDir_ERP_diff_T1T2correct 'erf_differ_' ...
%                                   subnames{subn} '_' connames_1{conn} ...
%                                   connames_2{lag} '.mat'];
%             save(erfdatafile_differ, 'ERP_differ');
            % cfg = [];
            % cfg.channel = 'Pz';  % 或指定通道，比如 'Pz'
            % ft_singleplotER(cfg, ERP_differ);
            clear('dterfdata')
            clear('ERP_differ');           
        end
    end
end