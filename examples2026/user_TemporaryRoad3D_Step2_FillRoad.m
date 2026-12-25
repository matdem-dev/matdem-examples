%% 第二步：铺板与填筑
clear; % 清理上一步的工作区变量
clc; % 清空命令窗口
step2WallClock=tic; % 记录第二步从启动到保存的实际耗时
root = pwd; % 以 MatDEM 当前工作目录读取案例文件
global ROAD_CASE_FAILURE % 接收传统 EXE 中辅助函数记录的异常
ROAD_CASE_FAILURE=[];
clear global ROAD_CASE_ACTIONS ROAD_CASE_DEPTH % 清空上次运行缓存的动作和调用层级
f.define('fun/RoadTrainingDRCase.m'); % 登记 fun 目录中的案例辅助函数
f.run('fun/RoadTrainingDRCase.m','setup',{root}); % 检查案例所需运行环境
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
caseName = 'RoadTraining_UINew';
modelFolder = ['TempModel/' caseName];
load([modelFolder '/RoadStep1_Soil.mat'], 'B', 'p'); % 读取第一步底土和基础几何参数
p.caseName=caseName;
B.setUIoutput(); % 将 MatDEM 运行消息接到当前界面
d = B.d; % 取得制样对象中的建模对象
d.mo.setGPU('unfixed'); % 准备切换 GPU 状态
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
d.getModel(); % 将求解器当前模型同步到建模对象
%% 填筑参数
p.fillRadius = 0.020; % 填料标称半径，m
p.liveView = ~strcmp(getenv('MATDEM_ROAD_BATCH'),'1'); % 交互模式显示过程图，批处理可关闭
p.fillRadiusRange = [1.0, 1.25]; % 实际半径倍率
p.fillHeight = 0.20; % 缺口设计填筑厚度，m
p.roadTop = p.soilHeight + p.fillHeight; % 道路设计顶面标高，m
p.materialPreset = 'Soil1Foundation_Soil1Fill_StrongRockRoad_v1'; % 记录本次材料组合，第三步用它选择胎面接触处理
p.solidFraction = 0.60; % 按固体体积分数折算所需颗粒总体积
p.feedBatchCount = 3; % 落料批数
p.feedClearance = 2*p.fillRadius*max(p.fillRadiusRange); % 释放区底部与现有料面的净空，m
p.feedCloudHeight = 0; % 人为指定的最小释放云高，零表示由本批颗粒估算
p.feedCloudSolidFraction = 0.25; % 估算松散释放云高度所用的固体体积分数
p.fillSaveInterval = 0.02; % 物理帧间隔，s
p.preparationDamping = 0.1; % 制样沉降阶段的附加阻尼参数
p.airborneDamping = 0; % 空中颗粒附加阻尼，零表示关闭
p.dampingCheckInterval = 0.005; % 落料期间检查阻尼状态的物理时间间隔，s

p.tailCleanupMode = 'quench'; % 仅在settlementMethod='physical'时使用少量残余粒模式。
p.settlementMethod = 'majorityReady'; % 多数已落稳即可通车；'physical'仍使用严格平衡。
p.majorityFraction = 0.95; % 填料支撑、填料低速、活动土体低速比例均需满足。
p.majoritySpeed = 0.005; % m/s，低速颗粒判定。
p.majorityStableChecks = 2; % 连续满足多数稳定；不再等待极少数颗粒。
p.settlementCheckInterval = 0.002; % 沉降检查的物理时间间隔，s；连续通过次数见对应参数
p.relaxationStableChecks = 2; % 以高度变化判断松弛完成所需的连续检查次数
p.settlementCheckpointSeconds = 60; % 墙钟存盘间隔，不限制计算时长或步数。
p.reboundRelaxationTime = 0.02; % 恢复标准阻尼后的回弹松弛时间，s
p.tailCleanupFraction = 0.02; % 处理条件：残余颗粒数及质量均不超过填料的2%，不是颗粒总数上限。
p.tailCleanupSpeed = 0.005; % m/s；高于此速度的填料才视为残余运动颗粒。
p.tailBulkRmsSpeed = 0.001; % m/s；排除残余颗粒后，所有活动土体的RMS必须低于此值。
p.tailBulkDriftRadii = 0.02; % 相邻检查之间，填料球心中位高度变化小于中位半径的2%。
p.tailStableChecks = 3; % 连续满足主体稳定的检查次数；清零后仍另做原有标准阻尼验证。

assert(p.fillRadius > 0 && all(p.fillRadiusRange > 0) && p.fillRadiusRange(2) >= p.fillRadiusRange(1), '填料粒径参数无效。');

%% 设置材料
soilValues = load('Mats/Soil1.txt'); % 从 Mats 读取底土所用 Soil1 的材料参数
fillValues = soilValues; % 沿用底土参数作为填料材料起点
fillValues([3 4]) = 0; % 将这两个胶结强度项置零，得到松散填料
roadValues = load('Mats/StrongRock.txt'); % 从 Mats 读取完整路板的 StrongRock 参数
p.materialValues = struct('foundation', soilValues, 'fill', fillValues, 'road', roadValues); % 保存各材料的原始数值，便于复查
soilMat = material('Soil1', soilValues, p.soilRadius); % 按底土粒径将 Soil1 换算为颗粒材料
fillMat = material('LooseSoil1', fillValues, p.fillRadius); % 按填料粒径建立无胶结材料
roadMat = material('StrongRock', roadValues, p.soilRadius); % 按路板颗粒半径建立 StrongRock 材料
soilMat.Id = 1;
fillMat.Id = 2;
roadMat.Id = 3;
d.Mats = {soilMat, fillMat, roadMat}; % 登记底土、填料及路板材料
d.setGroupMat('softSoil', 'Soil1'); % 给中部底土组指定材料
d.setGroupMat('endSupport', 'Soil1'); % 给路板下的支承土组指定材料
d.groupMat2Model({'softSoil', 'endSupport'}, 1); % 把分组材料写入求解器
d.addFixId('XYZ', d.GROUP.endSupport); % 固定两端支承颗粒
%% 铺设两端路板
roadNames = {'leftRoad', 'rightRoad'};
for side = 1:2
    road = mfs.denseModel(0.75, @mfs.makeBox, p.endLength, p.roadWidth, p.fillHeight, p.soilRadius); % 用原生密集堆积生成一端的路板颗粒
    xStart = -p.roadLength / 2 + (side - 1) * (p.roadLength - p.endLength); % 根据左右端确定路板的 X 向起点
    road.X = road.X - min(road.X) + p.soilRadius + xStart; % 将路板移到指定端部
    road.Y = road.Y - min(road.Y) + p.soilRadius - p.roadWidth / 2; % 将路板沿宽度居中
    road.Z = road.Z - min(road.Z) + p.soilRadius + p.soilHeight; % 将路板放到设计底土标高之上
    ids = d.addElement('StrongRock', road);
    d.addGroup(roadNames{side}, ids);
    d.setClump(roadNames{side}); % 把每端路板定义为一个刚性颗粒团
    d.addFixId('XYZ', ids); % 约束路板整体运动
end
soilId = d.GROUP.softSoil;
boundary = d.mo.aZ(soilId) < 1.5 * p.soilRadius | abs(d.mo.aY(soilId)) > p.roadWidth / 2 - 1.5 * p.soilRadius; % 识别底部和两侧需要约束的底土颗粒
d.addFixId('XYZ', soilId(boundary)); % 固定底土边界
d.mo.isFrame = 0; % 停用原箱体边框显示或统计标志
d.mo.isClump = 1; % 启用求解器的颗粒团设置
d.mo.setNearbyBall(); % 按当前颗粒位置重建邻居表
d.setStandardVis(); % 设置原生标准数值阻尼
d.connectGroup('softSoil'); % 按底土材料建立组内胶结
f.run('fun/RoadTrainingDRCase.m','setTimeStep',{d}); % 按当前材料和粒径重新确定积分时间步
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
d.mo.zeroBalance(); % 清理旧的平衡运动状态
p=f.run('fun/RoadTrainingDRCase.m','selectBackend',{d,p}); % 读取指定后端，auto 时可进行测速
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end

%% 底土平衡
dataFolder = [modelFolder '/Step2'];
rec.folder = [dataFolder '/' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))]; % 建立本次运行专用帧目录
mkdir(rec.folder);
rec.step = 2; % 标记帧所属的阶段
rec.index = 0; % 帧编号从零开始
rec.interval = p.fillSaveInterval; % 给后处理保留物理时间采样间隔
rec.startTime = gather(d.mo.totalT); % 保存本阶段起始物理时间
f.run('fun/RoadTrainingDRCase.m','prepareParticles',{d.mo,p}); % 切换所选后端并恢复原生颗粒计算
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
moving = setdiff(soilId, d.mo.FixZId); % 只取竖向未固定的中部底土进行平衡
[rec, bareHistory] = f.run('fun/RoadTrainingDRCase.m','equilibrate',{d, moving, [], rec, '落料前底土平衡'}); % 先平衡底土，再加入填料
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
save([modelFolder '/RoadStep2_BeforeFill.mat'], 'B', 'd', 'p', 'rec', 'bareHistory', '-v7.3'); % 保存落料前的模型和底土平衡记录
%% 生成填料粒径
assert(isscalar(p.feedBatchCount)&&isfinite(p.feedBatchCount)&&p.feedBatchCount>=1&&p.feedBatchCount==round(p.feedBatchCount),'落料次数必须为正整数。');
rng(p.randomSeed, 'twister');
leftId = d.GROUP.leftRoad;
rightId = d.GROUP.rightRoad;
xLeft = max(d.mo.aX(leftId) + d.mo.aR(leftId)); % 由左路板球面确定缺口左边界
xRight = min(d.mo.aX(rightId) - d.mo.aR(rightId)); % 由右路板球面确定缺口右边界
targetVolume = (xRight - xLeft) * p.roadWidth * p.fillHeight * p.solidFraction; % 将缺口体积折算为填料固体总体积
radii = zeros(0, 1);
volume = 0;
while volume < targetVolume
    radius = p.fillRadius * (p.fillRadiusRange(1) + diff(p.fillRadiusRange) * rand); % 在给定倍率范围内随机抽取半径
    radii(end + 1, 1) = radius;
    volume = volume + 4 * pi / 3 * radius^3; % 累计球体积，达到目标体积后结束生成
end
batchEdges = round(linspace(0, numel(radii), p.feedBatchCount + 1)); % 按颗粒编号将粒径列表分批
fprintf('底土及路板%d颗，待投填料%d颗，预计总计%d颗；分%d批投放。\n',d.mo.mNum,numel(radii),d.mo.mNum+numel(radii),p.feedBatchCount);
%% 分批落料
for batch = 1:p.feedBatchCount
    d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
    rr = radii(batchEdges(batch) + 1:batchEdges(batch + 1)); % 取本批颗粒的半径
    if isempty(rr),continue;end % 次数多于颗粒数时跳过空批，不限制总次数。
    gapSoil = soilId(d.mo.aX(soilId) > xLeft & d.mo.aX(soilId) < xRight);
    surfaceId = [gapSoil(:); d.GROUP.temporaryFill(:)]; % 合并缺口内底土与此前已放入的填料
    top = max(d.mo.aZ(surfaceId) + d.mo.aR(surfaceId)); % 以当前堆体最高球面确定释放标高
    area = (xRight - xLeft - 2 * max(rr)) * (p.roadWidth - 2 * max(rr)); % 扣除颗粒半径占用后估算可用释放面积
    assert(isfinite(area) && area > 0, '颗粒直径超过有效落料区域。');
    cloudHeight = max(p.feedCloudHeight, 2 * max(rr) + sum(4 * pi / 3 * rr.^3) / (area * p.feedCloudSolidFraction)); % 由本批实体体积和预设稀疏程度估算释放云高度
    lo = [xLeft, -p.roadWidth / 2, top + p.feedClearance]; % 释放区坐标下界
    hi = [xRight, p.roadWidth / 2, top + p.feedClearance + cloudHeight]; % 释放区坐标上界
    assert(all(hi - lo > 2 * max(rr)), '落料空间小于颗粒直径。');
    xyz = zeros(numel(rr), 3);
    for particle = 1:numel(rr)
        accepted = false;
        while ~accepted
            candidate = lo + rr(particle) + rand(1, 3) .* (hi - lo - 2 * rr(particle)); % 在释放区为该颗粒随机抽取球心
            gap = sqrt(sum((xyz(1:particle - 1, :) - candidate).^2, 2)) - rr(1:particle - 1) - rr(particle); % 计算候选球与已放置球的表面净距
            if all(gap > 1e-5) % 只有与已放置颗粒均留有净距才接受
                xyz(particle, :) = candidate;
                accepted = true;
            end
        end
    end
    cloud = struct('X', xyz(:, 1), 'Y', xyz(:, 2), 'Z', xyz(:, 3), 'R', rr); % 整理成 MatDEM 可加入的散球几何
    ids = d.addElement('LooseSoil1', cloud);
    d.addGroup('temporaryFill', [d.GROUP.temporaryFill(:); ids(:)]); % 将本批和此前填料合并到同一组
    d.mo.setNearbyBall(); % 按当前颗粒位置重建邻居表
    f.run('fun/RoadTrainingDRCase.m','setTimeStep',{d}); % 按当前材料和粒径重新确定积分时间步
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    d.setStandardVis(); % 设置原生标准数值阻尼
    d.breakGroup('temporaryFill'); % 解除填料组胶结，保留颗粒接触
    fillId = d.GROUP.temporaryFill;
    d.mo.zeroBalance(); % 清理旧的平衡运动状态
    p=f.run('fun/RoadTrainingDRCase.m','selectBackend',{d,p}); % 读取指定后端，auto 时可进行测速
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    fprintf('完整模型后端选择：%s；颗粒%d，稳定时间步%.6g s。\n',p.particleBackend,d.mo.mNum,gather(d.mo.dT));
    f.run('fun/RoadTrainingDRCase.m','prepareParticles',{d.mo,p}); % 切换所选后端并恢复原生颗粒计算
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, sprintf('第%d批释放', batch)}); % 记录本批松散颗粒释放时的状态
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    gravity = gather(median(abs(d.mo.mGZ(ids) ./ d.mo.mM(ids)))); % 由颗粒重力与质量估算实际重力加速度
    flightTime = sqrt(2 * max(xyz(:, 3) - rr - top) / gravity); % 按本批最大落距估算自由落体时间
    fprintf('第%d批：释放云厚%.4f m，自由落体投料间隔%.4f s。\n', batch, cloudHeight, flightTime);
    [rec, batchHistory] = f.run('fun/RoadTrainingDRCase.m','deposit',{d, rec, p, flightTime, false, sprintf('第%d批下落', batch),B}); % 计算本批下落并保存运动帧
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
    f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    save([modelFolder '/RoadStep2_Batch' num2str(batch) '.mat'], 'B', 'd', 'p', 'rec', 'batch', 'batchHistory', '-v7.3'); % 保存本批结束状态和下落历史
end
%% 最终沉降与保存
d.setStandardVis(); % 设置原生标准数值阻尼
f.run('fun/RoadTrainingDRCase.m','prepareParticles',{d.mo,p}); % 切换所选后端并恢复原生颗粒计算
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
[rec, depositionHistory, normalHistory] = f.run('fun/RoadTrainingDRCase.m','deposit',{d, rec, p, 0, true, '最终沉降及通车前验证',B}); % 完成末批后的沉降和平衡验证
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
references.fillBeforeWheel = [d.mo.aX(fillId), d.mo.aY(fillId), d.mo.aZ(fillId)]; % 保存填料通车前坐标，供位移和沉降计算
references.softBeforeWheel = [d.mo.aX(soilId), d.mo.aY(soilId), d.mo.aZ(soilId)]; % 保存底土通车前坐标，供位移和沉降计算
step2Performance.wallSeconds=toc(step2WallClock);
step2Performance.totalParticles=d.mNum;
step2Performance.fillParticles=numel(fillId);
step2Performance.particleBackend=p.particleBackend;
step2Performance.acceptance=d.TAG.roadStage2Acceptance;
if p.liveView
    previousData = d.data; % 保留原模型的显示数据
    previousSetData = d.mo.SET.setData; % 保存原有显示数据状态标志
    d.data = struct('showFilter',true(d.aNum,1)); % 显示全部颗粒，使用临时绘图数据
    d.mo.SET.setData = 1; % 直接用当前绘图数据，避免额外整理模型
    d.show('aMatId'); % 材料编号
    d.data = previousData; % 还原原模型的显示数据
    d.mo.SET.setData = previousSetData; % 恢复原有显示状态
end
save([modelFolder '/RoadStep2_FillRoad.mat'], 'B', 'd', 'p', 'rec', 'references',      'bareHistory', 'depositionHistory', 'normalHistory', 'step2Performance', '-v7.3'); % 保存第三步使用的填筑模型和各项参考数据
step2Performance.wallSecondsIncludingSave=toc(step2WallClock);
resultFolder = ['data/' caseName '/Step2']; % 把汇总结果写入 data 下的第二步目录
assert(mkdir(resultFolder), resultFolder);
performanceFile=fopen([resultFolder '/RoadStep2_Performance.json'],'w'); % 建立第二步耗时和验收统计文件
fprintf(performanceFile,'%s',jsonencode(step2Performance));
fclose(performanceFile);
fprintf('第二步完成：%s\n', [modelFolder '/RoadStep2_FillRoad.mat']);
fprintf('Step2总耗时%.2f秒，颗粒%d；原生GPU Level 5。\n',step2Performance.wallSecondsIncludingSave,step2Performance.totalParticles);
