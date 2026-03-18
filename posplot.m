rect_width = 0.05;  % 矩形的宽度
rect_height = 0.05; % 矩形的高度

figure;
% scatter(lay.pos(:,1), lay.pos(:,2), 100, 'filled', 'MarkerFaceColor', 'b'); % 绘制电极点
hold on;

% 标注电极名称
for i = 1:length(lay.label)
    rect_x = lay.pos(i,1) - rect_width/2;
    rect_y = lay.pos(i,2) - rect_height/2;
    
    % 绘制矩形
    rectangle('Position', [rect_x, rect_y, rect_width, rect_height], ...
              'FaceColor', 'w', 'EdgeColor', 'w', 'LineWidth', 1);
    text(lay.pos(i,1), lay.pos(i,2), lay.label{i}, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'Color', 'b', 'FontWeight', 'bold', 'FontSize', 8);
end

% 绘制头皮轮廓（如果有 outline 变量）
    plot(lay.outline{1}(:,1), lay.outline{1}(:,2), 'k-', 'LineWidth', 2);

% 绘制 mask 区域（如果有 mask 变量）
if exist('mask', 'var')
    % 假设 mask 是一个逻辑矩阵，标记有效区域
    % 这里可以绘制 mask 的边界（需要进一步处理）
    contour(lay.mask, 1, 'r', 'LineWidth', 1);
end

% 美化图形
title('EEG Electrode Layout (EasyCap-M10)');
axis equal;
axis off;
grid off;
hold off;