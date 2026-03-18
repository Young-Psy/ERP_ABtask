%% 代码注释
% 作者: [王志伟]
% 本代码提取注视点呈现期间的ERP，以用于基线校正
% 描述: 以注视点为零点，以[-1 2]时间段进行预处理，基线校正选取[0.8 1]这一时间窗口
% 此代码写于2026年1月6日，当前代码处理的数据仅针对于T1正确（T2正确/错误）的数据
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
t2time     = [0.219 0.519 0.819];   % T2 时间 (不同lag条件)
timeoi     = [-1 2];        % 感兴趣时间范围 (相对事件)
timeoi_cue = [-1 1];
timeoi_T1  = [-1 2.5];
timebase   = [0.8 1];

% --------------------- 频率参数 ------------------------------------------
freqoi      = [1 30];
halfwidth   = 0.055;
N2halfwidth = 0.03;

% ======================= 成分时间窗 ======================================
N2window  = [0.15 0.25];
P3window  = [0.3 0.6];        % P3 时间窗
P3awindow = [0.25 0.35];
% ================== 感兴趣电极 (ROI) =====================================
% ----------------------- P3 ----------------------------------------------
P3ROI = {'P3','P4','Pz','POz','PO3','PO4'}; 
% ----------------------- P3a ---------------------------------------------
P3aROI = { 'F1','F2','Fz' };
% ----------------------- N2 ----------------------------------------------
N2ROI   = {'PO3';'PO4';'PO7';'PO8';'POz';'O1';'O2';'Oz'};%ROI for N2   后部和目标检测相关
% -------------------------- CRP ------------------------------------------
CRPROI = { 'F1','Fz','F2','FC1','FCz','FC2','C1','Cz','C2','C5','O2',...
    'P07','CP5','C6','O1','CP6','PO8' };

% ======================= 条件与通道 ======================================
connames_1    = { 'Cued'; 'NonCued' };
connames_2    = { 'lag2'; 'lag5'; 'lag8' };
Chans_outlier = { 'IO'; 'TP9'; 'TP10' };

% ====================== 文件路径  ========================================
baseDir = 'W:\Exp\2025\EEGAB_dataAnalysis\';
% ------------------------ 输出数据路径 -----------------------------------
destDir_ERP_Fix_as_basline   = fullfile(baseDir,'ERP\Baseline_fix_based','Basedata\');
destDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_fix_based','ST\');
destDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_fix_based','T1correct\');
destDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_fix_based','diff_T1correct\');
destDir_ERP_DT_T1correct     = fullfile(baseDir,'ERP\Baseline_fix_based','DT_T1correct\');

%  ---------------------- 检查并创建文件夹 --------------------------------
if ~exist(destDir_ERP_Fix_as_basline,'dir'),   mkdir(destDir_ERP_Fix_as_basline); end
if ~exist(destDir_ERP_ST,'dir'),               mkdir(destDir_ERP_ST); end
if ~exist(destDir_ERP_T1correct,'dir'),        mkdir(destDir_ERP_T1correct); end
if ~exist(destDir_ERP_diff_T1correct,'dir'),   mkdir(destDir_ERP_diff_T1correct); end
if ~exist(destDir_ERP_DT_T1correct,'dir'),   mkdir(destDir_ERP_DT_T1correct); end
% -------------------------- 输入数据路径 ---------------------------------
dataDir_PreData              = fullfile(baseDir,'PreData\');
dataDir_ERP_Fix_as_baseline   = fullfile(baseDir,'ERP\Baseline_fix_based','Basedata\');
dataDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_fix_based','ST\');
dataDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_fix_based','T1correct\');
dataDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_fix_based','diff_T1correct\');
dataDir_ERP_DT_T1correct     = fullfile(baseDir,'ERP\Baseline_fix_based','DT_T1correct\');
% ======================= marker提取参数 ==================================
cued_lagval    = [12;15;18];
noncued_lagval = [22;25;28];
dtrespval      = [110 120];         % T1 和 T2 正确
strespval      = 150;
dtRespVal      = [110 210 120 220]; % T1 正确

%% =============== 提取基线校正参考值 注视点为零点 [0.8 1] =============
% ---------------------- 单目标 -------------------------------------------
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
    st_fix_erfdata = ft_timelockanalysis(cfg, segdata);
    clear('segdata');
    % ---------------Optional: Baseline correction ------------------------
    % ------- 这里不需要基线校正，当前是求这一时间窗的注视点的平均振幅 ----
    % cfg = [];
    % cfg.baseline = timebase; % [0 1]
    % sterfdata = ft_timelockbaseline(cfg, sterfdata);
    
    save(fullfile(destDir_ERP_Fix_as_basline, ['sterf_' subnames{subn} '.mat']), 'st_fix_erfdata');
    clear('st_fix_erfdata');
    clear('starjdata');
end

% ---------------------- 双目标 -------------------------------------------
for subn = 1:length(subnames)
    load([dataDir_PreData 'dtarj_' subnames{subn} '.mat'], 'dtarjdata');    
    for lag = 1:length(connames_2)
        % ----------------- T1正确 & T2正确或错误 ----------------------------
        Cued_trial = []; NonCued_trial = [];
        for trln = 1:size(dtarjdata.trialinfo,1)
            if ismember(dtarjdata.trialinfo(trln,6), cued_lagval(lag,:)) ...
               && ismember(dtarjdata.trialinfo(trln,8), dtRespVal)
                % dtarjdata.trialinfo(trln,6) 是 T2 marker
                Cued_trial = [Cued_trial trln];
            end
            if ismember(dtarjdata.trialinfo(trln,6), noncued_lagval(lag,:)) ...
               && ismember(dtarjdata.trialinfo(trln,8), dtRespVal)
                NonCued_trial = [NonCued_trial trln];
            end
        end
        for conn = 1:length(connames_1) 
            % -------Realign to the onset of stimulus stream --------------
            cfg             = [];
            cfg.trials      = eval([connames_1{conn} '_trial']);
            segdata         = ft_redefinetrial(cfg, dtarjdata);
            % ---------------------- 滤波 ---------------------------------
            cfg          = [];
            cfg.bpfilter = 'yes';
            cfg.bpfreq   = [freqoi(1) freqoi(end)];% [1 30]
            segdata      = ft_preprocessing(cfg, segdata);
            % ---------------- 重新设定零点 以注视点为零点 ----------------
            for trl = 1:length(segdata.time)
                segdata.time{trl} =  segdata.time{trl} - segdata.trialinfo(trl,3);
            end
            % ------------------ set the timewindow -----------------------
            cfg          = [];
            cfg.toilim   = timeoi;
            segdata      = ft_redefinetrial(cfg, segdata);
            % ---------------- rereference to TP9 / TP10 -----------------
            cfg             = [];
            cfg.reref       = 'yes';
            cfg.refchannel  = {'TP9','TP10'};
            cfg.refmethod   = 'avg';
            cfg.channel     = {'all','-IO'};
            segdata         = ft_preprocessing(cfg, segdata);
            % --------------------ERP analysis------------------------------------
            cfg = [];
            dt_fix_erfdata = ft_timelockanalysis(cfg, segdata);
            % ----------------- T1正确的所有试次-------------------------
            fixerfdatafile = [destDir_ERP_Fix_as_basline 'erf_baseline_' subnames{subn} '_' ...
                connames_1{conn} connames_2{lag} '.mat'];
            
            save(fixerfdatafile, 'dt_fix_erfdata');
            clear('segdata');
        end
    end
    clear('dtarjdata');   
end

 
%% ================== 重设零点 ======================================
% ----------------- 双目标：以T1为零点重新对齐 ----------------------------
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
        for conn = 1:length(connames_1) % cue condition
            % Realign to the onset of stimulus stream
            cfg             = [];
            cfg.trials      = eval([connames_1{conn} '_trial']); % eval 是MATLAB中的一个函数，用于将字符串作为MATLAB代码执行
            % cfg.offset      = round(0 * dtarjdata.fsample);   % 向前偏移，使刺激对齐
            DT_T1based_data         = ft_redefinetrial(cfg, dtarjdata);
            % ---------------------滤波----------------------------------
            cfg          = [];
            cfg.bpfilter = 'yes';
            cfg.bpfreq   = [freqoi(1) freqoi(end)];
            DT_T1based_data      = ft_preprocessing(cfg, DT_T1based_data);
            % -----------------重新设定零点 以T1为零点-------------------
            for trl = 1:length(DT_T1based_data.time)
                DT_T1based_data.time{trl} =  DT_T1based_data.time{trl} - DT_T1based_data.trialinfo(trl,5);
            end
            % ------------------set the timewindow-----------------------
            cfg          = [];
            cfg.toilim   = timeoi_T1;
            DT_T1based_data      = ft_redefinetrial(cfg, DT_T1based_data);
            % ---------------rereference to TP 9/10----------------------
            cfg             = [];
            cfg.reref       = 'yes';
            cfg.refchannel  = {'TP9','TP10'};
            cfg.refmethod   = 'avg';
            cfg.channel     = {'all','-IO'};
            DT_T1based_data         = ft_preprocessing(cfg, DT_T1based_data);
            % ----------------------ERP analysis-------------------------
            cfg            = [];
            dterfdata      = ft_timelockanalysis(cfg, DT_T1based_data);
            clear('DT_T1based_data');
            % -----------------baseline correction-------------------------
            % --- 现在先不做，当前处理是为了后续用注视点做基线校正 --------

            dterfdata.time(501) = 0;
            % ----------------- T1正确的所有试次-------------------------
            dterfdatafile = [destDir_ERP_T1correct 'dterf_' subnames{subn} '_' ...
                             connames_1{conn} connames_2{lag} '.mat'];
                         
            save(dterfdatafile, 'dterfdata');
            clear('dterfdata');
        end
    end
    clear('dtarjdata');   
end

% ----------------- 单目标：以T1为零点重新对齐 ----------------------------
for subn = 1:length(subnames)
    load(fullfile(dataDir_PreData, ['starj_' subnames{subn} '.mat']), 'starjdata');
    st_trial = find(ismember(starjdata.trialinfo(:,4), strespval));
    % ----------Realign to the onset of stimulus stream------------------
    cfg = [];
    cfg.trials = st_trial;
    ST_T1based_data = ft_redefinetrial(cfg, starjdata);
    % --------------------Bandpass filter---------------------------------
    cfg = [];
    cfg.bpfilter = 'yes';
    cfg.bpfreq = [freqoi(1) freqoi(end)];
    ST_T1based_data = ft_preprocessing(cfg, ST_T1based_data);
    % ---------------------重新设置零点-----------------------------------
    for trl = 1:length(ST_T1based_data.time)
        ST_T1based_data.time{trl} =  ST_T1based_data.time{trl} - ST_T1based_data.trialinfo(trl,3);
    end
    % ------------------Set the time window-------------------------------
    cfg = [];
    cfg.toilim = timeoi_T1;
    ST_T1based_data = ft_redefinetrial(cfg, ST_T1based_data);
    % ---------------rereference to TP 9/10-------------------------------
    cfg             = [];
    cfg.reref       = 'yes';
    cfg.refchannel  = {'TP9','TP10'};
    cfg.refmethod   = 'avg';
    cfg.channel     = {'all','-IO'};
    ST_T1based_data = ft_preprocessing(cfg, ST_T1based_data);
    % --------------------ERP analysis------------------------------------
    cfg = [];
    sterfdata = ft_timelockanalysis(cfg, ST_T1based_data);
    clear('ST_T1based_data');
    
    sterfdata.time(501) = 0;
    save(fullfile(destDir_ERP_ST, ['sterf_' subnames{subn} '.mat']), 'sterfdata');
    clear('sterfdata');
    clear('starjdata');
end


%% ======================= 基线校正 =================================
% =========================== 单目标 ======================================
ST_T1_data   = cell(length(subnames),1);
ST_Fix_data  = cell(length(subnames),1);
ST_Baseline  = cell(length(subnames),1);
ERP_ST_bc    = cell(length(subnames),1);
for subn    = 1:length(subnames)
    % --------------------- 提取单目标数据（未基线校正） ------------------
    load(fullfile(dataDir_ERP_ST, ['sterf_' subnames{subn} '.mat']), 'sterfdata');
    ST_T1_data{subn} = sterfdata;
    % --------- 提取单目标注视点数据（用于基线校正）（channel × time） ---
    load(fullfile(dataDir_ERP_Fix_as_baseline, ['sterf_' subnames{subn} '.mat']), 'st_fix_erfdata');
    ST_Fix_data{subn} = st_fix_erfdata;
    % -------------------- 提取 [0 1]的数据做基线 -------------------------
    ST_time_fix_baseline   = [dsearchn(ST_Fix_data{subn}.time',0) dsearchn(ST_Fix_data{subn}.time',1)];
    ST_Fix_data{subn}.time  = ST_Fix_data{subn}.time(1,ST_time_fix_baseline(1):ST_time_fix_baseline(end)); % 裁剪时间轴 0 ~ 0.8s
    ST_Fix_data{subn}.avg   = ST_Fix_data{subn}.avg(:,ST_time_fix_baseline(1):ST_time_fix_baseline(end)); % 裁剪数据
    
    % --------- 求基线值 channel × baseline mean 63×1 -------------------
    ST_Baseline{subn}   = mean(ST_Fix_data{subn}.avg,2);
    % --------------- 构建基线校正后的数据结构 ----------------------------
    ERP_ST_bc{subn} =   sterfdata;
    ERP_ST_bc{subn}.avg = ERP_ST_bc{subn}.avg - ST_Baseline{subn};  
end

% ============================ 双目标 =====================================
DT_T1_data   = cell(length(subnames),2,3);
DT_Fix_data  = cell(length(subnames),2,3);
DT_Baseline  = cell(length(subnames),2,3);
ERP_DT_bc    = cell(length(subnames),2,3);
for subn    = 1:length(subnames)
    for lag   = 1:length(connames_2)
        for conn = 1:length(connames_1)
            % --------------------- 提取双目标数据（未基线校正） ------------------
            load(fullfile(dataDir_ERP_T1correct, ['dterf_' subnames{subn} '_' ...
                connames_1{conn} connames_2{lag} '.mat']), 'dterfdata');
            DT_T1_data{subn,conn,lag} = dterfdata;
            % --------- 提取双目标注视点数据（用于基线校正）（channel × time） ---
            load([dataDir_ERP_Fix_as_baseline 'erf_baseline_' subnames{subn} '_' ...
                connames_1{conn} connames_2{lag} '.mat'], 'dt_fix_erfdata');
            DT_Fix_data{subn,conn,lag}  = dt_fix_erfdata;
            % -------------------- 提取 [0 1]的数据做基线 -------------------------
            DT_time_fix_baseline   = [dsearchn(DT_Fix_data{subn,conn,lag}.time',0) dsearchn(DT_Fix_data{subn,conn,lag}.time',1)];
            DT_Fix_data{subn,conn,lag}.time  = DT_Fix_data{subn,conn,lag}.time(1,DT_time_fix_baseline(1):DT_time_fix_baseline(end)); % 裁剪时间轴 0 ~ 0.8s
            DT_Fix_data{subn,conn,lag}.avg   = DT_Fix_data{subn,conn,lag}.avg(:,DT_time_fix_baseline(1):DT_time_fix_baseline(end)); % 裁剪数据
            
            % --------- 求基线值 channel × baseline mean 63×1 -------------------
            DT_Baseline{subn,conn,lag}   = mean(DT_Fix_data{subn,conn,lag}.avg,2);
            % --------------- 构建基线校正后的数据结构 ----------------------------
            ERP_DT_bc{subn,conn,lag} =   dterfdata;
            ERP_DT_bc{subn,conn,lag}.avg = ERP_DT_bc{subn,conn,lag}.avg - DT_Baseline{subn,conn,lag};
            dterfdata = ERP_DT_bc{subn,conn,lag};


            % ---------------- 保存结果：T1正确的试次 -------------------
            Data_ERP_DT_bc = [destDir_ERP_DT_T1correct 'dterf_' ...
                                  subnames{subn} '_' connames_1{conn} ...
                                  connames_2{lag} '.mat'];

            save(Data_ERP_DT_bc, 'dterfdata');
            clear('dterfdata');           
        end
    end
end

% ============================ 差异波 =====================================
ERP_diff_bc = cell(length(subnames),2,3);
for subn    = 1:length(subnames)
    for lag   = 1:length(connames_2)
        for conn = 1:length(connames_1)
            ERP_diff_bc{subn,conn,lag} = ERP_DT_bc{subn,conn,lag};
            ERP_diff_bc{subn,conn,lag}.avg = ERP_DT_bc{subn,conn,lag}.avg - ERP_ST_bc{subn}.avg;
            ERP_differ = ERP_diff_bc{subn,conn,lag};


            % ---------------- 保存结果：T1正确的试次 -------------------
            Data_ERP_diff_bc = [destDir_ERP_diff_T1correct 'erf_differ_' ...
                                  subnames{subn} '_' connames_1{conn} ...
                                  connames_2{lag} '.mat'];

            save(Data_ERP_diff_bc, 'ERP_differ');
            clear('ERP_differ');           
        end
    end
end