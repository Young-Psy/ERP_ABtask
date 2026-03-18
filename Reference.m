%% 由于
subnames = {'S01';'S02';'S03';'S04';'S05';'S07';'S08';'S09';'S10';'S11';'S13';'S14';'S15';'S16';'S18';'S20';'S21';...
    'S22';'S23';'S25';'S26';'S27';'S28';'S29';'S30';'S31';'S32';'S34';'S35';'S36';'S37';'S38'};

datadir     = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\PreData\';
cd(datadir)
destdir     = 'D:\A_YoungPsy_Experiment\Exp\2025\EEGAB_dataAnalysis\PreData\Reference\'; % 预处理后数据保存路径
if ~exist(destdir, 'dir');mkdir(destdir); end


for subn = 1:length(subnames)
    load(fullfile(datadir, ['starj_' subnames{subn} '.mat']), 'starjdata');
    cfg             = [];
    cfg.reref       = 'yes';
    cfg.refchannel  = {'TP9','TP10'};
    cfg.refmethod   = 'avg';
    cfg.channel     = {'all','-IO'};
    segdata         = ft_preprocessing(cfg, starjdata);
    save(fullfile(destdir, ['starj_' subnames{subn} '.mat']), 'segdata');  
    clear('starjdata')
    clear('segdata')
end

for subn = 1:length(subnames)
    load([datadir 'dtarj_' subnames{subn} '.mat'], 'dtarjdata');
    cfg             = [];
    cfg.reref       = 'yes';
    cfg.refchannel  = {'TP9','TP10'};
    cfg.refmethod   = 'avg';
    cfg.channel     = {'all','-IO'};
    segdata         = ft_preprocessing(cfg, dtarjdata);
    save(fullfile(destdir, ['dtarj_' subnames{subn} '.mat']), 'segdata');          
    clear('dtarjdata')
    clear('segdata')
end