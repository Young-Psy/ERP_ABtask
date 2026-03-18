%% 基本参数设置
% ===================== 初始化环境 ========================================
clear vars; close all; clc; ft_defaults;

% ====================== 被试信息 =========================================
% S21：线索无用；S22: 时间紧迫，可以考虑排除
% 删除 S21 和 S22 后的被试集
subnames = { 'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11'; ...
             'S13';'S14';'S15';'S16';'S18';'S20';'S23';'S25';'S26';'S27'; ...
             'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36';'S37';'S38'};
                                                                                                                       
% 全部 32 名被试的数据集（备选）
% subnames = { 'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11'; ...
%              'S13';'S14';'S15';'S16';'S18';'S20';'S21';'S22';'S23';'S25'; ...
%              'S26';'S27';'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36'; ...
%              'S37';'S38' };

% ===================== 时间与频率参数 ====================================
% --------------------- 时间参数 ------------------------------------------
T1peristim = [0.5 2];
t2time     = [0.2 0.5 0.8];   % T2 时间 (不同lag条件)
timeoi     = [-1 2.5];        % 感兴趣时间范围 (相对事件)
timeoi_cue = [-1 1];
timebase   = [-0.2 0];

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
% P3ROI  = { 'FC3','FCz','FC4','C3','Cz','C4','CP3','CPz','CP4','P3','Pz','P4' };
P3ROI         = {'P3','P4','Pz','POz','PO3','PO4'}; 
% P3ROI         = {'P1','P2','CPz','CP1','CP2','Pz','C1','C2','Cz'}; 
% ----------------------- P3a ---------------------------------------------
P3aROI = { 'F1','F2','Fz' };
% ----------------------- N2 ----------------------------------------------
% N2ROI  = { 'PO3','PO4','POz' };   % ROI for N2
% N2ROI   = {'P3';'P4';'P5';'P6';'P7';'P8';'PO3';'PO4';'PO7';'PO8';'POz';'O1';'O2';'Oz'};%ROI for N2
N2ROI   = {'PO3';'PO4';'PO7';'PO8';'POz';'O1';'O2';'Oz'};%ROI for N2   后部和目标检测相关
% 有显著的 ROI: P3, P4, P5, P7, Oz
% -------------------------- CRP ------------------------------------------
CRPROI = { 'F1','Fz','F2','FC1','FCz','FC2','C1','Cz','C2','C5','O2',...
    'P07','CP5','C6','O1','CP6','PO8' }; % 听觉 AB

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
% for subn = 1:length(subnames)
%     load(fullfile(dataDir_PreData, ['starj_' subnames{subn} '.mat']), 'starjdata');
%     st_trial = find(ismember(starjdata.trialinfo(:,4), strespval));
%     % ----------Realign to the onset of stimulus stream------------------
%     cfg = [];
%     cfg.trials = st_trial;
%     segdata = ft_redefinetrial(cfg, starjdata);
%     % --------------------Bandpass filter---------------------------------
%     cfg = [];
%     cfg.bpfilter = 'yes';
%     cfg.bpfreq = [freqoi(1) freqoi(end)];
%     segdata = ft_preprocessing(cfg, segdata);
%     % ---------------------重新设置零点-----------------------------------
%     for trl = 1:length(segdata.time)
%         segdata.time{trl} =  segdata.time{trl} - segdata.trialinfo(trl,3);
%     end
%     % ------------------Set the time window-------------------------------
%     cfg = [];
%     cfg.toilim = timeoi;
%     segdata = ft_redefinetrial(cfg, segdata);
%     % ---------------rereference to TP 9/10-------------------------------
%     cfg             = [];
%     cfg.reref       = 'yes';
%     cfg.refchannel  = {'TP9','TP10'};
%     cfg.refmethod   = 'avg';
%     cfg.channel     = {'all','-IO'};
%     segdata         = ft_preprocessing(cfg, segdata);
%     % --------------------ERP analysis------------------------------------
%     cfg = [];
%     sterfdata = ft_timelockanalysis(cfg, segdata);
%     clear('segdata');
%     % ---------------Optional: Baseline correction------------------------
%     cfg = [];
%     cfg.baseline = timebase; % [-0.2 0]
%     sterfdata = ft_timelockbaseline(cfg, sterfdata);
%     sterfdata.time(501) = 0;
%     save(fullfile(destDir_ERP_ST, ['sterf_' subnames{subn} '.mat']), 'sterfdata');
%     clear('sterfdata');
%     clear('starjdata');
% end

% -----------------------------------------------Dual-target task----------------------------------------------
% for subn    = 1:length(subnames)
%     load([dataDir_PreData 'dtarj_' subnames{subn} '.mat'], 'dtarjdata');   
    % ------------------------------------T1 correct and T2 correct or false----------------------------------------
%     for lag = 1:length(connames_2)
%         Cued_trial = []; NonCued_trial = [];
%         for trln = 1:size(dtarjdata.trialinfo,1)
%             if  ismember(dtarjdata.trialinfo(trln,6),cued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtRespVal)
%                 % dtarjdata.trialinfo(trln,6)是T2的marker，找出这个试次dtarjdata.trialinfo(trln,6)这列是不是在lag列的值中
%                 Cued_trial       = [Cued_trial trln];
%             end
%             if  ismember(dtarjdata.trialinfo(trln,6),noncued_lagval(lag,:)) && ismember(dtarjdata.trialinfo(trln,8),dtRespVal)
%                 NonCued_trial     = [NonCued_trial trln];
%             end
%         end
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
%         for conn = 1:length(connames_1) % cue condition
%             % Realign to the onset of stimulus stream
%             cfg             = [];
%             cfg.trials      = eval([connames_1{conn} '_trial']); % eval 是MATLAB中的一个函数，用于将字符串作为MATLAB代码执行
%             % cfg.offset      = round(0 * dtarjdata.fsample);   % 向前偏移，使刺激对齐
%             segdata         = ft_redefinetrial(cfg, dtarjdata);
%             % ---------------------滤波----------------------------------
%             cfg          = [];
%             cfg.bpfilter = 'yes';
%             cfg.bpfreq   = [freqoi(1) freqoi(end)];
%             segdata      = ft_preprocessing(cfg, segdata);
%             % -----------------重新设定零点 以T1为零点-------------------
%             for trl = 1:length(segdata.time)
%                 segdata.time{trl} =  segdata.time{trl} - segdata.trialinfo(trl,5);
%             end
%             % ------------------set the timewindow-----------------------
%             cfg          = [];
%             cfg.toilim   = timeoi;
%             segdata      = ft_redefinetrial(cfg, segdata);
%             % ---------------rereference to TP 9/10----------------------
%             cfg             = [];
%             cfg.reref       = 'yes';
%             cfg.refchannel  = {'TP9','TP10'};
%             cfg.refmethod   = 'avg';
%             cfg.channel     = {'all','-IO'};
%             segdata         = ft_preprocessing(cfg, segdata);
%             % ----------------------ERP analysis-------------------------
%             cfg            = [];
%             dterfdata      = ft_timelockanalysis(cfg, segdata);
%             clear('segdata');
%             % -----------------baseline correction-----------------------
%             cfg            = [];
%             cfg.baseline   = timebase; % [-0.2 0]
%             dterfdata      = ft_timelockbaseline(cfg, dterfdata);
%             
%             dterfdata.time(501) = 0;
%             % ----------------- T1正确的所有试次-------------------------
%             dterfdatafile = [destdir_T1correct 'dterf_' subnames{subn} '_' ...
%                              connames_1{conn} connames_2{lag} '.mat'];
%             % ----------------- T1 T2 都正确-----------------------------
%             dterfdatafile = [destdir_T1T2correct 'dterf_' subnames{subn} '_' ...
%                              connames_1{conn} connames_2{lag} '.mat'];
%             save(dterfdatafile, 'dterfdata');
%             clear('dterfdata');
%         end
%     end
%     clear('dtarjdata');   
% end
% --------------------------Dual-Single-target task-----差异波以T1为零点----------------------------------------
% for subn    = 1:length(subnames)
%     load([dataDir_ERP_ST 'sterf_' subnames{subn} '.mat'], 'sterfdata');
%     for lag   = 1:length(connames_2)
%         for conn = 1:length(connames_1)
%             % ------------- 加载双目标数据：T1正确的试次 ----------------
%             load([datadir_T1correct 'dterf_' subnames{subn} '_' ...
%                  connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
%             % ------------- 加载双目标数据：T1T2都正确的试次 ------------
%             load([datadir_T1T2correct 'dterf_' subnames{subn} '_' ...
%                  connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
%             cfg = [];
%             cfg.operation = 'x1 - x2';
%             cfg.parameter = 'avg';  % 你可以根据需要选择 'avg'、'individual' 等
%             ERP_differ = ft_math(cfg, dterfdata, sterfdata);
% %             ERP_differ = dterfdata;
% %             ERP_differ.avg = dterfdata.avg - sterfdata.avg;
%             
%             % 基线校正  这个在前面已经做过了
%             % cfg          = [];
%             % cfg.baseline   = timebase;
%             % ERP_differ      = ft_timelockbaseline(cfg, ERP_differ);

%             % ---------------- 保存结果：T1正确的试次 -------------------
%             erfdatafile_differ = [destdir_differ_T1correct 'erf_differ_' ...
%                                   subnames{subn} '_' connames_1{conn} ...
%                                   connames_2{lag} '.mat'];
%             % ---------------- 保存结果：T1T2都正确的试次 ---------------
%             erfdatafile_differ = [destDir_ERP_diff_T1T2correct 'erf_differ_' ...
%                                   subnames{subn} '_' connames_1{conn} ...
%                                   connames_2{lag} '.mat'];
%             save(erfdatafile_differ, 'ERP_differ');
%             % cfg = [];
%             % cfg.channel = 'Pz';  % 或指定通道，比如 'Pz'
%             % ft_singleplotER(cfg, ERP_differ);
%             clear('dterfdata')
%             clear('ERP_differ');           
%         end
%     end
% end



%% extract erf results
% 主要关注T2，关注T2时，比较有线索和无线索N2和P3的差异
% 关注T1时，比较T2和T1的差异，来看注意资源投入到N2和P3的情况，然后可以再分条件进行比较
t1data     = cell(length(subnames),length(connames_2),length(connames_1));%subn/lag/cue
t2data     = cell(length(subnames),length(connames_2),length(connames_1));
t1subdata_N2  = cell(length(subnames),length(connames_2),length(connames_1));
t2subdata_N2  = cell(length(subnames),length(connames_2),length(connames_1));
t1subdata_P3  = cell(length(subnames),length(connames_2),length(connames_1));
t2subdata_P3  = cell(length(subnames),length(connames_2),length(connames_1));
t1subdata_P3a  = cell(length(subnames),length(connames_2),length(connames_1));
t2subdata_P3a  = cell(length(subnames),length(connames_2),length(connames_1));
N2_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
N2_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
N2_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
P3_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
P3_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
P3_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
P3a_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
P3a_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
P3a_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
sumdata    = cell(length(connames_2),length(connames_1),2);%lag/cue/target
sumsubdata_N2 = cell(length(connames_2),length(connames_1),2);
sumsubdata_P3 = cell(length(connames_2),length(connames_1),2);
sumsubdata_P3a = cell(length(connames_2),length(connames_1),2);
timeidx_N2    = zeros(length(connames_2),2);%lag/target
timeidx_P3    = zeros(length(connames_2),2);%lag/target
timeidx_P3a    = zeros(length(connames_2),2);%lag/target
t1stat_N2     = cell(1,length(connames_2)); t2stat_N2 = cell(1,length(connames_2));%1,lag
t1stat_P3     = cell(1,length(connames_2)); t2stat_P3 = cell(1,length(connames_2));%1,lag
t1stat_P3a     = cell(1,length(connames_2)); t2stat_P3a = cell(1,length(connames_2));%comparison/lag
% 原始波形
dtt1data     = cell(length(subnames),length(connames_2),length(connames_1));%subn/lag/cue
dtt2data     = cell(length(subnames),length(connames_2),length(connames_1));
dtt1subdata_N2  = cell(length(subnames),length(connames_2),length(connames_1));
dtt2subdata_N2  = cell(length(subnames),length(connames_2),length(connames_1));
dtt1subdata_P3  = cell(length(subnames),length(connames_2),length(connames_1));
dtt2subdata_P3  = cell(length(subnames),length(connames_2),length(connames_1));
dtN2_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
dtN2_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
dtN2_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
dtP3_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
dtP3_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
dtP3_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
dtsumdata    = cell(length(connames_2),length(connames_1),2);%lag/cue/target
dtsumsubdata_N2 = cell(length(connames_2),length(connames_1),2);
dtsumsubdata_P3 = cell(length(connames_2),length(connames_1),2);
dttimeidx_N2    = zeros(length(connames_2),2);%lag/target
dttimeidx_P3    = zeros(length(connames_2),2);%lag/target
dtt1stat_N2     = cell(1,length(connames_2)); dtt2stat_N2 = cell(1,length(connames_2));%comparison/lag
dtt1stat_P3     = cell(1,length(connames_2)); dtt2stat_P3 = cell(1,length(connames_2));%comparison/lag
% 单目标波形
stt1data     = cell(length(subnames),1,1);%subn/lag/cue
stt1subdata_N2  = cell(length(subnames),1,1);
stt1subdata_P3  = cell(length(subnames),1,1);
stN2_meanamp = zeros(length(subnames),1,1,1);%subn/lag/cue/target
stN2_latency = zeros(length(subnames),1,1,1);
stN2_maxamp  = zeros(length(subnames),1,1,1);
stP3_meanamp = zeros(length(subnames),1,1,1);%subn/lag/cue/target
stP3_latency = zeros(length(subnames),1,1,1);
stP3_maxamp  = zeros(length(subnames),1,1,1);
stsumdata    = cell(1,1,1);%lag/cue/target
stsumsubdata_N2 = cell(1,1,1);
stsumsubdata_P3 = cell(1,1,1);
sttimeidx_N2    = zeros(1,1);%lag/target
sttimeidx_P3    = zeros(1,1);%lag/target
stt1stat_N2     = cell(1,1); 
stt1stat_P3     = cell(1,1);
% %% 单目标
% for subn = 1:length(subnames)
%     load([dataDir_ERP_ST 'sterf_' subnames{subn} '.mat'], 'sterfdata')
%     % 单目标原始波形数据 
%     stchanidx_N2select = find(ismember(sterfdata.label,N2ROI)); 
%     stchanidx_P3select = find(ismember(sterfdata.label,P3ROI)); 
%     stt1data{subn,1,1} = sterfdata; stt1data{subn,1,1}.time  = stt1data{subn,1,1}.time; %
%     % 将数据对齐到 T1 时间点（从整体时间中减去 T1 的时间戳） 
%     sttimet1   = [dsearchn(stt1data{subn,1,1}.time',-0.2) dsearchn(stt1data{subn,1,1}.time',1.6)]; % 找出对齐后 0 ~ 0.8s区间的起止索引（用于裁剪） 
%     stt1data{subn,1,1}.time  = stt1data{subn,1,1}.time(1,sttimet1(1):sttimet1(end)); % 裁剪时间轴 0 ~0.8s 
%     stt1data{subn,1,1}.avg   = stt1data{subn,1,1}.avg(:,sttimet1(1):sttimet1(end)); % 裁剪数据
%     stt1subdata_N2{subn,1,1} = mean(stt1data{subn,1,1}.avg(stchanidx_N2select,1:901),1);
%     stt1subdata_P3{subn,1,1} = mean(stt1data{subn,1,1}.avg(stchanidx_P3select,1:901),1); 
%     sttimeidx1 = [dsearchn(stt1data{subn,1,1}.time',N2window(1)) dsearchn(stt1data{subn,1,1}.time',N2window(2))]; 
%     [~,stidmin]= min(stt1subdata_N2{subn,1,1}(1,sttimeidx1(1):sttimeidx1(end)));
%     stN2_latency(subn,1,1,1) = stt1data{subn,1,1}.time(sttimeidx1(1)+stidmin-1);
%     stN2_maxamp(subn,1,1,1)  = mean2(stt1subdata_N2{subn,1,1}(1,sttimeidx1(1)+stidmin-1));
%     sttimeidx2 = [dsearchn(stt1data{subn,1,1}.time',P3window(1)) dsearchn(stt1data{subn,1,1}.time',P3window(2))]; 
%     [~,stidmax]= max(stt1subdata_P3{subn,1,1}(1,sttimeidx2(1):sttimeidx2(end)));
%     stP3_latency(subn,1,1,1) = stt1data{subn,1,1}.time(sttimeidx2(1)+stidmax-1);
%     stP3_maxamp(subn,1,1,1)  = mean2(stt1subdata_P3{subn,1,1}(1,sttimeidx2(1)+stidmax-1));
%     clear('sterfdata');
% end
% cfg = []; 
% stsumdata{1,1,1} = ft_timelockgrandaverage(cfg,stt1data{:,1,1}); 
% stsumsubdata_N2{1,1,1} = cat(1,stt1subdata_N2{:,1,1}); 
% stsumsubdata_P3{1,1,1} = cat(1,dtt1subdata_P3{:,1,1}); 
% %% 原始波 
% for lag   = 1:length(connames_2)
%     for subn = 1:length(subnames)
%         for conn = 1:length(connames_1)
%             load([dataDir_ERP_T1T2correct 'dterf_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
% %             load([dataDir_ERP_T1correct 'dterf_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'dterfdata');
%             % 双目标原始波形数据 
%             dterfdata = rmfield(dterfdata,'dof'); % rmfield函数​​用于​​移除结构体字段 
%             dtchanidx_N2select = find(ismember(dterfdata.label,N2ROI)); 
%             dtchanidx_P3select = find(ismember(dterfdata.label,P3ROI)); % 以下是提取双目标原始波形的数据
%             dtt1data{subn,lag,conn}       = dterfdata;
%             dtt1data{subn,lag,conn}.time  = dtt1data{subn,lag,conn}.time;
%             % 将数据对齐到 T1 时间点（从整体时间中减去 T1 的时间戳） 
%             dttimet1   = [dsearchn(dtt1data{subn,lag,conn}.time',-0.2) dsearchn(dtt1data{subn,lag,conn}.time',0.8)]; % 找出对齐后 0 ~0.8s 区间的起止索引（用于裁剪） 
%             dtt1data{subn,lag,conn}.time  = dtt1data{subn,lag,conn}.time(1,dttimet1(1):dttimet1(end)); %裁剪时间轴 0 ~ 0.8s 
%             dtt1data{subn,lag,conn}.avg   = dtt1data{subn,lag,conn}.avg(:,dttimet1(1):dttimet1(end)); %裁剪数据
% %             dtt1subdata_N2{subn,lag,conn} = mean(dtt1data{subn,lag,conn}.avg(chanidx_N2select,dttimet1(1):dttimet1(end)),1);
% %             dtt1subdata_P3{subn,lag,conn} = mean(dtt1data{subn,lag,conn}.avg(chanidx_P3select,dttimet1(1):dttimet1(end)),1);
%             dtt1subdata_N2{subn,lag,conn} = mean(dtt1data{subn,lag,conn}.avg(dtchanidx_N2select,1:501),1);
%             dtt1subdata_P3{subn,lag,conn} = mean(dtt1data{subn,lag,conn}.avg(dtchanidx_P3select,1:501),1);
%             dttimeidx1 = [dsearchn(dtt1data{subn,lag,conn}.time',N2window(1)) dsearchn(dtt1data{subn,lag,conn}.time',N2window(2))];
%             [~,dtidmin]= min(dtt1subdata_N2{subn,lag,conn}(1,dttimeidx1(1):dttimeidx1(end)));
%             dtN2_latency(subn,lag,conn,1) = dtt1data{subn,lag,conn}.time(dttimeidx1(1)+dtidmin-1);
%             dtN2_maxamp(subn,lag,conn,1)  =  mean2(dtt1subdata_N2{subn,lag,conn}(1,dttimeidx1(1)+dtidmin-1));
%             dttimeidx2 = [dsearchn(dtt1data{subn,lag,conn}.time',P3window(1)) dsearchn(dtt1data{subn,lag,conn}.time',P3window(2))];
%             [~,dtidmax]= max(dtt1subdata_P3{subn,lag,conn}(1,dttimeidx2(1):dttimeidx2(end)));
%             dtP3_latency(subn,lag,conn,1) = dtt1data{subn,lag,conn}.time(dttimeidx2(1)+dtidmax-1);
%             dtP3_maxamp(subn,lag,conn,1)  = mean2(dtt1subdata_P3{subn,lag,conn}(1,dttimeidx2(1)+dtidmax-1));
%             
%             dtt2data{subn,lag,conn}       = dterfdata;
%             dtt2data{subn,lag,conn}.time  = dtt2data{subn,lag,conn}.time-t2time(lag);% %将数据对齐到T2时间点（从整体时间中减去T2的时间戳） 
%             % baseline correction 
%             cfg = []; cfg.baseline = timebase; 
%             dtt2data{subn,lag,conn}= ft_timelockbaseline(cfg, dtt2data{subn,lag,conn});
%             
%             dttimet2   = [dsearchn(dtt2data{subn,lag,conn}.time',-0.2) dsearchn(dtt2data{subn,lag,conn}.time',0.8)];
%             dtt2data{subn,lag,conn}.time  = dtt2data{subn,lag,conn}.time(1,dttimet2(1):dttimet2(end));
%             dtt2data{subn,lag,conn}.avg   = dtt2data{subn,lag,conn}.avg(:,dttimet2(1):dttimet2(end));
% %             dtt2subdata_N2{subn,lag,conn} = mean(dtt2data{subn,lag,conn}.avg(chanidx_N2select,dttimet2(1):dttimet2(end)),1);
% %             dtt2subdata_P3{subn,lag,conn} = mean(dtt2data{subn,lag,conn}.avg(chanidx_P3select,dttimet2(1):dttimet2(end)),1);
%             dtt2subdata_N2{subn,lag,conn} = mean(dtt2data{subn,lag,conn}.avg(dtchanidx_N2select,1:501),1);
%             dtt2subdata_P3{subn,lag,conn} = mean(dtt2data{subn,lag,conn}.avg(dtchanidx_P3select,1:501),1);
%             dttimeidx1 = [dsearchn(dtt2data{subn,lag,conn}.time',N2window(1))
%             dsearchn(dtt2data{subn,lag,conn}.time',N2window(2))];
%             [~,dtidmin]= min(dtt2subdata_N2{subn,lag,conn}(1,dttimeidx1(1):dttimeidx1(end)));
%             dtN2_latency(subn,lag,conn,2)  = dtt2data{subn,lag,conn}.time(dttimeidx1(1)+dtidmin-1);
%             dtN2_maxamp(subn,lag,conn,2)   = mean2(dtt2subdata_N2{subn,lag,conn}(1,dttimeidx1(1)+dtidmin-1));
%             dttimeidx2 = [dsearchn(dtt2data{subn,lag,conn}.time',P3window(1)) dsearchn(dtt2data{subn,lag,conn}.time',P3window(2))];
%             [~,dtidmax]= max(dtt2subdata_P3{subn,lag,conn}(1,dttimeidx2(1):dttimeidx2(end)));
%             dtP3_latency(subn,lag,conn,2)  = dtt2data{subn,lag,conn}.time(dttimeidx2(1)+dtidmax-1);
%             dtP3_maxamp(subn,lag,conn,2)   = mean2(dtt2subdata_P3{subn,lag,conn}(1,dttimeidx2(1)+dtidmax-1));
%             clear('dterfdata');
%         end
%     end
%     cfg = []; 
%     for conn = 1:length(connames_1)
%         % 使用 FieldTrip 的 ft_timelockgrandaverage 计算每个条件下的平均 ERP。 
%         % 同时拼接所有被试的 ROI 波形，便于后面计算平均振幅。 
%         dtsumdata{lag,conn,1} = ft_timelockgrandaverage(cfg,dtt1data{:,lag,conn});
%         dtsumdata{lag,conn,2} = ft_timelockgrandaverage(cfg,dtt2data{:,lag,conn});
%         dtsumsubdata_N2{lag,conn,1} = cat(1,dtt1subdata_N2{:,lag,conn});
%         dtsumsubdata_N2{lag,conn,2} = cat(1,dtt2subdata_N2{:,lag,conn});
%         dtsumsubdata_P3{lag,conn,1} = cat(1,dtt1subdata_P3{:,lag,conn});
%         dtsumsubdata_P3{lag,conn,2} = cat(1,dtt2subdata_P3{:,lag,conn});
%     end
%     
%     % sumdata{lag,cue,target} 
%     dttimeidx1    = [dsearchn(dtsumdata{lag,1,1}.time',N2window(1))
%     dsearchn(dtsumdata{lag,1,1}.time',N2window(end))]; 
%     [~,dtidmin]   = min(mean(dtsumsubdata_N2{lag,1,1}(:,dttimeidx1(1):dttimeidx1(end)),1));
%     %identify P3 peak in correct conditions 
%     dttimeidx_N2(lag,1) = dtsumdata{lag,1,1}.time(dttimeidx1(1)+ dtidmin - 1); 
%     dttimeidx2    = [dsearchn(dtsumdata{lag,1,1}.time',P3window(1)) dsearchn(dtsumdata{lag,1,1}.time',P3window(end))]; 
%     [~,dtidmax]   = max(mean(dtsumsubdata_P3{lag,1,1}(:,dttimeidx2(1):dttimeidx2(end)),1));
%     %identify P3 peak in correct conditions 
%     dttimeidx_P3(lag,1) = dtsumdata{lag,1,1}.time(dttimeidx2(1)+ dtidmax - 1);
%     
%     dttimeidx3    = [dsearchn(dtsumdata{lag,1,2}.time',N2window(1))
%     dsearchn(dtsumdata{lag,1,2}.time',N2window(end))]; 
%     [~,dtidmin]   = min(mean(sumsubdata_N2{lag,1,2}(:,dttimeidx3(1):dttimeidx3(end)),1));
%     %identify P3 peak in correct conditions 
%     dttimeidx_N2(lag,2) = dtsumdata{lag,1,2}.time(dttimeidx3(1)+ dtidmin - 1); 
%     dttimeidx4    = [dsearchn(dtsumdata{lag,1,2}.time',P3window(1)) dsearchn(dtsumdata{lag,1,2}.time',P3window(end))]; 
%     [~,dtidmax]   = max(mean(dtsumsubdata_P3{lag,1,2}(:,dttimeidx4(1):dttimeidx4(end)),1));
%     %identify P3 peak in correct conditions 
%     dttimeidx_P3(lag,2) = dtsumdata{lag,1,2}.time(dttimeidx4(1)+ dtidmax - 1);
%     
%     % 平均振幅计算 
%     dttimerange1_N2  = [dsearchn(dtsumdata{lag,1,1}.time',dttimeidx_N2(lag,1)-N2halfwidth) dsearchn(dtsumdata{lag,1,1}.time',dttimeidx_N2(lag,1)+N2halfwidth)];
%     dttimerange2_N2  = [dsearchn(dtsumdata{lag,1,2}.time',dttimeidx_N2(lag,2)-N2halfwidth) dsearchn(dtsumdata{lag,1,2}.time',dttimeidx_N2(lag,2)+N2halfwidth)];
%     dttimerange1_P3  = [dsearchn(dtsumdata{lag,1,1}.time',dttimeidx_P3(lag,1)-halfwidth) dsearchn(dtsumdata{lag,1,1}.time',dttimeidx_P3(lag,1)+halfwidth)];
%     dttimerange2_P3  = [dsearchn(dtsumdata{lag,1,2}.time',dttimeidx_P3(lag,2)-halfwidth) dsearchn(dtsumdata{lag,1,2}.time',dttimeidx_P3(lag,2)+halfwidth)]; 
%     % 这里计算的是有线索的时间范围，但是底下算p3_meanamp的时候有线索和无线索都用的这个时间范围。 
%     for subn = 1:length(subnames)
%         for conn  = 1:length(connames_1)
%             dtN2_meanamp(subn,lag,conn,1) = mean2(dtt1subdata_N2{subn,lag,conn}(1,dttimerange1_N2(1):dttimerange1_N2(end)));
%             dtN2_meanamp(subn,lag,conn,2) = mean2(dtt2subdata_N2{subn,lag,conn}(1,dttimerange2_N2(1):dttimerange2_N2(end)));
%             dtP3_meanamp(subn,lag,conn,1) = mean2(dtt1subdata_P3{subn,lag,conn}(1,dttimerange1_P3(1):dttimerange1_P3(end)));
%             dtP3_meanamp(subn,lag,conn,2) = mean2(dtt2subdata_P3{subn,lag,conn}(1,dttimerange2_P3(1):dttimerange2_P3(end)));
%         end
%     end
% end
%% ======================================  差异波 只看T2，因为这里T1的erp被减掉了  ============================================ 
%  =====================================================================================================================================
for lag   = 1:length(connames_2)
    for subn = 1:length(subnames)
        for conn = 1:length(connames_1)
            load([dataDir_ERP_diff_T1T2correct 'erf_differ_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'ERP_differ'); % 双目标差异波形_T1T2都正确
            % load([dataDir_ERP_diff_T1correct 'erf_differ_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'ERP_differ'); % 双目标差异波形_T1正确
            chanidx_N2select = find(ismember(ERP_differ.label,N2ROI));
            chanidx_P3select = find(ismember(ERP_differ.label,P3ROI));
            chanidx_P3aselect = find(ismember(ERP_differ.label,P3aROI));
 
            % T1
            t1data{subn,lag,conn}       = ERP_differ;
            t1data{subn,lag,conn}.time  = t1data{subn,lag,conn}.time; % 将数据对齐到 T1 时间点（从整体时间中减去 T1 的时间戳）
            timet1   = [dsearchn(t1data{subn,lag,conn}.time',-0.2) dsearchn(t1data{subn,lag,conn}.time',0.8)]; % 找出对齐后 0 ~ 0.8s 区间的起止索引（用于裁剪）
            % dsearchn 是 MATLAB 中的一个函数，用于在给定的一组点中找到与查询点最近的点。它的主要用途是最近邻搜索，通常用于处理高维数据。
            % time' 的作用是将 t1data{subn,lag,conn}.time 从列向量转置为行向量
            t1data{subn,lag,conn}.time  = t1data{subn,lag,conn}.time(1,timet1(1):timet1(end)); % 裁剪时间轴 0 ~ 0.8s
            t1data{subn,lag,conn}.avg   = t1data{subn,lag,conn}.avg(:,timet1(1):timet1(end)); % 裁剪数据
            t1subdata_N2{subn,lag,conn} = mean(t1data{subn,lag,conn}.avg(chanidx_N2select,1:501),1);
            t1subdata_P3{subn,lag,conn} = mean(t1data{subn,lag,conn}.avg(chanidx_P3select,1:501),1);
            t1subdata_P3a{subn,lag,conn}= mean(t1data{subn,lag,conn}.avg(chanidx_P3aselect,1:501),1);
            
            timet1idx1 = [dsearchn(t1data{subn,lag,conn}.time',N2window(1)) dsearchn(t1data{subn,lag,conn}.time',N2window(2))];
            [~,idmint1]= min(t1subdata_N2{subn,lag,conn}(1,timet1idx1(1):timet1idx1(end)));
            N2_latency(subn,lag,conn,1) = t1data{subn,lag,conn}.time(timet1idx1(1)+idmint1-1);
            N2_maxamp(subn,lag,conn,1)  = mean2(t1subdata_N2{subn,lag,conn}(1,timet1idx1(1)+idmint1-1));
            
            timet1idx2 = [dsearchn(t1data{subn,lag,conn}.time',P3window(1)) dsearchn(t1data{subn,lag,conn}.time',P3window(2))];
            [~,idmaxt1]= max(t1subdata_P3{subn,lag,conn}(1,timet1idx2(1):timet1idx2(end)));
            P3_latency(subn,lag,conn,1) = t1data{subn,lag,conn}.time(timet1idx2(1)+idmaxt1-1);
            P3_maxamp(subn,lag,conn,1)  = mean2(t1subdata_P3{subn,lag,conn}(1,timet1idx2(1)+idmaxt1-1));
             
            timeidx2at1 = [dsearchn(t1data{subn,lag,conn}.time',P3awindow(1)) dsearchn(t1data{subn,lag,conn}.time',P3awindow(2))];
            [~,idmaxat1]= max(t1subdata_P3a{subn,lag,conn}(1,timeidx2at1(1):timeidx2at1(end)));
            P3a_latency(subn,lag,conn,1)       = t1data{subn,lag,conn}.time(timeidx2at1(1)+idmaxat1-1);
            P3a_maxamp(subn,lag,conn,1)        = mean2(t1subdata_P3a{subn,lag,conn}(1,timeidx2at1(1)+idmaxat1-1));
                      
            % ========================= T2 ================================
            % --- 差异波是以T1为零点，[-200ms 0ms]的时间窗口校正 ----------
            t2data{subn,lag,conn}       = ERP_differ;
            t2data{subn,lag,conn}.time  = t2data{subn,lag,conn}.time-t2time(lag);% 将数据对齐到T2时间点（从整体时间中减去T2的时间戳）
            
            timet2   = [dsearchn(t2data{subn,lag,conn}.time',-0.2) dsearchn(t2data{subn,lag,conn}.time',0.8)];
            t2data{subn,lag,conn}.time  = t2data{subn,lag,conn}.time(1,timet2(1):timet2(end));
            t2data{subn,lag,conn}.avg   = t2data{subn,lag,conn}.avg(:,timet2(1):timet2(end));
            
            t2subdata_N2{subn,lag,conn} = mean(t2data{subn,lag,conn}.avg(chanidx_N2select,1:501),1);
            t2subdata_P3{subn,lag,conn} = mean(t2data{subn,lag,conn}.avg(chanidx_P3select,1:501),1);
            t2subdata_P3a{subn,lag,conn} = mean(t2data{subn,lag,conn}.avg(chanidx_P3aselect,1:501),1);
            
            timet2idx1 = [dsearchn(t2data{subn,lag,conn}.time',N2window(1)) dsearchn(t2data{subn,lag,conn}.time',N2window(2))];
            [~,idmint2]= min(t2subdata_N2{subn,lag,conn}(1,timet2idx1(1):timet2idx1(end)));
            N2_latency(subn,lag,conn,2)  = t2data{subn,lag,conn}.time(timet2idx1(1)+idmint2-1);
            N2_maxamp(subn,lag,conn,2)   = mean2(t2subdata_N2{subn,lag,conn}(1,timet2idx1(1)+idmint2-1));
            
            timet2idx2 = [dsearchn(t2data{subn,lag,conn}.time',P3window(1)) dsearchn(t2data{subn,lag,conn}.time',P3window(2))];
            [~,idmaxt2]= max(t2subdata_P3{subn,lag,conn}(1,timet2idx2(1):timet2idx2(end)));
            P3_latency(subn,lag,conn,2)  = t2data{subn,lag,conn}.time(timet2idx2(1)+idmaxt2-1);
            P3_maxamp(subn,lag,conn,2)   = mean2(t2subdata_P3{subn,lag,conn}(1,timet2idx2(1)+idmaxt2-1));
            
            timet2idx2a = [dsearchn(t2data{subn,lag,conn}.time',P3awindow(1)) dsearchn(t2data{subn,lag,conn}.time',P3awindow(2))];
            [~,idmaxat2]= max(t2subdata_P3a{subn,lag,conn}(1,timet2idx2a(1):timet2idx2a(end)));
            P3a_latency(subn,lag,conn,2)  = t2data{subn,lag,conn}.time(timet2idx2a(1)+idmaxat2-1);
            P3a_maxamp(subn,lag,conn,2)   = mean2(t2subdata_P3a{subn,lag,conn}(1,timet2idx2a(1)+idmaxat2-1));
            clear('ERP_differ');
        end
    end
    cfg = [];
    for conn = 1:length(connames_1)
        sumdata{lag,conn,1} = ft_timelockgrandaverage(cfg,t1data{:,lag,conn});
        sumdata{lag,conn,2} = ft_timelockgrandaverage(cfg,t2data{:,lag,conn});
        
        sumsubdata_N2{lag,conn,1} = cat(1,t1subdata_N2{:,lag,conn});
        sumsubdata_N2{lag,conn,2} = cat(1,t2subdata_N2{:,lag,conn});
        sumsubdata_P3{lag,conn,1} = cat(1,t1subdata_P3{:,lag,conn});
        sumsubdata_P3{lag,conn,2} = cat(1,t2subdata_P3{:,lag,conn});
        sumsubdata_P3a{lag,conn,1} = cat(1,t1subdata_P3a{:,lag,conn});
        sumsubdata_P3a{lag,conn,2} = cat(1,t2subdata_P3a{:,lag,conn});
        % 使用 FieldTrip 的 ft_timelockgrandaverage 计算每个条件下的平均 ERP。
        % 同时拼接所有被试的 ROI 波形，便于后面计算平均振幅。
    end
    
    % sumdata{lag,cue,target}_T1
    timeidx1    = [dsearchn(sumdata{lag,1,1}.time',N2window(1)) dsearchn(sumdata{lag,1,1}.time',N2window(end))];
    [~,idmin]   = min(mean(sumsubdata_N2{lag,1,1}(:,timeidx1(1):timeidx1(end)),1));%identify N2 peak in correct conditions
    timeidx_N2(lag,1) = sumdata{lag,1,1}.time(timeidx1(1)+ idmin - 1);
    
    timeidx2    = [dsearchn(sumdata{lag,1,1}.time',P3window(1)) dsearchn(sumdata{lag,1,1}.time',P3window(end))];
    [~,idmax]   = max(mean(sumsubdata_P3{lag,1,1}(:,timeidx2(1):timeidx2(end)),1));%identify P3 peak in correct conditions
    timeidx_P3(lag,1) = sumdata{lag,1,1}.time(timeidx2(1)+ idmax - 1);
    
    timeidx2a    = [dsearchn(sumdata{lag,1,1}.time',P3awindow(1)) dsearchn(sumdata{lag,1,1}.time',P3awindow(end))];
    [~,idmaxa]   = max(mean(sumsubdata_P3a{lag,1,1}(:,timeidx2a(1):timeidx2a(end)),1));%identify P3a peak in correct conditions
    timeidx_P3a(lag,1) = sumdata{lag,1,1}.time(timeidx2a(1)+ idmaxa - 1);
     % sumdata{lag,cue,target}_T2
    timeidx3    = [dsearchn(sumdata{lag,1,2}.time',N2window(1)) dsearchn(sumdata{lag,1,2}.time',N2window(end))];
    [~,idmin]   = min(mean(sumsubdata_N2{lag,1,2}(:,timeidx3(1):timeidx3(end)),1));%identify N2 peak in correct conditions
    timeidx_N2(lag,2) = sumdata{lag,1,2}.time(timeidx3(1)+ idmin - 1);
    
    timeidx4    = [dsearchn(sumdata{lag,1,2}.time',P3window(1)) dsearchn(sumdata{lag,1,2}.time',P3window(end))];
    [~,idmax]   = max(mean(sumsubdata_P3{lag,1,2}(:,timeidx4(1):timeidx4(end)),1));%identify P3 peak in correct conditions
    timeidx_P3(lag,2) = sumdata{lag,1,2}.time(timeidx4(1)+ idmax - 1);
    
    timeidx4a    = [dsearchn(sumdata{lag,1,2}.time',P3awindow(1)) dsearchn(sumdata{lag,1,2}.time',P3awindow(end))];
    [~,idmaxa]   = max(mean(sumsubdata_P3a{lag,1,2}(:,timeidx4a(1):timeidx4a(end)),1));%identify P3 peak in correct conditions
    timeidx_P3a(lag,2) = sumdata{lag,1,2}.time(timeidx4a(1)+ idmaxa - 1);
    
    % 平均振幅计算
    timerange1_N2  = [dsearchn(sumdata{lag,1,1}.time',timeidx_N2(lag,1)-N2halfwidth) dsearchn(sumdata{lag,1,1}.time',timeidx_N2(lag,1)+N2halfwidth)];
    timerange2_N2  = [dsearchn(sumdata{lag,1,2}.time',timeidx_N2(lag,2)-N2halfwidth) dsearchn(sumdata{lag,1,2}.time',timeidx_N2(lag,2)+N2halfwidth)];
    timerange1_P3  = [dsearchn(sumdata{lag,1,1}.time',timeidx_P3(lag,1)-halfwidth) dsearchn(sumdata{lag,1,1}.time',timeidx_P3(lag,1)+halfwidth)];
    timerange2_P3  = [dsearchn(sumdata{lag,1,2}.time',timeidx_P3(lag,2)-halfwidth) dsearchn(sumdata{lag,1,2}.time',timeidx_P3(lag,2)+halfwidth)];% ！！
    timerange1_P3a  = [dsearchn(sumdata{lag,1,1}.time',timeidx_P3a(lag,1)-halfwidth) dsearchn(sumdata{lag,1,1}.time',timeidx_P3a(lag,1)+halfwidth)];
    timerange2_P3a  = [dsearchn(sumdata{lag,1,2}.time',timeidx_P3a(lag,2)-halfwidth) dsearchn(sumdata{lag,1,2}.time',timeidx_P3a(lag,2)+halfwidth)];
    % 这里计算的是有线索的时间范围，但是底下算p3_meanamp的时候有线索和无线索都用的这个时间范围。
    for subn = 1:length(subnames)
        for conn  = 1:length(connames_1)
            N2_meanamp(subn,lag,conn,1) = mean2(t1subdata_N2{subn,lag,conn}(1,timerange1_N2(1):timerange1_N2(end)));
            % mean2 是一个用于计算'矩阵所有元素的平均值'的函数。它的作用是对矩阵中的所有值求和，然后除以矩阵中元素的总数，得到一个标量值
            N2_meanamp(subn,lag,conn,2) = mean2(t2subdata_N2{subn,lag,conn}(1,timerange2_N2(1):timerange2_N2(end)));
            P3_meanamp(subn,lag,conn,1) = mean2(t1subdata_P3{subn,lag,conn}(1,timerange1_P3(1):timerange1_P3(end)));
            P3_meanamp(subn,lag,conn,2) = mean2(t2subdata_P3{subn,lag,conn}(1,timerange2_P3(1):timerange2_P3(end)));
            P3a_meanamp(subn,lag,conn,1) = mean2(t1subdata_P3a{subn,lag,conn}(1,timerange1_P3a(1):timerange1_P3a(end)));
            P3a_meanamp(subn,lag,conn,2) = mean2(t2subdata_P3a{subn,lag,conn}(1,timerange2_P3a(1):timerange2_P3a(end)));
        end
    end
end

%% 统计分析及可视化
% =============================================================================================
% ----------------------------------------  N2  -----------------------------------------------
% =============================================================================================
N2halfwidth  =0.03;
for lag = 1:length(connames_2)
    cfg                = []; 
    cfg.channel        = N2ROI;
    cfg.avgoverchan    = 'yes';
    cfg.parameter      = 'avg';
    cfg.method         = 'analytic';
    cfg.statistic      = 'ft_statfun_depsamplesT';
    cfg.alpha          = 0.05;
    cfg.computecritval = 'yes';
    cfg.correctm       = 'no';
    Nsub               = length(subnames);
    cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
    cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
    cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable
    cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
    cfg.avgovertime         = 'yes';

%     % T1 ERP
%     cfg.latency     = [timeidx_N2(lag,1)-N2halfwidth timeidx_N2(lag,1)+N2halfwidth];
%     t1stat_N2{1,lag}   = ft_timelockstatistics(cfg,t1data{:,lag,1},t1data{:,lag,2}); 
%     figure;
%     shadedErrorBar(sumdata{lag,1,1}.time,mean(sumsubdata_N2{lag,1,1},1),std(sumsubdata_N2{lag,1,1})/sqrt(size(sumsubdata_N2{lag,1,1},1)), 'lineprops', 'r');
%     hold on
%     shadedErrorBar(sumdata{lag,2,1}.time,mean(sumsubdata_N2{lag,2,1},1),std(sumsubdata_N2{lag,2,1})/sqrt(size(sumsubdata_N2{lag,2,1},1)), 'lineprops', 'b');
%     set(gca,'ylim',[-4 4]);
%     ax = gca;
%     hold on
%     rectangle('position',[timeidx_N2(lag,1)-N2halfwidth,ax.YLim(1),N2halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1); 
%     title(['mean ' N2ROI{:} ' ' connames_2{lag} ' T1']);
%     if t1stat_N2{1,lag}.prob <= 0.1
%        text(t1stat_N2{1,lag}.time,3,num2str(round(t1stat_N2{1,lag}.prob,3))) 
%     end 
%     % topographic map
%     cfg          = [];
%     sumdata_t1   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,1});
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = [timeidx_N2(lag,1)-N2halfwidth timeidx_N2(lag,1)+N2halfwidth];
%     cfg.zlim     = [-2 2];
%     cfg.fontsize = 6;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'no';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     figure;
%     ft_topoplotER(cfg,sumdata_t1); 
%     title(['N2 ' connames_2{lag} ' T1']);


    % T2 ERP
    cfg.latency        = [timeidx_N2(lag,2)-N2halfwidth timeidx_N2(lag,2)+N2halfwidth];
    t2stat_N2{1,lag}   = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
    figure;
    shadedErrorBar(sumdata{lag,1,2}.time,mean(sumsubdata_N2{lag,1,2},1),std(sumsubdata_N2{lag,1,2})/sqrt(size(sumsubdata_N2{lag,1,2},1)), 'lineprops', {'r', 'linewidth', 1.5});
    hold on
    shadedErrorBar(sumdata{lag,2,2}.time,mean(sumsubdata_N2{lag,2,2},1),std(sumsubdata_N2{lag,2,2})/sqrt(size(sumsubdata_N2{lag,2,2},1)), 'lineprops',{'b', 'linewidth', 1.5});
    set(gca,'ylim',[-3 3],'xlim',[-0.2 0.8]);   
    ax = gca;
    hold on
    rectangle('position',[timeidx_N2(lag,2)-N2halfwidth,ax.YLim(1),N2halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1);
    title(['N2  ' 'ROI:' N2ROI{:} ' ' connames_2{lag} ' T2']);
    legend('Cued', 'Noncued', 'Box', 'off');
    if t2stat_N2{1,lag}.prob <= 0.1
       text(t2stat_N2{1,lag}.time,3,num2str(round(t2stat_N2{1,lag}.prob,3))) 
    end
    % ----------------  topographic map --------------------------------
    cfg          = [];
    sumdata_t2   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,2});
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = [timeidx_N2(lag,2)-N2halfwidth timeidx_N2(lag,2)+N2halfwidth];
    cfg.zlim     = [-2 2];
    cfg.fontsize = 6;
    cfg.marker   = 'on';
    cfg.colorbar = 'no';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    figure;
    ft_topoplotER(cfg,sumdata_t2);
    title(['N2 ' connames_2{lag} ' T2']);
end
% ===== plot lag condition 所有通道的地形图 =============================================
% ===== 找出各条件下在 N2 时段内哪些脑电通道（electrode/channel）表现出统计显著差异======
% ===== 以拓扑图（topoplot）形式可视化这些差异，并在图中标记显著通道。===================
% ===================================== N2 ==============================================
for lag  = 1:length(connames_2)
    cfg                = [];
    cfg.channel        = 'all';
    cfg.avgoverchan    = 'no';  % 设置不对通道进行平均
    cfg.parameter      = 'avg';
    cfg.method         = 'analytic';
    cfg.statistic      = 'ft_statfun_depsamplesT';
    cfg.alpha          = 0.05;
    cfg.computecritval = 'yes'; % 设置计算临界值
    cfg.correctm       = 'no';
    Nsub               = length(subnames);
    cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
    cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
    cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable
    cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
    cfg.avgovertime         = 'yes';     % 设置对时间进行平均
    cfg.latency             = [timeidx_N2(lag,2)-N2halfwidth timeidx_N2(lag,2)+N2halfwidth];
    t2stat_N2{1,lag}        = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
    % ----------------  找到显著通道  -----------------------------------
    sigchanN2 = t2stat_N2{1,lag}.label(t2stat_N2{1,lag}.mask);
    
    cfg             = [];
    cfg.parameter   = 'stat';
    cfg.channel     = 'all';
%     cfg.interactive = 'no'; % 禁用交互功能
    cfg.zlim        = [-3 3];
    cfg.fontsize    = 6;
    cfg.marker      = 'on';
    cfg.colorbar    = 'no';
    cfg.colormap    = jet(32); 
    %     cfg.colormap  = colormap(jet(32));
    cfg.layout      = 'myexp.mat';
    
    % ------------------ 添加以下两行标记显著通道 -------------------------
    cfg.highlight          = 'on';
    cfg.highlightchannel   = sigchanN2;
    cfg.highlightcolor     = [0 0 0];    % 黑色
    cfg.highlightsymbol    = '.';        % 使用点
    cfg.highlightsize      = 25;         % 点的大小，可调
    
    %     t1stat{1,conn}.stat(t2stat{1,lag}.mask==0)=0;
    t2stat_N2{1,lag}.stat(t2stat_N2{1,lag}.mask == 0) = 0; % 非显著区域设为0
    ft_topoplotER(cfg,t2stat_N2{1,lag});
    title([connames_2{lag} ' ' 'N2 T2']);
end

% =============================================================================================
% ----------------------------------------  P3  -----------------------------------------------
% =============================================================================================
% halfwidth     = 0.065;
for lag = 1:length(connames_2)
    cfg             = []; 
    cfg.channel     = P3ROI;
%     cfg.channel     = 'all';
    cfg.avgoverchan = 'yes';
    cfg.parameter   = 'avg';
    cfg.method      = 'analytic';
    cfg.statistic   = 'ft_statfun_depsamplesT';
    cfg.alpha       = 0.05;
    cfg.computecritval = 'yes';
    cfg.correctm    = 'no';
    Nsub            = length(subnames);
    cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
    cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
    cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable(线索条件)
    cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
    cfg.avgovertime = 'yes';

%     % --------------------  T1 ERP  -------------------------------------
%     cfg.latency     = [timeidx_P3(lag,1)-halfwidth timeidx_P3(lag,1)+halfwidth];
%     t1stat_P3{1,lag}   = ft_timelockstatistics(cfg,t1data{:,lag,1},t1data{:,lag,2}); 
%     figure;
%     shadedErrorBar(sumdata{lag,1,1}.time,mean(sumsubdata_P3{lag,1,1},1),std(sumsubdata_P3{lag,1,1})/sqrt(size(sumsubdata_P3{lag,1,1},1)), 'lineprops', 'r');
%     hold on
%     shadedErrorBar(sumdata{lag,2,1}.time,mean(sumsubdata_P3{lag,2,1},1),std(sumsubdata_P3{lag,2,1})/sqrt(size(sumsubdata_P3{lag,2,1},1)), 'lineprops', 'b');
%     set(gca,'ylim',[-4 4]);
%     ax = gca;
%     hold on
%     rectangle('position',[timeidx_P3(lag,1)-halfwidth,ax.YLim(1),halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1); 
%     title(['mean ' P3ROI{:} ' ' connames_2{lag} ' T1']);
%     if t1stat_P3{1,lag}.prob <= 0.1
%        text(t1stat_P3{1,lag}.time,3,num2str(round(t1stat_P3{1,lag}.prob,3))) 
%     end 
%     cfg          = [];
%     sumdata_t1   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,1});
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = [timeidx_P3(lag,1)-halfwidth timeidx_P3(lag,1)+halfwidth];
%     cfg.zlim     = [-2 2];
%     cfg.fontsize = 6;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'no';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     figure;
%     ft_topoplotER(cfg,sumdata_t1); 
%     title(['P3 ' connames_2{lag} ' T1']);

    % ---------------------------- T2 ERP --------------------------------
    cfg.latency     = [timeidx_P3(lag,2)-halfwidth timeidx_P3(lag,2)+halfwidth];
    t2stat_P3{1,lag}   = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
    figure;
    shadedErrorBar(sumdata{lag,1,2}.time,mean(sumsubdata_P3{lag,1,2},1),std(sumsubdata_P3{lag,1,2})/sqrt(size(sumsubdata_P3{lag,1,2},1)), 'lineprops',{'r', 'linewidth', 1.5});
    hold on
    shadedErrorBar(sumdata{lag,2,2}.time,mean(sumsubdata_P3{lag,2,2},1),std(sumsubdata_P3{lag,2,2})/sqrt(size(sumsubdata_P3{lag,2,2},1)), 'lineprops',{'b', 'linewidth', 1.5} );
    set(gca,'ylim',[-4 4],'xlim',[-0.2 0.8]);   
    ax = gca;
    hold on
    rectangle('position',[timeidx_P3(lag,2)-halfwidth,ax.YLim(1),halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1);
    title(['P3  ' 'ROI:' P3ROI{:} ' ' connames_2{lag} ' T2']);
    legend('Cued','Noncued');
    if t2stat_P3{1,lag}.prob <= 0.1
       text(t2stat_P3{1,lag}.time,3,num2str(round(t2stat_P3{1,lag}.prob,3))) 
    end
    % topographic map
    cfg          = [];
    sumdata_t2   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,2});
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = [timeidx_P3(lag,2)-halfwidth timeidx_P3(lag,2)+halfwidth];
    cfg.zlim     = [-2 2];
    cfg.fontsize = 6;
    cfg.marker   = 'on';
    cfg.colorbar = 'no';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    figure;
    ft_topoplotER(cfg,sumdata_t2);
    title(['P3 ' connames_2{lag} ' T2']);  
end

% ================================= P3 Permutation Test==================================
for lag  = 1:length(connames_2)   
    cfg             = [];
    cfg.channel     = 'all';
    cfg.avgoverchan = 'no';  % 设置不对通道进行平均
    cfg.parameter   = 'avg';
    cfg.method      = 'analytic';
    cfg.statistic   = 'ft_statfun_depsamplesT';
    cfg.alpha       = 0.05;
    cfg.computecritval = 'yes'; % 设置计算临界值
    cfg.correctm    = 'no';
    Nsub            = length(subnames);
    cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
    cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
    cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable
    cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
    cfg.avgovertime = 'yes';     % 设置对时间进行平均
    cfg.latency     = [timeidx_P3(lag,2)-halfwidth timeidx_P3(lag,2)+halfwidth];
    t2stat_P3{1,lag}   = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
    % ------------------- 找到显著通道 -----------------------------------
    sigchanP3 = t2stat_P3{1,lag}.label(t2stat_P3{1,lag}.mask);
    
    cfg             = [];
    cfg.parameter   = 'stat';
    cfg.channel     = 'all';
    cfg.interactive = 'no'; % 禁用交互功能
    cfg.zlim        = [-1 1];
    cfg.fontsize    = 6;
    cfg.marker      = 'on';
    cfg.colorbar    = 'no';
    cfg.colormap    = colormap(jet(32));
    cfg.layout      = 'myexp.mat';
     % ------------------ 添加以下两行标记显著通道 -----------------------
    cfg.highlight          = 'on';
    cfg.highlightchannel   = sigchanP3;
    cfg.highlightcolor     = [0 0 0];    % 黑色
    cfg.highlightsymbol    = '.';        % 使用点
    cfg.highlightsize      = 25;         % 点的大小，可调
    
    t2stat_P3{1,lag}.stat(t2stat_P3{1,lag}.mask == 0) = 0; % 非显著区域设为0
    ft_topoplotER(cfg,t2stat_P3{1,lag});
    title([connames_2{lag} ' ' 'P3 T2']);
end

% =============================================================================================
% ----------------------------------------  P3a  ----------------------------------------------
% =============================================================================================
% for lag = 1:length(connames_2)
%     cfg             = []; 
%     cfg.channel     = P3aROI;
%     cfg.avgoverchan = 'yes';
%     cfg.parameter   = 'avg';
%     cfg.method      = 'analytic';
%     cfg.statistic   = 'ft_statfun_depsamplesT';
%     cfg.alpha       = 0.05;
%     cfg.computecritval = 'yes';
%     cfg.correctm    = 'no';
%     Nsub            = length(subnames);
%     cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
%     cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
%     cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable(节律性条件)
%     cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
%     cfg.avgovertime = 'yes';
%     
%     
% %     % T1 ERP
% %     cfg.latency     = [timeidx_P3a(lag,1)-halfwidth timeidx_P3a(lag,1)+halfwidth];
% %     t1stat_P3a{1,lag}   = ft_timelockstatistics(cfg,t1data{:,lag,1},t1data{:,lag,2}); 
% %     figure;
% %     shadedErrorBar(sumdata{lag,1,1}.time,mean(sumsubdata_P3a{lag,1,1},1),std(sumsubdata_P3a{lag,1,1})/sqrt(size(sumsubdata_P3a{lag,1,1},1)), 'lineprops', 'r');
% %     hold on
% %     shadedErrorBar(sumdata{lag,2,1}.time,mean(sumsubdata_P3a{lag,2,1},1),std(sumsubdata_P3a{lag,2,1})/sqrt(size(sumsubdata_P3a{lag,2,1},1)), 'lineprops', 'b');
% %     set(gca,'ylim',[-4 4]);
% %     ax = gca;
% %     hold on
% %     rectangle('position',[timeidx_P3a(lag,1)-halfwidth,ax.YLim(1),halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1); 
% %     title(['mean ' P3aROI{:} ' ' connames_2{lag} ' T1']);
% %     if t1stat_P3a{1,lag}.prob <= 0.1
% %        text(t1stat_P3a{1,lag}.time,3,num2str(round(t1stat_P3a{1,lag}.prob,3))) 
% %     end 
% %     % topographic map
% %     cfg          = [];
% %     sumdata_t1   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,1});
% %     cfg          = [];
% %     cfg.channel  = 'all';
% %     cfg.xlim     = [timeidx_P3a(lag,1)-halfwidth timeidx_P3a(lag,1)+halfwidth];
% %     cfg.zlim     = [-2 2];
% %     cfg.fontsize = 6;
% %     cfg.marker   = 'on';
% %     cfg.colorbar = 'no';
% %     cfg.colormap = colormap(jet(32));
% %     cfg.layout   = 'myexp.mat';
% %     figure;
% %     ft_topoplotER(cfg,sumdata_t1); 
% %     title(['P3 ' connames_2{lag} ' T1']);
% 
%     %T2 ERP
%     cfg.latency     = [timeidx_P3a(lag,2)-halfwidth timeidx_P3a(lag,2)+halfwidth];
%     t2stat_P3a{1,lag}   = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
%     figure;
%     shadedErrorBar(sumdata{lag,1,2}.time,mean(sumsubdata_P3a{lag,1,2},1),std(sumsubdata_P3a{lag,1,2})/sqrt(size(sumsubdata_P3a{lag,1,2},1)), 'lineprops',{'r', 'linewidth', 1.5});
%     hold on
%     shadedErrorBar(sumdata{lag,2,2}.time,mean(sumsubdata_P3a{lag,2,2},1),std(sumsubdata_P3a{lag,2,2})/sqrt(size(sumsubdata_P3a{lag,2,2},1)), 'lineprops',{'b', 'linewidth', 1.5} );
%     set(gca,'ylim',[-4 4]);   
%     ax = gca;
%     hold on
%     rectangle('position',[timeidx_P3a(lag,2)-halfwidth,ax.YLim(1),halfwidth*2,ax.YLim(end)*2],'EdgeColor','k','LineWidth',1);
%     title(['P3  ' 'ROI:' P3aROI{:} ' ' connames_2{lag} ' T2']);
%     legend('Cued','Noncued');
%     if t2stat_P3a{1,lag}.prob <= 0.1
%        text(t2stat_P3a{1,lag}.time,3,num2str(round(t2stat_P3a{1,lag}.prob,3))) 
%     end
%     % topographic map
%     cfg          = [];
%     sumdata_t1   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,1});
%     sumdata_t2   = ft_timelockgrandaverage(cfg,sumdata{lag,1:2,2});
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = [timeidx_P3a(lag,2)-halfwidth timeidx_P3a(lag,2)+halfwidth];
%     cfg.zlim     = [-2 2];
%     cfg.fontsize = 6;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'no';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     figure;
%     ft_topoplotER(cfg,sumdata_t2);
%     title(['P3a ' connames_2{lag} ' T2']);
% end