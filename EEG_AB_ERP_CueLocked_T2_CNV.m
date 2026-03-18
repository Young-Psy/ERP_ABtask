%% 代码注释
% 作者: [王志伟]
% 仅限尝试，不做正式

%% 基本参数设置
% ===================== 初始化环境 ========================================
clear vars; close all; clc; ft_defaults;

% ====================== 被试信息 =========================================
subnames = { 'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11'; ...
    'S13';'S14';'S15';'S16';'S18';'S20';'S23';'S25';'S26';'S27'; ...
    'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36';'S37';'S38'};
% ===================== 时间与频率参数 ====================================
% --------------------- 时间参数 ------------------------------------------
t2time     = [0.22 0.52 0.82];   % T2 时间 (不同lag条件)   
% --------------------- 频率参数 ------------------------------------------
freqoi      = [1 30];
% ======================= 成分时间窗 ======================================
CNVwindow  = [-0.3 0];


% ================== 感兴趣电极 (ROI) =====================================
%  CNVROI    = { 'F1','Fz','F2','FC1','FCz','FC2','C1','Cz','C2'}; 
CNVROI    = { 'Fz','FCz','Cz'}; 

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
t1subdata_CNV  = cell(length(subnames),length(connames_2),length(connames_1));
t2subdata_CNV  = cell(length(subnames),length(connames_2),length(connames_1));
CNV_meanamp = zeros(length(subnames),length(connames_2),length(connames_1),2);%subn/lag/cue/target
CNV_latency = zeros(length(subnames),length(connames_2),length(connames_1),2);
CNV_maxamp  = zeros(length(subnames),length(connames_2),length(connames_1),2);
sumdata    = cell(length(connames_2),length(connames_1),2);%lag/cue/target
sumsubdata_CNV = cell(length(connames_2),length(connames_1),2);
timeidx_CNV    = zeros(length(connames_2),2);%lag/target
t1stat_N2     = cell(1,length(connames_2)); t2stat_CNV = cell(1,length(connames_2));%1,lag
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
            chanidx_CNVselect = find(ismember(ERP_differ.label,CNVROI));

            
            % T1  T1不看差异波看原始波
            t1data{subn,lag,conn}       = ERP_differ;
            t1data{subn,lag,conn}.time  = t1data{subn,lag,conn}.time; % 将数据对齐到 T1 时间点（从整体时间中减去 T1 的时间戳）
            timet1   = [dsearchn(t1data{subn,lag,conn}.time',-0.2) dsearchn(t1data{subn,lag,conn}.time',0.8)]; % 找出对齐后 0 ~ 0.8s 区间的起止索引（用于裁剪）
            % dsearchn 是 MATLAB 中的一个函数，用于在给定的一组点中找到与查询点最近的点。它的主要用途是最近邻搜索，通常用于处理高维数据。
            % time' 的作用是将 t1data{subn,lag,conn}.time 从列向量转置为行向量
            t1data{subn,lag,conn}.time  = t1data{subn,lag,conn}.time(1,timet1(1):timet1(end)); % 裁剪时间轴 0 ~ 0.8s
            t1data{subn,lag,conn}.avg   = t1data{subn,lag,conn}.avg(:,timet1(1):timet1(end)); % 裁剪数据
            t1subdata_CNV{subn,lag,conn} = mean(t1data{subn,lag,conn}.avg(chanidx_CNVselect,1:501),1);
            
            
            timet1idx1 = [dsearchn(t1data{subn,lag,conn}.time',CNVwindow(1)) dsearchn(t1data{subn,lag,conn}.time',CNVwindow(2))];
            [~,idmint1]= min(t1subdata_CNV{subn,lag,conn}(1,timet1idx1(1):timet1idx1(end)));
            CNV_latency(subn,lag,conn,1) = t1data{subn,lag,conn}.time(timet1idx1(1)+idmint1-1);
            CNV_maxamp(subn,lag,conn,1)  = mean2(t1subdata_CNV{subn,lag,conn}(1,timet1idx1(1)+idmint1-1));
            
            % ========================= T2 ================================
            % --- 差异波是以T1为零点，线索[-200ms 0ms]的时间窗口校正 ------
            t2data{subn,lag,conn}       = ERP_differ;
            t2data{subn,lag,conn}.time  = t2data{subn,lag,conn}.time-t2time(lag);% 将数据对齐到T2时间点（从整体时间中减去T2的时间戳）
            
            timet2   = [dsearchn(t2data{subn,lag,conn}.time',-0.2) dsearchn(t2data{subn,lag,conn}.time',0.8)];
            t2data{subn,lag,conn}.time  = t2data{subn,lag,conn}.time(1,timet2(1):timet2(end));
            t2data{subn,lag,conn}.avg   = t2data{subn,lag,conn}.avg(:,timet2(1):timet2(end));
            
            t2subdata_CNV{subn,lag,conn} = mean(t2data{subn,lag,conn}.avg(chanidx_CNVselect,1:501),1);
            
            timet2idx1 = [dsearchn(t2data{subn,lag,conn}.time',CNVwindow(1)) dsearchn(t2data{subn,lag,conn}.time',CNVwindow(2))];
            [~,idmint2]= min(t2subdata_CNV{subn,lag,conn}(1,timet2idx1(1):timet2idx1(end)));
            CNV_latency(subn,lag,conn,2)  = t2data{subn,lag,conn}.time(timet2idx1(1)+idmint2-1);
            CNV_maxamp(subn,lag,conn,2)   = mean2(t2subdata_CNV{subn,lag,conn}(1,timet2idx1(1)+idmint2-1));

            clear('ERP_differ');
        end
    end
    cfg = [];
    for conn = 1:length(connames_1)
        sumdata{lag,conn,1} = ft_timelockgrandaverage(cfg,t1data{:,lag,conn});
        sumdata{lag,conn,2} = ft_timelockgrandaverage(cfg,t2data{:,lag,conn});
        
        sumsubdata_CNV{lag,conn,1} = cat(1,t1subdata_CNV{:,lag,conn});
        sumsubdata_CNV{lag,conn,2} = cat(1,t2subdata_CNV{:,lag,conn});
        % 使用 FieldTrip 的 ft_timelockgrandaverage 计算每个条件下的平均 ERP。
        % 同时拼接所有被试的 ROI 波形，便于后面计算平均振幅。
    end
    
    % sumdata{lag,cue,target}_T1
    timeidx1    = [dsearchn(sumdata{lag,1,1}.time',CNVwindow(1)) dsearchn(sumdata{lag,1,1}.time',CNVwindow(end))];
    [~,idmin]   = min(mean(sumsubdata_CNV{lag,1,1}(:,timeidx1(1):timeidx1(end)),1));%identify N2 peak in correct conditions
    timeidx_CNV(lag,1) = sumdata{lag,1,1}.time(timeidx1(1)+ idmin - 1);
    
    % sumdata{lag,cue,target}_T2
    timeidx3    = [dsearchn(sumdata{lag,1,2}.time',CNVwindow(1)) dsearchn(sumdata{lag,1,2}.time',CNVwindow(end))];
    [~,idmin]   = min(mean(sumsubdata_CNV{lag,1,2}(:,timeidx3(1):timeidx3(end)),1));%identify N2 peak in correct conditions
    timeidx_CNV(lag,2) = sumdata{lag,1,2}.time(timeidx3(1)+ idmin - 1);
    
end

%% 统计分析及可视化
% =============================================================================================
% ---------------------------------------  CNV  -----------------------------------------------
% =============================================================================================

CNV_timewindow  =[-0.1 0];
% ------------------------------- 提取数据 --------------------------------
CNV_lag2_data = zeros(length(subnames), length(connames_1));
CNV_lag5_data = zeros(length(subnames), length(connames_1));
CNV_lag8_data = zeros(length(subnames), length(connames_1));
for subn = 1:length(subnames)
    for lag = 1:length(connames_2)
        for cond = 1:length(connames_1)
            % 取每个被试、每个条件、每个时间窗的 ERP
            CNV_ERP = t2data{subn, lag, cond};
            
            cfg               = [];
            cfg.channel       = CNVROI;
            cfg.latency       = CNV_timewindow;
            cfg.avgoverchan   = 'yes';
            cfg.avgovertime   = 'yes';
            
            ERP_CNV = ft_selectdata(cfg, CNV_ERP);
            
            % 保存单值 ERP
            if lag == 1
                CNV_lag2_data(subn, cond) = ERP_CNV.avg;
            elseif lag == 2
                CNV_lag5_data(subn, cond) = ERP_CNV.avg;
            elseif lag == 3
                CNV_lag8_data(subn, cond) = ERP_CNV.avg;
            end
        end
    end
end


for lag = 1:length(connames_2)
    cfg                = [];
    cfg.channel        = CNVROI;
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
    cfg.latency        = CNV_timewindow;
    t2stat_CNV{1,lag}   = ft_timelockstatistics(cfg, t2data{:,lag,1}, t2data{:,lag,2});
    
    % -------------------- ERP波形 --------------------
    figure('Color', 'white','Position', [400, 250, 700, 500]); % [Left, Bottom, Width, Height]
    hold on;
    
    % 绘制两条件平均波形（含标准误差）
    shadedErrorBar(sumdata{lag,1,2}.time, ...
        mean(sumsubdata_CNV{lag,1,2},1), ...
        std(sumsubdata_CNV{lag,1,2})/sqrt(size(sumsubdata_CNV{lag,1,2},1)), ...
        'lineprops',{'-','Color',[0.941, 0.608, 0.620],'LineWidth',2});
    
    shadedErrorBar(sumdata{lag,2,2}.time, ...
        mean(sumsubdata_CNV{lag,2,2},1), ...
        std(sumsubdata_CNV{lag,2,2})/sqrt(size(sumsubdata_CNV{lag,2,2},1)), ...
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
    rectangle('Position', [CNV_timewindow(1), ax.YLim(1), CNV_timewindow(2)-CNV_timewindow(1), diff(ax.YLim)], ...
        'FaceColor', [0.5 0.5 0.5 0.3], ...  % 半透明灰色
        'EdgeColor', 'none');

    % -------------------- 图例与标题 --------------------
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
    p = t2stat_CNV{1,lag}.prob;
    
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
        text(t2stat_CNV{1,lag}.time, 2.8, sig, ...
            'FontSize', 12, 'FontWeight', 'bold', ...
            'FontName', 'Times New Roman', 'Color', 'k');
    end
    
    
%     % -------------------- topographic map cued-noncued -------------------
%     sumdata_diff_CNV_t2 = sumdata{lag,1,2};
%     sumdata_diff_CNV_t2.avg = sumdata{lag,1,2}.avg - sumdata{lag,2,2}.avg;
%     
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = CNV_timewindow;
%     cfg.zlim     = [-1 1];
%     cfg.fontsize = 10;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'yes';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     cfg.highlight          = 'on';
%     cfg.highlightchannel   = CNVROI;
%     cfg.highlightcolor     = [0 0 0];
%     cfg.highlightsymbol    = '.';
%     cfg.highlightsize      = 25;
%     cfg.comment = 'no';
%     
%     figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
%     ft_topoplotER(cfg, sumdata_diff_CNV_t2);
%     
%     % ====== 添加 colorbar 单位标签 ======
%     cb = colorbar;  % 获取颜色条
%     ylabel(cb, '\muV', ...
%         'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
%     title(connames_2{lag},'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
% 
%     
%     % --------------------- topographic map Cued --------------------------
%     sumdata_Cued_CNV_t2 = sumdata{lag,1,2};
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = CNV_timewindow;
%     cfg.zlim     = [-3 3];
%     cfg.fontsize = 10;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'yes';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     cfg.highlight          = 'on';
%     cfg.highlightchannel   = CNVROI;
%     cfg.highlightcolor     = [0 0 0];
%     cfg.highlightsymbol    = '.';
%     cfg.highlightsize      = 25;
%     cfg.comment = 'no';
%     
%     figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
%     ft_topoplotER(cfg, sumdata_Cued_CNV_t2);
%     
%     % ====== 添加 colorbar 单位标签 ======
%     cb = colorbar;  % 获取颜色条
%     ylabel(cb, '\muV', ...
%         'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
%     title(['Cued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
%     % ------------------ topographic map NonCued --------------------------
%     sumdata_NonCued_CNV_t2 = sumdata{lag,2,2};    
%     cfg          = [];
%     cfg.channel  = 'all';
%     cfg.xlim     = CNV_timewindow;
%     cfg.zlim     = [-3 3];
%     cfg.fontsize = 10;
%     cfg.marker   = 'on';
%     cfg.colorbar = 'yes';
%     cfg.colormap = colormap(jet(32));
%     cfg.layout   = 'myexp.mat';
%     cfg.highlight          = 'on';
%     cfg.highlightchannel   = CNVROI;
%     cfg.highlightcolor     = [0 0 0];
%     cfg.highlightsymbol    = '.';
%     cfg.highlightsize      = 25;
%     cfg.comment = 'no';
%     
%     figure('Color', 'white','Position', [1100, 250, 500, 500]); % [Left, Bottom, Width, Height]
%     ft_topoplotER(cfg, sumdata_NonCued_CNV_t2);
%     
%     % ====== 添加 colorbar 单位标签 ======
%     cb = colorbar;  % 获取颜色条
%     ylabel(cb, '\muV', ...
%         'FontSize', 12, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
%     title(['Noncued ' connames_2{lag}],'FontSize', 18, 'FontWeight', 'bold', 'FontName', 'Times New Roman');
    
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

