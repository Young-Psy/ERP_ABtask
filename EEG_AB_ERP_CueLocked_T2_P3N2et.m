%% 代码注释
% 作者: [王志伟]
% 本代码提取注视点呈现期间的ERP，以用于基线校正
% 描述: 以T1为零点，以序列呈现前200ms为基线（即注视点的后200ms）
% 此代码针对于T2相关的N2和P3成分，所采用的数据是差异波（双目标-单目标）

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
t2time     = [0.22 0.52 0.82];   % T2 时间 (不同lag条件)
timeoi     = [-1 2.5];        % 感兴趣时间范围 (相对事件)
timeoi_cue = [-1 1];
timebase   = [-0.2 0];

% --------------------- 频率参数 ------------------------------------------
freqoi      = [1 30];
halfwidth   = 0.055;
N2halfwidth = 0.03;

% ======================= 成分时间窗 ======================================
N2window  = [0.15 0.3];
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
baseDir = 'W:\Exp\2025\EEGAB_dataAnalysis\';

% % ------------------------ 以T1前200ms为基线的数据 ------------------------
% % ------------------------ 输出数据路径 -----------------------------------
% destDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_T1_based','ST');
% destDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_T1_based','T1correct');
% destDir_ERP_T1T2correct      = fullfile(baseDir,'ERP\Baseline_T1_based','T1T2correct');
% destDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_T1_based','diff_T1correct');
% destDir_ERP_diff_T1T2correct = fullfile(baseDir,'ERP\Baseline_T1_based','diff_T1T2correct');
% destDir_CRP_main             = fullfile(baseDir,'CRP','main');
% %  ---------------------- 检查并创建文件夹 --------------------------------
% if ~exist(destDir_ERP_ST,'dir'),               mkdir(destDir_ERP_ST); end
% if ~exist(destDir_ERP_T1correct,'dir'),        mkdir(destDir_ERP_T1correct); end
% if ~exist(destDir_ERP_T1T2correct,'dir'),      mkdir(destDir_ERP_T1T2correct); end
% if ~exist(destDir_ERP_diff_T1correct,'dir'),   mkdir(destDir_ERP_diff_T1correct); end
% if ~exist(destDir_ERP_diff_T1T2correct,'dir'), mkdir(destDir_ERP_diff_T1T2correct); end
% if ~exist(destDir_CRP_main,'dir'),             mkdir(destDir_CRP_main); end
% % -------------------------- 输入数据路径 ---------------------------------
% dataDir_PreData              = fullfile(baseDir,'PreData\');
% dataDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_T1_based','ST\');
% dataDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_T1_based','T1correct\');
% dataDir_ERP_T1T2correct      = fullfile(baseDir,'ERP\Baseline_T1_based','T1T2correct\');
% dataDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_T1_based','diff_T1correct\');
% dataDir_ERP_diff_T1T2correct = fullfile(baseDir,'ERP\Baseline_T1_based','diff_T1T2correct\');
% dataDir_CRP_main             = fullfile(baseDir,'CRP','main\');

% ------------------------ 以Fix为零点，[0.8 1]为基线的数据 -----------------
% ------------------------ 输出数据路径 -----------------------------------
destDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_fix_based','ST');
destDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_fix_based','T1correct');
destDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_fix_based','diff_T1correct');
destDir_ERP_diff_T1T2correct = fullfile(baseDir,'ERP\Baseline_fix_based','diff_T1T2correct');
%  ---------------------- 检查并创建文件夹 --------------------------------
if ~exist(destDir_ERP_T1correct,'dir'),        mkdir(destDir_ERP_T1correct); end
if ~exist(destDir_ERP_diff_T1correct,'dir'),   mkdir(destDir_ERP_diff_T1correct); end
% -------------------------- 输入数据路径 ---------------------------------
dataDir_PreData              = fullfile(baseDir,'PreData\');
dataDir_ERP_ST               = fullfile(baseDir,'ERP\Baseline_fix_based','ST\');
dataDir_ERP_T1correct        = fullfile(baseDir,'ERP\Baseline_fix_based','T1correct\');
dataDir_ERP_diff_T1correct   = fullfile(baseDir,'ERP\Baseline_fix_based','diff_T1correct\');

% ======================= marker提取参数 ==================================
cued_lagval    = [12;15;18];
noncued_lagval = [22;25;28];
dtrespval      = [110 120];         % T1 和 T2 正确
strespval      = 150;
dtRespVal      = [110 210 120 220]; % T1 正确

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

%% ======================================  差异波 只看T2，因为这里T1的erp被减掉了  ============================================
%  =====================================================================================================================================
for lag   = 1:length(connames_2)
    for subn = 1:length(subnames)
        for conn = 1:length(connames_1)
            % load([dataDir_ERP_diff_T1T2correct 'erf_differ_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'ERP_differ'); % 双目标差异波形_T1T2都正确
            load([dataDir_ERP_diff_T1correct 'erf_differ_' subnames{subn} '_' connames_1{conn} connames_2{lag} '.mat'], 'ERP_differ'); % 双目标差异波形_T1正确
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
% N2halfwidth  =0.03;
N2_timewindow  ={[0.20 0.25];[0.2 0.25];[0.2 0.25]};
% letters_erp = 'ACE';
% letters_map = 'BDF';

% ------------------------------- 提取数据 --------------------------------
N2_lag2_data = zeros(length(subnames), length(connames_1));
N2_lag5_data = zeros(length(subnames), length(connames_1));
N2_lag8_data = zeros(length(subnames), length(connames_1));
for subn = 1:length(subnames)
    for lag = 1:length(connames_2)
        for cond = 1:length(connames_1)
            % 取每个被试、每个条件、每个时间窗的 ERP
            N2_ERP = t2data{subn, lag, cond};
            
            cfg               = [];
            cfg.channel       = N2ROI;
            cfg.latency       = N2_timewindow{lag};
            cfg.avgoverchan   = 'yes';
            cfg.avgovertime   = 'yes';
            
            ERP_N2 = ft_selectdata(cfg, N2_ERP);
            
            % 保存单值 ERP
            if lag == 1
                N2_lag2_data(subn, cond) = ERP_N2.avg;
            elseif lag == 2
                N2_lag5_data(subn, cond) = ERP_N2.avg;
            elseif lag == 3
                N2_lag8_data(subn, cond) = ERP_N2.avg;
            end
        end
    end
end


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
    
    
    % ===================  T2 ERP =========================================
    %     cfg.latency        = [timeidx_N2(lag,2)-N2halfwidth timeidx_N2(lag,2)+N2halfwidth];
    % -------------------- 统计与绘图 --------------------
    cfg.latency        = N2_timewindow{lag};
    t2stat_N2{1,lag}   = ft_timelockstatistics(cfg, t2data{:,lag,1}, t2data{:,lag,2});
    
    % -------------------- ERP波形 --------------------
    figure('Color', 'white','Position', [400, 250, 700, 500]); % [Left, Bottom, Width, Height]
    hold on;
    
    % 绘制两条件平均波形（含标准误差）
    shadedErrorBar(sumdata{lag,1,2}.time, ...
        mean(sumsubdata_N2{lag,1,2},1), ...
        std(sumsubdata_N2{lag,1,2})/sqrt(size(sumsubdata_N2{lag,1,2},1)), ...
        'lineprops',{'-','Color',[0.941, 0.608, 0.620],'LineWidth',2});
    
    shadedErrorBar(sumdata{lag,2,2}.time, ...
        mean(sumsubdata_N2{lag,2,2},1), ...
        std(sumsubdata_N2{lag,2,2})/sqrt(size(sumsubdata_N2{lag,2,2},1)), ...
        'lineprops', {'-','Color',[0.498, 0.655, 0.757],'LineWidth',2});
 
    % -------------------- 坐标轴设置 --------------------
    % yline(0, '--k', 'LineWidth', 1);
    yline(0, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1);
    xline(0, '--', 'Color', [0 0 0], 'LineWidth', 1);    
    ax = gca;
    set(ax, ...
        'YLim', [-3 3], ...
        'XLim', [-0.2 0.8], ...
        'FontSize', 14, ...          % 字体大小
        'FontWeight', 'bold', ...    % 字体加粗
        'FontName', 'Times New Roman', ... % 字体类型
        'Box', 'off', ...            % 去掉外框
        'LineWidth', 1.2, ...        % 坐标轴线宽
        'TickDir', 'out');           % 刻度朝外
    
    xlabel('Time (s)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    ylabel('N2 Amplitude (\muV)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    % -------------------- 时窗灰色矩形 --------------------
    rectangle('Position', [N2_timewindow{lag}(1), ax.YLim(1), N2_timewindow{lag}(2)-N2_timewindow{lag}(1), diff(ax.YLim)], ...
        'FaceColor', [0.5 0.5 0.5 0.3], ...  % 半透明灰色
        'EdgeColor', 'none');
%     annotation('textbox', [0.05, 0.88, 0.1, 0.1], ...
%         'String', letters_erp(lag), ...
%         'FontSize', 22, 'FontWeight', 'bold', ...
%         'FontName', 'Times New Roman', ...
%         'LineStyle', 'none');
    
    % -------------------- 图例与标题 --------------------
%     title(['N2  ROI: ' N2ROI{:} '  ' connames_2{lag} '  T2'], ...
%         'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(connames_2{lag},'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    legend({'Cued', 'Noncued'}, ...
        'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Times New Roman', ...
        'Box', 'off', 'Location', 'northeast');
    
    % -------------------- p值标注 --------------------
    %     if t2stat_N2{1,lag}.prob <= 0.1
    %         text(t2stat_N2{1,lag}.time, 2.8, ...
    %             ['p = ' num2str(round(t2stat_N2{1,lag}.prob,3))], ...
    %             'FontSize', 12, 'FontWeight', 'bold', ...
    %             'FontName', 'Times New Roman', 'Color', 'k');
    %     end
    p = t2stat_N2{1,lag}.prob;
    
    if p <= 0.001
        sig = '***';
    elseif p <= 0.01
        sig = '**';
    elseif p <= 0.05
        sig = '*';
    else
        sig = '';
    end
    
    if ~isempty(sig)
        text(t2stat_N2{1,lag}.time, 2.8, sig, ...
            'FontSize', 12, 'FontWeight', 'bold', ...
            'FontName', 'Times New Roman', 'Color', 'k');
    end
    
    
    % -------------------- topographic map cued-noncued -------------------
    % cfg          = [];
    % sumdata_t2   = ft_timelockgrandaverage(cfg, sumdata{lag,1:2,2});
    sumdata_diff_N2_t2 = sumdata{lag,1,2};
    sumdata_diff_N2_t2.avg = sumdata{lag,1,2}.avg - sumdata{lag,2,2}.avg;
    
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = N2_timewindow{lag};
    cfg.zlim     = [-1 1];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.highlight          = 'on';
    cfg.highlightchannel   = N2ROI;
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    cfg.comment = 'no';
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_diff_N2_t2);
    
    % ====== 添加 colorbar 单位标签 ======
    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    %     title(['N2 ' connames_2{lag} '  T2'], ...
    %         'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(connames_2{lag},'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    %     annotation('textbox', [0.05, 0.88, 0.1, 0.1], ...
    %         'String', letters_map(lag), ...
    %         'FontSize', 22, 'FontWeight', 'bold', ...
    %         'FontName', 'Times New Roman', ...
    %         'LineStyle', 'none');
    
    % --------------------- topographic map Cued --------------------------
    sumdata_Cued_N2_t2 = sumdata{lag,1,2};
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = N2_timewindow{lag};
    cfg.zlim     = [-3 3];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.highlight          = 'on';
    cfg.highlightchannel   = N2ROI;
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    cfg.comment = 'no';
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_Cued_N2_t2);
    
    % ====== 添加 colorbar 单位标签 ======
    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(['Cued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    % ------------------ topographic map NonCued --------------------------
    sumdata_NonCued_N2_t2 = sumdata{lag,2,2};    
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = N2_timewindow{lag};
    cfg.zlim     = [-3 3];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.highlight          = 'on';
    cfg.highlightchannel   = N2ROI;
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    cfg.comment = 'no';
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_NonCued_N2_t2);
    
    % ====== 添加 colorbar 单位标签 ======
    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(['Noncued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
end
% ===== plot lag condition 所有通道的地形图 =============================================
% ===== 找出各条件下在 N2 时段内哪些脑电通道（electrode/channel）表现出统计显著差异======
% ===== 以拓扑图（topoplot）形式可视化这些差异，并在图中标记显著通道。===================
% ===================================== N2 ==============================================
% for lag  = 1:length(connames_2)
%     cfg                = [];
%     cfg.channel        = 'all';
%     cfg.avgoverchan    = 'no';  % 设置不对通道进行平均
%     cfg.parameter      = 'avg';
%     cfg.method         = 'analytic';
%     cfg.statistic      = 'ft_statfun_depsamplesT';
%     cfg.alpha          = 0.05;
%     cfg.computecritval = 'yes'; % 设置计算临界值
%     cfg.correctm       = 'no';
%     Nsub               = length(subnames);
%     cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
%     cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
%     cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable
%     cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
%     cfg.avgovertime         = 'yes';     % 设置对时间进行平均
%     cfg.latency             = [timeidx_N2(lag,2)-N2halfwidth timeidx_N2(lag,2)+N2halfwidth];
%     t2stat_N2{1,lag}        = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
%     % ----------------  找到显著通道  -------------------------------------
%     sigchanN2 = t2stat_N2{1,lag}.label(t2stat_N2{1,lag}.mask);
%
%     % ----------------  只保留 N2ROI 内显著通道 ---------------------------
%     sigchan_N2ROI = intersect(sigchanN2, N2ROI);
%     cfg             = [];
%     cfg.parameter   = 'stat';
%     cfg.channel     = 'all';
% %     cfg.interactive = 'no'; % 禁用交互功能
%     cfg.zlim        = [-3 3];
%     cfg.fontsize    = 6;
%     cfg.marker      = 'on';
%     cfg.colorbar    = 'no';
%     cfg.colormap    = jet(32);
%     %     cfg.colormap  = colormap(jet(32));
%     cfg.layout      = 'myexp.mat';
%
%     % ------------------ 添加以下两行标记显著通道 -------------------------
%     cfg.highlight          = 'on';
%     cfg.highlightchannel   = sigchan_N2ROI;
%     cfg.highlightcolor     = [0 0 0];    % 黑色
%     cfg.highlightsymbol    = '.';        % 使用点
%     cfg.highlightsize      = 25;         % 点的大小，可调
%
%     %     t1stat{1,conn}.stat(t2stat{1,lag}.mask==0)=0;
%     t2stat_N2{1,lag}.stat(t2stat_N2{1,lag}.mask == 0) = 0; % 非显著区域设为0
%     ft_topoplotER(cfg,t2stat_N2{1,lag});
%     title([connames_2{lag} ' ' 'N2 T2']);
% end

% =============================================================================================
% ----------------------------------------  P3  -----------------------------------------------
% =============================================================================================
% halfwidth     = 0.065;
% P3_timewindow  ={[0.35 0.53];[0.33 0.48];[0.34 0.47]};
P3_timewindow  ={[0.33 0.58];[0.30 0.550];[0.30 0.550]};
% ------------------------------- 提取数据 --------------------------------
P3_lag2_data = zeros(length(subnames), length(connames_1));
P3_lag5_data = zeros(length(subnames), length(connames_1));
P3_lag8_data = zeros(length(subnames), length(connames_1));
for subn = 1:length(subnames)
    for lag = 1:length(connames_2)
        for cond = 1:length(connames_1)
            % 取每个被试、每个条件、每个时间窗的 ERP
            P3_ERP = t2data{subn, lag, cond};
            
            cfg               = [];
            cfg.channel       = P3ROI;
            cfg.latency       = P3_timewindow{lag};
            cfg.avgoverchan   = 'yes';
            cfg.avgovertime   = 'yes';
            
            ERP_P3 = ft_selectdata(cfg, P3_ERP);
            
            % 保存单值 ERP
            if lag == 1
                P3_lag2_data(subn, cond) = ERP_P3.avg;
            elseif lag == 2
                P3_lag5_data(subn, cond) = ERP_P3.avg;
            elseif lag == 3
                P3_lag8_data(subn, cond) = ERP_P3.avg;
            end
        end
    end
end
% letters_erp = 'ACE';
% letters_map = 'BDF';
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
    %     cfg.latency     = [timeidx_P3(lag,2)-halfwidth timeidx_P3(lag,2)+halfwidth];
    % -------------------- 统计计算 --------------------
    cfg.latency        = P3_timewindow{lag};
    t2stat_P3{1,lag}   = ft_timelockstatistics(cfg, t2data{:,lag,1}, t2data{:,lag,2});
    
    % -------------------- ERP波形 --------------------
    figure('Color', 'white','Position', [400, 250, 700, 500]); % [Left, Bottom, Width, Height]
    hold on;
    
    % 绘制 Cued 条件
    shadedErrorBar(sumdata{lag,1,2}.time, ...
        mean(sumsubdata_P3{lag,1,2},1), ...
        std(sumsubdata_P3{lag,1,2})/sqrt(size(sumsubdata_P3{lag,1,2},1)), ...
        'lineprops', {'-','Color',[0.941, 0.608, 0.620],'LineWidth',2});
    
    % 绘制 Noncued 条件
    shadedErrorBar(sumdata{lag,2,2}.time, ...
        mean(sumsubdata_P3{lag,2,2},1), ...
        std(sumsubdata_P3{lag,2,2})/sqrt(size(sumsubdata_P3{lag,2,2},1)), ...
        'lineprops', {'-','Color',[0.498, 0.655, 0.757],'LineWidth',2});

    
    % -------------------- 坐标轴样式 --------------------
    % yline(0, '--k', 'LineWidth', 1);
    yline(0, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1);
    xline(0, '--', 'Color', [0 0 0], 'LineWidth', 1);
    ax = gca;
    set(ax, ...
        'YLim', [-4 4], ...
        'XLim', [-0.2 0.8], ...
        'FontSize', 14, ...
        'FontWeight', 'bold', ...
        'FontName', 'Times New Roman', ...
        'Box', 'off', ...
        'LineWidth', 1.2, ...
        'TickDir', 'out');
%     annotation('textbox', [0.05, 0.88, 0.1, 0.1], ...
%         'String', letters_erp(lag), ...
%         'FontSize', 22, 'FontWeight', 'bold', ...
%         'FontName', 'Times New Roman', ...
%         'LineStyle', 'none');
    
    xlabel('Time (s)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    ylabel('P3 Amplitude (\muV)', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    % -------------------- 时窗灰色矩形 --------------------
    % P3 的典型时窗一般较晚，这里假设 0.35-0.53s
    rectangle('Position', [P3_timewindow{lag}(1), ax.YLim(1), P3_timewindow{lag}(2)-P3_timewindow{lag}(1), diff(ax.YLim)], ...
        'FaceColor', [0.5 0.5 0.5 0.3], ...   % 半透明灰色
        'EdgeColor', 'none');                 % 无边框
    
    % -------------------- 标题与图例 --------------------
%     title(['P3  ROI: ' P3ROI{:} '  ' connames_2{lag} '  T2'], ...
%         'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(connames_2{lag},'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    legend({'Cued', 'Noncued'}, ...
        'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Times New Roman', ...
        'Box', 'off', 'Location', 'northeast');
    
    % -------------------- p值标注 --------------------
    if t2stat_P3{1,lag}.prob <= 0.1
        text(t2stat_P3{1,lag}.time, 3.5, ...
            ['p = ' num2str(round(t2stat_P3{1,lag}.prob,3))], ...
            'FontSize', 12, 'FontWeight', 'bold', ...
            'FontName', 'Times New Roman', 'Color', 'k');
    end
    
    % -------------------- topographic map cued-noncued -------------------
    % cfg          = [];
    % sumdata_t2   = ft_timelockgrandaverage(cfg, sumdata{lag,1:2,2});
    sumdata_diff_P3_t2 = sumdata{lag,1,2};
    sumdata_diff_P3_t2.avg = sumdata{lag,1,2}.avg - sumdata{lag,2,2}.avg;
    
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = P3_timewindow{lag};
    cfg.zlim     = [-1 1];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.comment  = 'no';
    
    cfg.highlight          = 'on';
    cfg.highlightchannel   = P3ROI; 
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_diff_P3_t2);
    
    % ====== 添加 colorbar 单位标签 ======
    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
    % ====== 标题 ======
%     title(['P3  ' connames_2{lag} '  T2'], ...
%         'FontSize', 16, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    title(connames_2{lag},'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
%     annotation('textbox', [0.05, 0.88, 0.1, 0.1], ...
%         'String', letters_map(lag), ...
%         'FontSize', 22, 'FontWeight', 'bold', ...
%         'FontName', 'Times New Roman', ...
%         'LineStyle', 'none');      
    % -------------------- topographic map Cued -------------------
    sumdata_Cued_P3_t2 = sumdata{lag,1,2};
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = P3_timewindow{lag};
    cfg.zlim     = [-3 3];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.comment  = 'no';
    
    cfg.highlight          = 'on';
    cfg.highlightchannel   = P3ROI; 
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_Cued_P3_t2);

    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman'); 
    title(['Cued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');

    % -------------------- topographic map Noncued -------------------
    sumdata_Noncued_P3_t2 = sumdata{lag,2,2}; 
    cfg          = [];
    cfg.channel  = 'all';
    cfg.xlim     = P3_timewindow{lag};
    cfg.zlim     = [-3 3];
    cfg.fontsize = 10;
    cfg.marker   = 'on';
    cfg.colorbar = 'yes';
    cfg.colormap = colormap(jet(32));
    cfg.layout   = 'myexp.mat';
    cfg.comment  = 'no';
    
    cfg.highlight          = 'on';
    cfg.highlightchannel   = P3ROI; 
    cfg.highlightcolor     = [0 0 0];
    cfg.highlightsymbol    = '.';
    cfg.highlightsize      = 25;
    
    figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
    ft_topoplotER(cfg, sumdata_Noncued_P3_t2);
    
    % ====== 添加 colorbar 单位标签 ======
    cb = colorbar;  % 获取颜色条
    ylabel(cb, '\muV', ...
        'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman'); 
    title(['Noncued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');

end

% ================================= P3 Permutation Test==================================
% for lag  = 1:length(connames_2)
%     cfg             = [];
%     cfg.channel     = 'all';
%     cfg.avgoverchan = 'no';  % 设置不对通道进行平均
%     cfg.parameter   = 'avg';
%     cfg.method      = 'analytic';
%     cfg.statistic   = 'ft_statfun_depsamplesT';
%     cfg.alpha       = 0.05;
%     cfg.computecritval = 'yes'; % 设置计算临界值
%     cfg.correctm    = 'no';
%     Nsub            = length(subnames);
%     cfg.design(1,1:2*Nsub)  = [ones(1,Nsub) 2*ones(1,Nsub)];
%     cfg.design(2,1:2*Nsub)  = [1:Nsub 1:Nsub];
%     cfg.ivar                = 1; % the 1st row in cfg.design contains the independent variable
%     cfg.uvar                = 2; % the 2nd row in cfg.design contains the subject number
%     cfg.avgovertime = 'yes';     % 设置对时间进行平均
%     cfg.latency     = [timeidx_P3(lag,2)-halfwidth timeidx_P3(lag,2)+halfwidth];
%     t2stat_P3{1,lag}   = ft_timelockstatistics(cfg,t2data{:,lag,1},t2data{:,lag,2});
%     % ------------------- 找到显著通道 -----------------------------------
%     sigchanP3 = t2stat_P3{1,lag}.label(t2stat_P3{1,lag}.mask);
%     
%     cfg             = [];
%     cfg.parameter   = 'stat';
%     cfg.channel     = 'all';
%     cfg.interactive = 'no'; % 禁用交互功能
%     cfg.zlim        = [-1 1];
%     cfg.fontsize    = 6;
%     cfg.marker      = 'on';
%     cfg.colorbar    = 'no';
%     cfg.colormap    = colormap(jet(32));
%     cfg.layout      = 'myexp.mat';
%     % ------------------ 添加以下两行标记显著通道 -----------------------
%     cfg.highlight          = 'on';
%     cfg.highlightchannel   = sigchanP3;
%     cfg.highlightcolor     = [0 0 0];    % 黑色
%     cfg.highlightsymbol    = '.';        % 使用点
%     cfg.highlightsize      = 25;         % 点的大小，可调
%     
%     t2stat_P3{1,lag}.stat(t2stat_P3{1,lag}.mask == 0) = 0; % 非显著区域设为0
%     ft_topoplotER(cfg,t2stat_P3{1,lag});
%     title([connames_2{lag} ' ' 'P3 T2']);
% end
