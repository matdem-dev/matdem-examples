clear;

% ---- 通过网格填充工具生成山体滑坡二维模型 ------
% 读取高程区域用于定义滑坡模型的二维区域
lSurf = load('slope/layer surface.txt');

curveLow = lSurf(:,[1,3]);
curveMid = lSurf(:, [7,9]);
curveHigh = lSurf(:, [10,12]);

figure();
hold on
plot(curveLow(:,1), curveLow(:,2));
plot(curveMid(:,1), curveMid(:,2));
legend('low', 'high');
hold off

% 山体几何区域
surfX = [0; curveLow(:,1); flip(curveMid(:,1)); 0];
surfY = [0; curveLow(:,2); flip(curveMid(:,2)); curveMid(1,2)];

figure();
hold on;

% 颗粒半径
ballR = 0.5;        % 颗粒平均半径
noiseRate = 0.01;   % 控制粒径分散程度的噪声系数，值越大粒径越分散

pk = Tool_ParticlePacking();    % 初始化填充工具
pk.setPolygonGeometry(surfX, surfY);  % 设置山体的二维几何
slopeObj = pk.buildPackingObj(ballR, noiseRate, 1); % 生成山体颗粒模型
pk.showMesh('#6dbaee');      % 绘制网格
pk.summary();       % 打印网格填充摘要

pk.setRectGeometry(15, 20, 20, 25);
rectObj = pk.buildPackingObj(ballR, noiseRate, 1); % 生成矩形滑坡源
pk.showMesh('#ee6d79');      % 绘制网格

pk.setCircleGeometry(6, 35, 4);
circleObj = pk.buildPackingObj(ballR, noiseRate, 1); % 生成圆形滑坡源
sourceObj = mfs.combineObj(rectObj, circleObj);     % 组合起来
pk.showMesh('#eee16d');      % 绘制网格
legend('山体', '滑坡源1', '滑坡源2')
hold off;

% ---- 将山体和滑坡源添加到obj_Box ----
% 创建一个用于导入模型的空箱子
B = obj_Box;
B.name = 'PkSlope';
B.GPUstatus = 'auto';
B.sampleW = max(curveLow(:,1));
B.sampleL = 0;
B.sampleH = max(curveMid(:,2))*2;
B.isSample = 0;     % 不添加样品颗粒
B.isClump = 0;
B.ballR = ballR;
B.setType('topPlaten'); % 创建压力板充当临时模型单元
B.buildInitialModel();

d = B.d;
slopeID = d.addElement(1, slopeObj, 'wall');
sourceId = d.addElement(1, sourceObj, 'model');
d.delElement(d.GROUP.topPlaten);    % 删去顶部压力板
d.addGroup('slope', slopeID);
d.addGroup('source', sourceId);
d.setGroupId();
d.showB = 3;    % 启用显示自定义墙单元

% 保存
d.mo.setGPU('off');
d.clearData();
save(['TempModel/' B.name '1.mat'], 'B', 'd', 'pk');
save(['TempModel/' B.name '1R' num2str(B.ballR) '-noise' num2str(noiseRate) 'aNum', num2str(d.aNum), '.mat']);

d.calculateData();
d.show('groupId');