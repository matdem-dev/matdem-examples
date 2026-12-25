%% 第一步：底土制样
clear; % 清理上一步的工作区变量
clc; % 清空命令窗口
root = pwd; % 以 MatDEM 当前工作目录读取案例文件

global ROAD_CASE_FAILURE % 接收传统 EXE 中辅助函数记录的异常
ROAD_CASE_FAILURE=[];
clear global ROAD_CASE_ACTIONS ROAD_CASE_DEPTH % 清空上次运行缓存的动作和调用层级
f.define('fun/RoadTrainingDRCase.m'); % 登记 fun 目录中的案例辅助函数
f.run('fun/RoadTrainingDRCase.m','setup',{root}); % 检查案例所需运行环境
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
%% 参数与路径
p.caseName = 'RoadTraining_UINew'; % 三步共用的案例目录名，改名时同步修改后两步
p.soilRadius = 0.020; % 底土颗粒半径，m
p.roadLength = 2.40; % 沿行车方向的模型总长，m
p.roadWidth = 0.64; % 沿横向的模型宽度，m
p.endLength = 0.32; % 每端原路板的长度，m
p.soilHeight = 0.24; % 裁切后保留的底土高度，m
p.foundationCompaction = 3; % 压密次数
p.randomSeed = 20261017; % 固定随机种子，便于复现颗粒配置
p.GPULevel = 5; % 设定原生 GPU 计算等级
p.liveView = ~strcmp(getenv('MATDEM_ROAD_BATCH'),'1'); % 交互模式显示过程图，批处理可关闭

assert(p.soilRadius > 0 && p.roadLength > 2 * p.endLength && p.roadWidth > 2 * p.soilRadius, '基础几何或颗粒半径无效。');
modelFolder = ['TempModel/' p.caseName]; % 底土模型存入 TempModel 案例目录
dataFolder = [modelFolder '/Step1']; % 第一步过程帧目录
%% 创建并压密底土
rng(p.randomSeed, 'twister'); % 初始化制样随机序列
B = obj_Box; % 创建原生箱体制样对象
B.name = p.caseName; % 设置模型名称
p.backendMode='gpu';p.particleBackend='gpu'; % 复测默认使用原生GPU Level 5；可改为auto在第二步测速。
B.GPUstatus = 'on'; % 初始制样启用 GPU
B.ballR = p.soilRadius; % 把底土标称半径传给制样对象
B.distriRate = 0.20; % 原生制样粒径离散率
B.isClump = 0; % 底土由独立球颗粒构成
B.isSample = 1; % 启用试样模式
B.sampleW = p.roadLength; % 箱体 X 向尺寸采用道路长度
B.sampleL = p.roadWidth; % 箱体 Y 向尺寸采用道路宽度

B.sampleH = p.soilHeight + 0.25; % 给沉积和压密留出额外制样高度
B.setType('topPlaten'); % 使用带顶压板的箱体

B.buildInitialModel(); % 生成箱体边界和初始颗粒
B.setUIoutput(); % 将 MatDEM 运行消息接到当前界面
d = B.d; % 取得制样对象中的建模对象

d.mo.setShear('off'); % 制样阶段关闭切向受力
f.run('fun/RoadTrainingDRCase.m','applyBackend',{d.mo,p});
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
d.mo.GPULevel = 5;
B.gravitySediment(); % 在重力下沉积颗粒
B.compactSample(p.foundationCompaction); % 按指定次数压密底土
assert(gather(d.mo.GPULevel) == 5, '沉积或压密过程中GPULevel发生变化。');
%% 裁切与分组
d.mo.setShear('on'); % 恢复后续计算所需的切向受力
d.mo.setGPU('unfixed'); % 准备切换 GPU 状态
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
d.calculateData(); % 更新原生接触和模型数据
d.getModel(); % 将求解器当前模型同步到建模对象
d.delElement('topPlaten'); % 制样结束后移除顶压板
if ~isempty(d.GROUP.topB)
    d.delElement('topB'); % 清除剩余上边界颗粒
end
sampleId = d.GROUP.sample;
assert(max(d.mo.aZ(sampleId) + d.mo.aR(sampleId)) >= p.soilHeight, '底土高度不足。');
removeId = sampleId(d.mo.aZ(sampleId) + d.mo.aR(sampleId) > p.soilHeight); % 找出球顶高于设计标高的颗粒
if ~isempty(removeId)
    d.delElement(removeId); % 把堆体裁到设计高度
end
ids = (1:d.aNum - 1)'; % 取实际单元编号，跳过占位单元
d.mo.aX(ids) = d.mo.aX(ids) - p.roadLength / 2; % 把模型沿 X 平移到中心坐标
d.mo.aY(ids) = d.mo.aY(ids) - p.roadWidth / 2; % 把模型沿 Y 平移到中心坐标
sampleId = d.GROUP.sample;
middle = abs(d.mo.aX(sampleId)) <= p.roadLength / 2 - p.endLength; % 按道路长度划分中间土体和两端支承区
d.addGroup('softSoil', sampleId(middle)); % 中部活动底土，后续承受填料和轮载
d.addGroup('endSupport', sampleId(~middle)); % 两端底土作为路板支承区
d.GROUP.temporaryFill = []; % 预留填料组，第二步分批填入
d.mo.setNearbyBall(); % 按当前颗粒位置重建邻居表
d.setStandarddT(); % 按裁切后的模型设置原生时间步
d.setStandardVis(); % 设置原生标准数值阻尼
d.mo.zeroBalance(); % 清理旧的平衡运动状态
%% 保存底土模型
rec.folder = [dataFolder '/' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))]; % 建立本次运行专用帧目录
mkdir(rec.folder);
rec.step = 1; % 标记帧所属的阶段
rec.index = 0; % 帧编号从零开始
rec.interval = 0.02; % 给后处理保留物理时间采样间隔
rec.startTime = gather(d.mo.totalT); % 保存本阶段起始物理时间
rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, '底土制备完成'}); % 记录底土制样的最终颗粒状态
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end

f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end

if p.liveView
    previousData = d.data; % 保留原模型的显示数据
    previousSetData = d.mo.SET.setData; % 保存原有显示数据状态标志
    d.data = struct('showFilter',true(d.aNum,1)); % 显示全部颗粒，使用临时绘图数据
    d.mo.SET.setData = 1; % 直接用当前绘图数据，避免额外整理模型
    d.show('aR'); % 颗粒半径
    d.data = previousData; % 还原原模型的显示数据
    d.mo.SET.setData = previousSetData; % 恢复原有显示状态
end
save([modelFolder '/RoadStep1_Soil.mat'], 'B', 'd', 'p', 'rec', '-v7.3'); % 保存底土、配置和帧索引供第二步读取
fprintf('第一步完成：%s\n', [modelFolder '/RoadStep1_Soil.mat']);
