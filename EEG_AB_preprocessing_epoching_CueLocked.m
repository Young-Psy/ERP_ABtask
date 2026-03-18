%% 代码注释
% 作者: [王志伟]
% 本代码针对单目标与双目标（AB）任务分别完成滤波、ICA 去伪迹、人工质控与重参考
% 生成可直接用于 ERP 与时间–频率分析的高质量数据。
% 单目标以注视点为零点分段[0 4],双目标以线索为零点分段[-1 5]

%% 基本参数设置
% ===================== 初始化环境 ========================================
clear vars; close all; clc; ft_defaults;

% ====================== 被试信息 =========================================
subnames = { 'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11'; ...
             'S13';'S14';'S15';'S16';'S18';'S20';'S23';'S25';'S26';'S27'; ...
             'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36';'S37';'S38'};  
% ===================== 时间与频率参数 ====================================
% --------------------- 时间参数 ------------------------------------------
peristim   = [0 4];   % 单目标
dtperistim = [1 5];   % 双目标

% ======================= 条件与通道 ======================================
connames_1    = { 'Cued'; 'NonCued' };
connames_2    = { 'lag2'; 'lag5'; 'lag8' };
Chans_outlier = { 'IO'; 'TP9'; 'TP10' };

% ====================== 文件路径  ========================================
datadir    = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\RawData\';
behdatadir = 'D:\A_YoungPsy_Experiment\Exp\2025\【2025】EEGAB\【2025.4】EEG_AB\EEGData\EEGExpData\';
addpath(behdatadir);
% ------------------------ 输出数据路径 -----------------------------------
destdir    = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\PreData\'; % 预处理后数据保存路径
%  ---------------------- 检查并创建文件夹 --------------------------------
if ~exist(destdir, 'dir');mkdir(destdir); end
% ======================= marker提取参数 ==================================
%  ------------------------ 单目标（ST） ----------------------------------
fixval1      = 50;       %单目标任务注视点
sttargetval  = 51 ;      %单目标T1
strespval    = [150 250];%单目标回答（150：正确 250：错误）
%  ------------------------ 双目标（DT） ----------------------------------
Cueval       = [1 2];    %双目标任务线索（有线索1 无线索2）
fixval2      = [10 20];  %双目标任务注视点（有线索10 无线索20）
dttargetval1 = [11 21];  %双目标T1（有线索11 无线索21）
dttargetval2 = [12 15 18 22 25 28];      %双目标T2（第一位：1=有线索，2=无线索；第二位：lag）
dtrespval    = [99 110 120 199 210 220];%双目标回答（第一位：1=T2正确，2=T2错误；第二位：1=线索，2=无线索；99，199=T1回答错误，不纳入分析）

for subn = 1:length(subnames)
    hdrfile  = dir([datadir subnames{subn} '*.vhdr']);
    mrkfile  = dir([datadir subnames{subn} '*.vmrk']);
    eegfile  = dir([datadir subnames{subn} '*.eeg']);
    
    dtpredatafile  = [destdir 'dtpre_' subnames{subn} '.mat'];
    dticadatafile  = [destdir 'dtica_' subnames{subn} '.mat'];
    dtarjdatafile  = [destdir 'dtarj_' subnames{subn} '.mat'];
    stpredatafile  = [destdir 'stpre_' subnames{subn} '.mat'];
    sticadatafile  = [destdir 'stica_' subnames{subn} '.mat'];
    starjdatafile  = [destdir 'starj_' subnames{subn} '.mat'];
    
    % ----------------- read data details ---------------------------------
    datahdr   = [datadir hdrfile.name];
    dataevent = [datadir mrkfile.name];
    datafile  = [datadir eegfile.name];
    hdr    = ft_read_header(datahdr,'headerformat','brainvision_vhdr');
    event  = ft_read_event(dataevent,'eventformat','brainvision_vmrk','header',hdr);
    event  = event(strcmp('Stimulus', {event.type}));
    % ------------------ scan data details --------------------------------
    cfg = [];
    cfg.datafile      = datafile;
    cfg.channel       = 1:1:66;
    cfg.layout        = 'myexp.mat';
    cfg.viewmode      = 'vertical';
    cfg.blocksize     = 20;   % time window to browse
    cfg.artifactalpha = 0.8;  % this make the colors less transparent and thus more vibrant
    ft_databrowser(cfg);
    % ---------------------- epoch data ----------------------------------- 
    file = dir([behdatadir subnames{subn} '*_EEGAB_SOAversion*.mat']);
    load(file.name);
    Seq(subn) = data.expinfo.seq;
    dteventinfo = [];
    steventinfo = [];
    % ---------------------- dual target ----------------------------------
    if Seq(subn) == 1
        firstdt = 'S  1';% 这里空两格
    else
        firstdt = 'S  2';
    end
    for dtval = 1:length(event)
        if strcmp(event(dtval).value, firstdt)
            dtstart = dtval; % 双目标任务线索开始的时间
            break;
        end
    end
    % --------------------- single target ---------------------------------
    firstst = 'S 50';
    for stval = 1:length(event)
        if strcmp(event(stval).value, firstst)
            ststart = stval;
            break;
        end
    end
    % =====================================================================
    % ==================== 单目标 =========================================
    % ------------------以注视点为零点-------------------------------------
    i = ststart;
    while i< dtstart   % i是注视点
        if ismember(str2num(event(i).value(2:end)),fixval1) && ismember(str2num(event(i+1).value(2:end)),sttargetval) && ismember(str2num(event(i+2).value(2:end)),strespval)
            subevent = nan(1,8);
            subevent(1:4) = [event(i).sample-peristim(1)*hdr.Fs, event(i).sample+peristim(2)*hdr.Fs, -peristim(1)*hdr.Fs, str2num(event(i).value(2:end))];
            % 第一列：fix开始前0s的采样时间点 第二列：fix后4s结束时间点 第三列：触发点相对T1的偏移（一般是负数），其值是为了在采样点中找到fix出现的采样时间点  第四列：fix的值
            subevent(5:6) = [str2num(event(i+1).value(2:end)), (event(i+1).sample-event(i).sample)/hdr.Fs];% T1
            subevent(7:8) = [str2num(event(i+2).value(2:end)), (event(i+2).sample-event(i).sample)/hdr.Fs];%resp
            steventinfo = [steventinfo; subevent];
            i = i + 3;
        else
            i = i + 1;
        end
    end
    fprintf('Find %d target event in the trigger file\n', size(steventinfo,1));
    if isnan(steventinfo(end,8)); steventinfo = steventinfo(1:end-1,:);end
    
    
    % ----------------- preprocessing data --------------------------------
    cfg                   = [];
    cfg.dataset           = datafile;
    cfg.dataformat        = 'brainvision_eeg';    
    cfg.trl               = steventinfo;
    cfg                   = ft_definetrial(cfg);
    cfg.headerfile        = datahdr;
    cfg.headerformat      = 'brainvision_vhdr';
    cfg.continuous        = 'yes'; % 用于指定数据是否是连续记录（而非分段数据）
    cfg.bpfilter          = 'yes'; %带通滤波
    cfg.dftfilter         = 'yes'; %陷波滤波
    cfg.bpfreq            = [1 40];%带通范围
    cfg.dftfreq           = 50;    %50Hz电源干扰
    cfg.bpfiltord         = 4;     %使用4阶Butterworth滤波器
    predata               = ft_preprocessing(cfg);   
    % cfg.resamplefs        = 500;  %降采样率
    % cfg.detrend           = 'no';%线性去趋势
    % cfg.demean            = 'no';%去均值
    % cfg.feedback          = 'text';%显示处理进度
    % predata               = ft_resampledata(cfg, predata);
    save(stpredatafile,'predata');
    
    % ------ Artefact rejection 2: EOG, ECG, and so on by ICA -------------
    cfg          = [];
    cfg.method   = 'runica'; % this uses the implementation from EEGLAB
    compdata     = ft_componentanalysis(cfg, predata);
    cfg          = [];
    cfg.layout   = 'myexp.mat';
    cfg.viewmode = 'component';
    ft_databrowser(cfg, compdata);
    colormap(jet);
    comp2reg = input('Which components to reject: ','s');
    compdata.comp2reject = str2num(comp2reg);
    save(sticadatafile, 'compdata');
    close all;
    
    % ---------- select components based on ICA results -------------------
    cfg           = [];
    cfg.component = compdata.comp2reject;
    starjdata     = ft_rejectcomponent(cfg, compdata, predata);
    clear('predata', 'compdata');
    % ------------------- 填补坏通道 --------------------------------------
    %     load('E:\Matlab2020b\MATLAB\R2020b\toolbox\fieldtrip-20250420\template\neighbours\myexp_neighb.mat', 'neighbours');
    %     if ~isempty(badchannels)
    %         cfg                 = [];
    %         cfg.missingchannel  = badchannels;
    %         cfg.layout          = 'myexp.mat';
    %         cfg.method          = 'weighted';
    %         cfg.neighbours      = neighbours;
    %         arjdata             = ft_channelrepair(cfg,arjdata);
    %     end
    % Check data quality visually
    % 配置选项 cfg.method 提供了使用 cfg.method= 'channel' 逐个通道浏览数据通道
    % 使用 cfg.method = 'trial' 逐个试次
    % 使用 cfg.method = 'summary' 一次显示所有数据的可能性
    % cfg.latency 字段确定了与触发信号相关的时间窗口
    cfg            = [];
    cfg.method     = 'channel';
    % cfg.method     = 'trial';
    cfg.trials     = 'all';
    cfg.channel    = 'all';
    starjdata      = ft_rejectvisual(cfg, starjdata);
    % save(starjdatafile, 'starjdata');
    % rereference
    cfg = [];
    cfg.reref      = 'yes';
    cfg.refchannel = {'TP9','TP10'};
    cfg.refmethod  = 'avg';
    starjdata      = ft_preprocessing(cfg, starjdata);
    save(starjdatafile,'starjdata'); 
    clear('starjdata');    

    % =====================================================================
    % ========================== 双目标 ===================================
    i = dtstart;
    while i < size(event,2) 
        if ismember(str2num(event(i).value(2:end)),Cueval) && ismember(str2num(event(i+1).value(2:end)),fixval2) && ismember(str2num(event(i+2).value(2:end)),dttargetval1) && ismember(str2num(event(i+3).value(2:end)),dttargetval2) && ismember(str2num(event(i+4).value(2:end)),dtrespval)
            subevent = nan(1,12);
            subevent(1:4) = [event(i).sample-dtperistim(1)*hdr.Fs, event(i).sample+dtperistim(2)*hdr.Fs, -dtperistim(1)*hdr.Fs, str2num(event(i).value(2:end))];
            % 第一列：线索开始前1秒对应的采样点  第二列：线索开始后5秒对应的采样点 第三列：触发点相对线索的偏移（一般是负数）第四列：线索的marker值
            subevent(5:6)  = [str2num(event(i+1).value(2:end)) (event(i+1).sample-event(i).sample)/hdr.Fs]; % fix
            subevent(7:8)  = [str2num(event(i+2).value(2:end)) (event(i+2).sample-event(i).sample)/hdr.Fs]; % T1
            subevent(9:10) = [str2num(event(i+3).value(2:end)) (event(i+3).sample-event(i).sample)/hdr.Fs]; % T2
            subevent(11:12)= [str2num(event(i+4).value(2:end)) (event(i+4).sample-event(i).sample)/hdr.Fs]; % resp
            dteventinfo = [dteventinfo; subevent];
            i = i + 4;
        else
            i = i + 1;
        end
    end
    fprintf('Find %d target event in the trigger file\n', size(dteventinfo,1));
    if isnan(dteventinfo(end,12)); dteventinfo = dteventinfo(1:end-1,:);end
    
       % ------ preprocessing data according to the conditions ------------
        cfg                   = [];
        cfg.dataset           = datafile;
        cfg.dataformat        = 'brainvision_eeg';
        cfg.trl               = dteventinfo;
        cfg                   = ft_definetrial(cfg);
        cfg.headerfile        = datahdr;
        cfg.headerformat      = 'brainvision_vhdr';
        cfg.continuous        = 'yes';  % 用于指定数据是否是连续记录（而非分段数据）
        cfg.bpfilter          = 'yes';  % 带通滤波
        cfg.dftfilter         = 'yes';  % 陷波滤波
        cfg.bpfreq            = [1 40]; % 带通范围
        cfg.dftfreq           = 50;     % 50Hz电源干扰
        cfg.bpfiltord         = 4;      % 使用4阶Butterworth滤波器
        predata               = ft_preprocessing(cfg);
        % cfg.resamplefs        = 500;%降采样率
        % cfg.detrend           = 'no';%线性去趋势
        % cfg.demean            = 'no';%去均值
        % cfg.feedback          = 'text';%显示处理进度
        % predata               = ft_resampledata(cfg, predata);
        save(dtpredatafile,'predata');
        
        % --- Artefact rejection 2: EOG, ECG, and so on by ICA ------------
        cfg = [];
        cfg.method = 'runica'; % this uses the implementation from EEGLAB
        compdata   = ft_componentanalysis(cfg, predata);
        cfg = [];
        cfg.layout   = 'myexp.mat';
        cfg.viewmode = 'component';
        ft_databrowser(cfg, compdata);
        colormap(jet);
        comp2reg = input('Which components to reject: ','s');
        compdata.comp2reject = str2num(comp2reg);
        save(dticadatafile, 'compdata');
        close all;
        
        % --------- select components based on ICA results ----------------
        cfg           = [];
        cfg.component = compdata.comp2reject;
        dtarjdata     = ft_rejectcomponent(cfg, compdata, predata);
        clear('predata', 'compdata');
        % --------------------- 插补坏通道 --------------------------------
        % load('E:\Matlab2020b\MATLAB\R2020b\toolbox\fieldtrip-20250420\template\neighbours\myexp_neighb.mat', 'neighbours');
        % Check data quality visually
        % 配置选项 cfg.method 提供了使用 cfg.method= 'channel' 逐个通道浏览数据通道
        % 使用 cfg.method = 'trial' 逐个试次
        % 使用 cfg.method = 'summary' 一次显示所有数据的可能性
        % cfg.latency 字段确定了与触发信号相关的时间窗口
        cfg            = [];
        cfg.method     = 'channel';
        % cfg.method     = 'trial';
        cfg.trials     = 'all';
        cfg.channel    = 'all';
        dtarjdata      = ft_rejectvisual(cfg, dtarjdata);
        % save(dtarjdatafile, 'dtarjdata');
        
        % ------------------- rereference ---------------------------------
        cfg = [];
        cfg.reref      = 'yes';
        cfg.refchannel = {'TP9','TP10'};
        cfg.refmethod  = 'avg';
        dtarjdata      = ft_preprocessing(cfg, dtarjdata);
        save(dtarjdatafile,'dtarjdata');
        clear('dtarjdata')       
end
