%% 初始化设置
clearvars; % 清除变量
close all; % 关闭所有图形窗口
clc; % 清除命令窗口内容
ft_defaults; % 初始化 FieldTrip 工具箱

subnames = {'S01';'S02'};
% subnames = {'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S13';'S14';'S15';'S16';'S18';'S20';'S21';'S22'};

cuesname = {'_cued', '_noncued'};
datadir    = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\RawData\';
behdatadir = 'D:\A_YoungPsy_Experiment\Exp\2025\【2025】EEGAB\【2025.4】EEG_AB\EEGData\EEGExpData\';
addpath(behdatadir);

destdir    = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\PreData\'; % 预处理后数据保存路径

peristim = [1 4];

if ~exist(destdir, 'dir');mkdir(destdir); end
if ~exist([destdir '/comp/'],'dir'), mkdir([destdir '/comp/']); end
if ~exist([destdir '/comp/'],'dir'), mkdir([destdir '/comp/']); end

fixval1      = 50;       %单目标任务注视点
sttargetval  = 51 ;      %单目标T1
strespval    = [150 250];%单目标回答（150：正确 250：错误）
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
    
    % read data details
    datahdr   = [datadir hdrfile.name];
    dataevent = [datadir mrkfile.name];
    datafile  = [datadir eegfile.name];
    hdr    = ft_read_header(datahdr,'headerformat','brainvision_vhdr');
    event  = ft_read_event(dataevent,'eventformat','brainvision_vmrk','header',hdr);
    event  = event(strcmp('Stimulus', {event.type}));
    % scan data details
    cfg = [];
    cfg.datafile      = datafile;
    cfg.channel       = 1:1:66;
    cfg.layout        = 'myexp.mat';
    cfg.viewmode      = 'vertical';
    cfg.blocksize     = 20; % time window to browse
    cfg.artifactalpha = 0.8;  % this make the colors less transparent and thus more vibrant
    ft_databrowser(cfg);
    %%%%%%%%%%%%%%%%%%%%%%------ epoch data ------------- %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    file = dir([behdatadir subnames{subn} '*_EEGAB_SOAversion*.mat']);
    load(file.name);
    Seq(subn) = data.expinfo.seq;
    dteventinfo = [];
    steventinfo = [];
    % dual target
    if Seq(subn) == 1
        firstdt = 'S  1';% 这里空两格
    else
        firstdt = 'S  2';
    end
    for dtstart = 1:length(event)
        if strcmp(event(dtstart).value, firstdt)
            i = dtstart+1; % 双目标任务注视点开始的时间
            break;
        end
    end
    % single target
    if strcmp(event(1).value(1:end),'S 54')
        stval = 2; % 如果第一个 event 的 value 满足条件，则从第二个 event 开始
    else
        stval = 1; % 否则从第一个 event 开始
    end
    %%%%%%%%%%%%%%%%%——单目标——%%%%%%%%%%%%%%%%%%%%%
        %%%%%----以T1为零点----%%%%%%%%%%
%         while stval< i   % i1是注视点
%             if ismember(str2num(event(stval).value(2:end)),fixval1) 
%                 subevent = nan(1,6);  
%                 subevent(1:4) = [event(stval+1).sample-peristim(1)*hdr.Fs, event(stval+1).sample+peristim(2)*hdr.Fs, -peristim(1)*hdr.Fs, str2num(event(stval+1).value(2:end))]; % stval+1是T1
%                 % 第一列：T1开始时间点 第二列：T1结束时间点 第三列：触发点相对T1的偏移（一般是负数）第四列：T1的值
% %                 j = 2;
%                 while 1
%                     if (stval+2)> i || ismember(str2num(event(stval+2).value(2:end)),fixval1); break; end
%                     if ismember(str2num(event(stval+2).value(2:end)),strespval); subevent(5:6) = [str2num(event(stval+2).value(2:end)), (event(stval+2).sample-event(stval+1).sample)/hdr.Fs]; end;
%                     % 判断T1 是否正确，将数据保存在subevent(5:6)，subevent(5)保存的是mark，subevent(6)保存的是相对于T1的时间
% %                     j = j + 1;
%                 end
%                 steventinfo = [steventinfo; subevent];
%                 stval = stval + 2;
%             else
%                 stval = stval + 1;
%             end
%         end
%         fprintf('Find %d target event in the trigger file\n', size(steventinfo,1));
%         if isnan(steventinfo(end,6)); steventinfo = steventinfo(1:end-1,:);end
    %%%---以注视点为零点----
    while stval< i
        if ismember(str2num(event(stval).value(2:end)),fixval1)
            subevent = nan(1,8);
            subevent(1:4) = [event(stval).sample-peristim(1)*hdr.Fs, event(stval).sample+peristim(2)*hdr.Fs, -peristim(1)*hdr.Fs, str2num(event(stval).value(2:end))];
            % 第一列：注视点开始时间点（基于样本索引）第二列：注视点结束时间点
            % 第三列：触发点相对注视点的偏移（一般是负数）第四列：注视点的值
            j = 1;
            while 1
                if (stval+j)> i || ismember(str2num(event(stval+j).value(2:end)),fixval1); break; end
                if ismember(str2num(event(stval+j).value(2:end)),sttargetval); subevent(5:6) = [str2num(event(stval+j).value(2:end)), (event(stval+j).sample-event(stval).sample)/hdr.Fs]; end;
                % T1
                % 判断是否是T1，如果是T1，则将数据保存在subevent(5:6)，subevent(5)保存的是mark，subevent(6)保存的是相对于注视点的时间
                if ismember(str2num(event(stval+j).value(2:end)),strespval); subevent(7:8) = [str2num(event(stval+j).value(2:end)), (event(stval+j).sample-event(stval).sample)/hdr.Fs]; end;
                % 判断T1 是否正确，将数据保存在subevent(7:8)，subevent(7)保存的是mark，subevent(8)保存的是相对于注视点的时间
                j = j + 1;
            end
            steventinfo = [steventinfo; subevent];
            stval = stval + j;
        else
            stval = stval + 1;
        end
    end
    fprintf('Find %d target event in the trigger file\n', size(steventinfo,1));
    if isnan(steventinfo(end,8)); steventinfo = steventinfo(1:end-1,:);end
    
    % preprocessing data
    cfg                   = [];
    cfg.dataset           = datafile;
    cfg.dataformat        = 'brainvision_eeg';
    
    cfg.trl               = steventinfo;
    cfg                   = ft_definetrial(cfg);
    cfg.headerfile        = datahdr;
    cfg.headerformat      = 'brainvision_vhdr';
    cfg.continuous        = 'yes';
    cfg.bpfilter          = 'yes';%带通滤波
    cfg.dftfilter         = 'yes';%陷波滤波
    cfg.bpfreq            = [1 40];%带通范围
    cfg.dftfreq           = 50;%50Hz电源干扰
    cfg.bpfiltord         = 4;%使用4阶Butterworth滤波器
    predata               = ft_preprocessing(cfg);   
%     cfg.resamplefs        = 500;%降采样率
%     cfg.detrend           = 'no';%线性去趋势
%     cfg.demean            = 'no';%去均值
%     cfg.feedback          = 'text';%显示处理进度
%     predata               = ft_resampledata(cfg, predata);
    save(stpredatafile,'predata');
    
    % Artefact rejection 2: EOG, ECG, and so on by ICA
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
    
    % select components based on ICA results
    cfg           = [];
    cfg.component = compdata.comp2reject;
    starjdata       = ft_rejectcomponent(cfg, compdata, predata);
    clear('predata', 'compdata');
    load('E:\Matlab2020b\MATLAB\R2020b\toolbox\fieldtrip-20250420\template\layout\myexp_neighb.mat', 'neighbours');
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
    %         cfg.method     = 'trial';
    cfg.trials     = 'all';
    cfg.channel    = 'all';
    starjdata      = ft_rejectvisual(cfg, starjdata);
    save(starjdatafile, 'starjdata');
    % rereference
    cfg = [];
    cfg.reref      = 'yes';
    cfg.refchannel = {'TP9','TP10'};
    cfg.refmethod  = 'avg';
    starjdata      = ft_preprocessing(cfg, starjdata);
    save(starjdatafile,'starjdata'); 
    clear('starjdata');    

    
    %%%%%%%%%%%%%%%%%——双目标——%%%%%%%%%%%%%%%%%%%%
    %%%%%%%%%%--以注视点为零点---%%%%%%%%%%%%%%%%%%
    while true
        if i>size(event,2); break; end
        if ismember(str2num(event(i).value(2:end)),fixval2)
            subevent = nan(1,10);
            subevent(1:4) = [event(i).sample-peristim(1)*hdr.Fs, event(i).sample+peristim(2)*hdr.Fs, -peristim(1)*hdr.Fs, str2num(event(i).value(2:end))];
            % 第一列：注视点开始时间点（基于样本索引）第二列：注视点结束时间点
            % 第三列：触发点相对注视点的偏移（一般是负数）第四列：注视点的值
            j = 1;
            while 1
                if (i+j)>size(event,2) || ismember(str2num(event(i+j).value(2:end)),fixval2); break; end
                if ismember(str2num(event(i+j).value(2:end)),dttargetval1); subevent(5:6) = [str2num(event(i+j).value(2:end)), (event(i+j).sample-event(i).sample)/hdr.Fs]; end;
                % T1
                % 判断是否是T1，如果是T1，则将数据保存在subevent(5:6)，subevent(5)保存的是mark，subevent(6)保存的是相对于注视点的时间
                if ismember(str2num(event(i+j).value(2:end)),dttargetval2); subevent(7:8) = [str2num(event(i+j).value(2:end)), (event(i+j).sample-event(i).sample)/hdr.Fs]; end;
                % T2
                % 判断是否是T2，如果是T2，则将数据保存在subevent(7:8)，subevent(7)保存的是mark，subevent(8)保存的是相对于注视点的时间
                if ismember(str2num(event(i+j).value(2:end)),dtrespval); subevent(9:10) = [str2num(event(i+j).value(2:end)), (event(i+j).sample-event(i).sample)/hdr.Fs]; end;
                % T1 or T2 resp
                % 判断T1 and T2是否正确，将数据保存在subevent(9:10)，subevent(9)保存的是mark，subevent(10)保存的是相对于注视点的时间
                j = j + 1;
            end
            dteventinfo = [dteventinfo; subevent];
            i = i + j;
        else
            i = i + 1;
        end
    end
    fprintf('Find %d target event in the trigger file\n', size(dteventinfo,1));
    if isnan(dteventinfo(end,10)); dteventinfo = dteventinfo(1:end-1,:);end
    
       % preprocessing data according to the conditions
        cfg                   = [];
        cfg.dataset           = datafile;
        cfg.dataformat        = 'brainvision_eeg';
        cfg.trl               = dteventinfo;
        cfg                   = ft_definetrial(cfg);
        cfg.headerfile        = datahdr;
        cfg.headerformat      = 'brainvision_vhdr';
        cfg.continuous        = 'yes';
        cfg.bpfilter          = 'yes';%带通滤波
        cfg.dftfilter         = 'yes';%陷波滤波
        cfg.bpfreq            = [1 40];%带通范围
        cfg.dftfreq           = 50;%50Hz电源干扰
        cfg.bpfiltord         = 4;%使用4阶Butterworth滤波器
        predata               = ft_preprocessing(cfg);
%         cfg.resamplefs        = 500;%降采样率
%         cfg.detrend           = 'no';%线性去趋势
%         cfg.demean            = 'no';%去均值
%         cfg.feedback          = 'text';%显示处理进度
%         predata               = ft_resampledata(cfg, predata);
        save(dtpredatafile,'predata');
        
        % Artefact rejection 2: EOG, ECG, and so on by ICA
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
        
        % select components based on ICA results
        cfg           = [];
        cfg.component = compdata.comp2reject;
        dtarjdata     = ft_rejectcomponent(cfg, compdata, predata);
        clear('predata', 'compdata');
        load('E:\Matlab2020b\MATLAB\R2020b\toolbox\fieldtrip-20250420\template\layout\myexp_neighb.mat', 'neighbours');
        % Check data quality visually
        % 配置选项 cfg.method 提供了使用 cfg.method= 'channel' 逐个通道浏览数据通道
        % 使用 cfg.method = 'trial' 逐个试次
        % 使用 cfg.method = 'summary' 一次显示所有数据的可能性
        % cfg.latency 字段确定了与触发信号相关的时间窗口
        cfg            = [];
        cfg.method     = 'channel';
%       cfg.method     = 'trial';
        cfg.trials     = 'all';
        cfg.channel    = 'all';
        dtarjdata      = ft_rejectvisual(cfg, dtarjdata);
        save(dtarjdatafile, 'dtarjdata');
        
        % rereference
        cfg = [];
        cfg.reref      = 'yes';
        cfg.refchannel = {'TP9','TP10'};
        cfg.refmethod  = 'avg';
        dtarjdata      = ft_preprocessing(cfg, dtarjdata);
        save(dtarjdatafile,'dtarjdata');
        clear('dtarjdata')       
end




