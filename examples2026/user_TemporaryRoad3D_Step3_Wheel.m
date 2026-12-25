%% 第三步：车轮通行
clear; % 清理上一步的工作区变量
clc; % 清空命令窗口
step3WallClock=tic; % 独立第三步总计时：包含读取、网格准备、加载、通车和保存。
root = pwd; % 以 MatDEM 当前工作目录读取案例文件
global ROAD_CASE_FAILURE % 接收传统 EXE 中辅助函数记录的异常
ROAD_CASE_FAILURE=[];
clear global ROAD_CASE_ACTIONS ROAD_CASE_DEPTH % 清空上次运行缓存的动作和调用层级
f.define('fun/RoadTrainingDRCase.m'); % 登记 fun 目录中的案例辅助函数
f.run('fun/RoadTrainingDRCase.m','setup',{root}); % 检查案例所需运行环境
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
caseName = 'RoadTraining_UINew';
wheelFile = 'assets/RoadTrainingDR_Wheel.mat'; % 完整车轮的固定网格素材
assert(isfile(wheelFile),'RoadTrainingDR:MissingWheelMesh','第三步缺少车轮网格：%s。请将案例包内 assets 文件夹合入当前工作目录。',wheelFile);
modelFolder = ['TempModel/' caseName];
load([modelFolder '/RoadStep2_FillRoad.mat'], 'B', 'p', 'references'); % 读取铺板与填筑完成的模型及坐标参考
B.setUIoutput(); % 将 MatDEM 运行消息接到当前界面
d = B.d; % 取得制样对象中的建模对象
d.mo.SET.roadStep2CUDA=false; % 切回原生颗粒积分路径
if isfield(d.mo.SET,'roadOriginalIsHeat')
    d.mo.isHeat=d.mo.SET.roadOriginalIsHeat;
end
d.mo.setGPU('unfixed'); % 准备切换 GPU 状态
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
assert(isempty(d.tri), '第二步文件中不应已经有车轮。');
%% 车轮参数
p.wheelRadius = 0.20; % 车轮外半径，m
p.liveView = ~strcmp(getenv('MATDEM_ROAD_BATCH'),'1'); % 交互模式显示过程图，批处理可关闭
p.liveRefreshSeconds = 5; % 预览刷新间隔，s
p.wheelLoad = 4500; % 目标竖向轮载，N
p.wheelFriction = 0.5; % 轮胎与颗粒的库仑摩擦系数
p.wheelKtRatio = 0.5; % 切向接触刚度与法向刚度之比
p.wheelTangentialDamping = 0; % 轮面切向阻尼参数
p.wheelSlipRatio = 0.15; % 滑转率
p.wheelAngularVelocity = []; % 空值时按滑转率换算
p.wheelRollingRadius = p.wheelRadius; % 计算轮速和滑转率时采用的滚动半径
p.wheelStartX = -p.roadLength / 2 + p.endLength / 2; % 轮心起点位于左端路板中部
p.wheelEndX = -p.wheelStartX; % 轮心终点位于右端路板对应位置
p.wheelSegments = 32; % 通车分段数，便于记录进度和保存状态
p.wheelSegmentTime = 0.015; % 每段物理时间，s
p.wheelSaveInterval = 0.005; % 物理帧间隔，s
p.wheelZRange = [p.soilHeight + p.wheelRadius + 0.01, p.roadTop + p.wheelRadius + 0.56]; % 初始加载和通车时搜索轮心高度的范围，m
p.smoothPatchAngle = 30; % 合并相邻平滑接触面的角度阈值，度
p.solidNormalSign = -1; % 指定单侧接触所用的轮面法向
%% 导入车轮
contactIds=unique([d.GROUP.softSoil(:);d.GROUP.temporaryFill(:);      d.GROUP.leftRoad(:);d.GROUP.rightRoad(:)]); % 汇总轮胎可能碰到的土体、填料及路板颗粒编号
p.wheelMeshParticleRadius = gather(min(d.mo.aR(contactIds))); % 记录候选颗粒最小半径，用于初始轮高定位
[wheel, meshInfo] = f.run('fun/RoadTrainingDRCase.m','readAssembly',{wheelFile,p.wheelRadius}); % 读取固定车轮网格并缩放到指定半径
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
footprint=abs(d.mo.aX(contactIds)-p.wheelStartX)<=p.wheelRadius+d.mo.aR(contactIds) &      abs(d.mo.aY(contactIds))<=meshInfo.widthM/2+d.mo.aR(contactIds); % 确定轮胎起点投影覆盖的颗粒
assert(any(footprint),'初始轮胎投影下没有土体或路板颗粒。');
surfaceTop=gather(max(d.mo.aZ(contactIds(footprint))+d.mo.aR(contactIds(footprint)))); % 取投影区最高颗粒球面的标高
initialZ=surfaceTop-min(wheel.Z)+p.wheelMeshParticleRadius/2; % 将轮胎底部先放到颗粒表面上方
center = [p.wheelStartX, 0, initialZ]; % 将轮心放在道路中线和左端起点
p.wheelZRange(2)=max(p.wheelZRange(2),initialZ); % 确保轮高搜索范围包含初始位置
wheel.X = wheel.X + center(1);
wheel.Y = wheel.Y + center(2);
wheel.Z = wheel.Z + center(3);
tri = f.run('fun/RoadTrainingDRCase.m','createWheel',{d}); % 创建案例的三角面接触对象
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
ids = f.run('fun/RoadTrainingDRCase.m','addTriangle',{tri,wheel}); % 把车轮几何加入三角面对象
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
f.run('fun/RoadTrainingDRCase.m','addGroup',{tri,'wheel', ids}); % 将车轮三角面归为一个移动组
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
tri.SET.BodyOrigin = center; % 当前轮心坐标
tri.SET.BodyStartOrigin = center; % 保存初始轮心供车轮运动计算
tri.SET.isShear = 1; % 启用轮胎切向接触力
tri.SET.FrictionMu = p.wheelFriction;
tri.SET.FrictionKtRatio = p.wheelKtRatio;
tri.SET.FrictionDamping = p.wheelTangentialDamping;
tri.SET.OneSidedBoundary = true; % 只从指定一侧计算三角面接触
tri.SET.SolidNormalSign = p.solidNormalSign;
tri.SET.MergeSmoothContacts = true; % 合并轮面相邻平滑接触，避免重复计力
tri.SET.SmoothPatchAngle = p.smoothPatchAngle;
tri.TAG.mergeTireSeams = strcmp(p.materialPreset,'Soil1Foundation_Soil1Fill_StrongRockRoad_v1');
d.TAG.roadWheel=tri; % 将车轮对象关联到模型，供计算和保存使用
f.run('fun/RoadTrainingDRCase.m','setMaterial',{tri,mean(d.mo.aKN(d.GROUP.temporaryFill)) * 4}); % 设置轮面接触刚度
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
tireFaces = wheel.partId == 1; % 只识别轮胎外皮作为接触面
tirePoints = unique(wheel.DT(tireFaces, :)); % 找出接触面涉及的网格顶点
pointMask = false(tri.SET.aPointNum, 1);
pointMask(tirePoints) = true;
tri.SET.aTriKN([~tireFaces; true]) = 0; % 将轮毂等显示面的法向刚度置零
tri.SET.aLineKN(~all(pointMask(tri.SET.aLineP2), 2)) = 0; % 关闭接触胎面之外的边接触
tri.SET.aLineKN(end) = 0;
tri.SET.aPointKN(~pointMask) = 0; % 关闭接触胎面之外的点接触
tri.TAG.wheelFacePartId = [wheel.partId; wheel.partId(end)]; % 保留网格部件编号，供显示和后处理着色
%% 初始加载
f.run('fun/RoadTrainingDRCase.m','setTimeStep',{d}); % 按当前材料和粒径重新确定积分时间步
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
stepCount = ceil(p.wheelSegmentTime / gather(d.mo.dT)); % 按稳定时间步计算每段所需积分步数
d.mo.dT = p.wheelSegmentTime / stepCount; % 略微缩小时间步，使每段到达指定物理时长
[center, initialReaction] = f.run('fun/RoadTrainingDRCase.m','loadWheel',{tri, center, p.wheelLoad, p.wheelZRange}); % 搜索初始轮心高度，使接触反力达到目标轮载
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
tri.SET.NativeLoadTarget = p.wheelLoad; % 记录通车过程中使用的目标载荷
tri.SET.NativeLoadZRange = p.wheelZRange; % 记录轮载调整允许的轮高区间
tri.SET.NativeLoadStiffness = f.run('fun/RoadTrainingDRCase.m','wheelStiffness',{tri}); % 估算当前轮胎接触的等效竖向刚度
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
f.run('fun/RoadTrainingDRCase.m','prepareWheelBackend',{d.mo,tri,p}); % 恢复颗粒求解后端和车轮接触状态
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
%% 保存通车起点
dataFolder = [modelFolder '/Step3'];
rec.folder = [dataFolder '/' char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'))]; % 建立本次运行专用帧目录
mkdir(rec.folder);
rec.step = 3; % 标记帧所属的阶段
rec.index = 0; % 帧编号从零开始
rec.interval = p.wheelSaveInterval; % 给后处理保留物理时间采样间隔
rec.startTime = gather(d.mo.totalT); % 保存本阶段起始物理时间
ids=(1:d.mo.mNum)';
displacementReference = gather([d.mo.aX(ids), d.mo.aY(ids), d.mo.aZ(ids)]); % 通车起点
wheelFaces = gather(tri.SET.aTriP3(1:end-1,:)); % 提取真实车轮网格面，跳过末尾占位面
wheelParts = gather(tri.TAG.wheelFacePartId(1:size(wheelFaces,1)));
wheelPalette = [.12 .12 .12; .68 .71 .76; .75 .55 .24]; % 依次设置轮胎、轮毂和其他部件颜色
wheelColors = wheelPalette(min(wheelParts,3),:);
wheelFigure = [];
if p.liveView && ~isdeployed
    wheelFigure = figure('Name','通车位移','NumberTitle','off');
end
rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, '通车起点'}); % 写入当前颗粒与车轮状态，供后处理动图使用
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
save([dataFolder '/wheel_geometry.mat'], 'wheel', 'center', 'meshInfo', 'p', 'initialReaction');
startTime = gather(d.mo.totalT);
nextSaveTime = startTime + rec.interval;
forceTrace = cell(p.wheelSegments, 1); % 按段预留每个积分步的力学记录
segment = 0;
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
save([modelFolder '/RoadStep3_Progress.pending.mat'], 'B', 'd', 'p', 'rec', 'references', 'forceTrace', 'segment', '-v7.3'); % 先写临时文件，再更新进度模型
movefile([modelFolder '/RoadStep3_Progress.pending.mat'], [modelFolder '/RoadStep3_Progress.mat'], 'f'); % 用写完的临时文件替换上一个进度模型
f.run('fun/RoadTrainingDRCase.m','prepareWheelBackend',{d.mo,tri,p}); % 恢复颗粒求解后端和车轮接触状态
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
%% 逐步通车
if isa(d.mo.aX,'gpuArray'),wait(gpuDevice);end
wheelMarchClock=tic; % 单独统计通车循环（含循环内显示和保存），不含前两步及初始加载。
nextUiWallTime=0;
fprintf('第三步开始：总颗粒%d，底土%d，填料%d，路板%d；每段%d原生步，总%d步。\n',d.mo.mNum,numel(d.GROUP.softSoil),numel(d.GROUP.temporaryFill),numel(d.GROUP.leftRoad)+numel(d.GROUP.rightRoad),stepCount,p.wheelSegments*stepCount);
for segment = 1:p.wheelSegments
    trace = zeros(stepCount, 8); % 每行记录一个原生积分步，共八列
    for step = 1:stepCount
        [~,speed,omega]=f.run('fun/RoadTrainingDRCase.m','stepWheel',{tri,p}); % 推进轮心和转角，并执行该步的颗粒接触积分
        if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
        time = gather(d.mo.totalT);
        center = gather(tri.SET.BodyOrigin);
        contacts = tri.SET.FrictionHistory.contacts; % 读取本积分步的轮胎接触历史
        overlap = max([0; contacts(:, 9) ./ contacts(:, 10) ./ contacts(:, 11)]); % 跟踪该步最大相对接触重叠
        reaction=gather(-sum(tri.SET.mTriFZ(:))); % 由土体所受三角面力反算车轮竖向反力
        assert(isfinite(reaction),'车轮反力非有限值。');
        trace(step,:)=[time,time-startTime,center(1),center(3),max(0,reaction),speed,omega,overlap]; % 依次记录总时间、通车时间、轮心 X/Z、反力、速度、角速度和相对重叠
        elapsed=toc(wheelMarchClock);
        if elapsed >= nextUiWallTime || (segment == p.wheelSegments && step == stepCount) % 按实际耗时刷新进度和位移图，终点额外刷新一次
            done=(segment-1)*stepCount+step;
            status=struct('completedSegments',segment-1,'nativeSteps',done,'totalNativeSteps',p.wheelSegments*stepCount,'particles',d.mo.mNum,'wallSeconds',toc(step3WallClock),'marchSeconds',elapsed,'estimatedMarchRemainingSeconds',elapsed*(p.wheelSegments*stepCount-done)/done,'frameFolder',rec.folder);
            fid=fopen([modelFolder '/RoadStep3_Progress.json'],'w');
            assert(fid>=0,'第三步进度文件无法写入。');
            fprintf(fid,'%s',jsonencode(status));fclose(fid);
            if p.liveView
                previousData = d.data; % 保留原模型的显示数据
                previousSetData = d.mo.SET.setData; % 保存原有显示数据状态标志
                previousFigure = d.figureNumber;
                d.data = struct('showFilter',true(d.aNum,1)); % 显示全部颗粒，使用临时绘图数据
                d.data.Displacement = gather([d.mo.aX(ids), d.mo.aY(ids), d.mo.aZ(ids)]) - displacementReference; % 用当前坐标减通车起点坐标，得到三维位移向量
                d.data.displacement = d.data.Displacement; % 同时保留小写字段供不同显示入口读取
                d.mo.SET.setData = 1; % 直接用当前绘图数据，避免额外整理模型
                if isgraphics(wheelFigure,'figure')
                    d.figureNumber = wheelFigure.Number; % 复用通车图窗
                end
                d.show('Displacement'); % 用 MatDEM 原生方式显示颗粒位移
                d.data = previousData; % 还原原模型的显示数据
                d.mo.SET.setData = previousSetData; % 恢复原有显示状态
                d.figureNumber = previousFigure;
                uiData = get(0,'ApplicationData');
                wheelAxes = [];
                if isfield(uiData,'app') && isobject(uiData.app)
                    if isprop(uiData.app,'Settings') && isfield(uiData.app.Settings,'h_temp')
                        wheelAxes = uiData.app.Settings.h_temp;
                    elseif isprop(uiData.app,'Form') && isprop(uiData.app.Form,'Settings') ...
                            && isfield(uiData.app.Form.Settings,'h_temp')
                        wheelAxes = uiData.app.Form.Settings.h_temp;
                    end
                end
                if ~isgraphics(wheelAxes,'axes')
                    currentFigure = get(0,'CurrentFigure');
                    if isgraphics(currentFigure,'figure')
                        wheelAxes = currentFigure.CurrentAxes;
                    end
                end
                if isgraphics(wheelAxes,'axes')
                    hold(wheelAxes,'on');
                    wheelVertices = gather([tri.SET.aPointX, tri.SET.aPointY, tri.SET.aPointZ]); % 读取当前时刻车轮顶点，在位移图上叠加轮胎
                    patch(wheelAxes,'Vertices',wheelVertices,'Faces',wheelFaces,'FaceVertexCData',wheelColors, ...
                        'FaceColor','flat','EdgeColor','none','FaceLighting','gouraud');
                    hold(wheelAxes,'off');
                end
                drawnow limitrate;
            end
            uiData=get(0,'ApplicationData');
            if isfield(uiData,'MatDEMUIExecutionCheckpointFcn'),feval(uiData.MatDEMUIExecutionCheckpointFcn);end
            nextUiWallTime = elapsed + p.liveRefreshSeconds; % 安排下一次界面刷新
        end
        if time + gather(d.mo.dT) * 1e-6 >= nextSaveTime || (segment == p.wheelSegments && step == stepCount)
            rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, '连续通车'}); % 写入当前颗粒与车轮状态，供后处理动图使用
            if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
            nextSaveTime = nextSaveTime + rec.interval; % 按物理时间推进下一次帧保存时刻
        end
    end
    assert(gather(d.mo.GPULevel) == 5, '通车过程中GPULevel发生变化。');
    forceTrace{segment} = trace; % 归档本段所有积分步的记录
    d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
    f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
    save([modelFolder '/RoadStep3_Progress.pending.mat'], 'B', 'd', 'p', 'rec', 'references', 'forceTrace', 'segment', '-v7.3'); % 先写临时文件，再更新进度模型
    movefile([modelFolder '/RoadStep3_Progress.pending.mat'], [modelFolder '/RoadStep3_Progress.mat'], 'f'); % 用写完的临时文件替换上一个进度模型
    allTrace = vertcat(forceTrace{:});
    progress = struct('wallSeconds',toc(step3WallClock),'marchSeconds',toc(wheelMarchClock),'totalNativeSteps',p.wheelSegments*stepCount,'particles',d.mo.mNum,'completedSegments', segment, 'nativeSteps', size(allTrace, 1),          'actualLoadRange', [min(allTrace(:,5)), max(allTrace(:,5))],          'maxRelativeOverlap', max(allTrace(:,8)), 'frameFolder', rec.folder);
    fid = fopen([modelFolder '/RoadStep3_Progress.json'], 'w');
    fprintf(fid, '%s', jsonencode(progress));
    fclose(fid);
    fprintf('通车%d/%d，轮心X=%.4f m，已保存%d帧。\n', segment, p.wheelSegments, center(1), rec.index);
    f.run('fun/RoadTrainingDRCase.m','prepareWheelBackend',{d.mo,tri,p}); % 恢复颗粒求解后端和车轮接触状态
    if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
end
if isa(d.mo.aX,'gpuArray'),wait(gpuDevice);end
wheelMarchSeconds=toc(wheelMarchClock);
%% 保存结果
d.mo.setGPU('off'); % 回到 CPU，便于编辑模型或保存
f.run('fun/RoadTrainingDRCase.m','makeCPU',{B}); % 将模型中的 GPU 数据转换为可存盘数据
if ~isempty(ROAD_CASE_FAILURE), rethrow(ROAD_CASE_FAILURE); end
forceTrace = vertcat(forceTrace{:});
resultFolder = ['data/' caseName '/Step3'];
assert(mkdir(resultFolder), resultFolder);
writematrix(forceTrace, [resultFolder '/wheel_force.csv']); % 输出逐积分步轮载、轮心位置及滑转相关量
save([modelFolder '/RoadStep3_Complete.mat'], 'B', 'd', 'p', 'rec', 'references', 'forceTrace', '-v7.3'); % 保存完整通车模型、帧索引和结果
fprintf('第三步计算完成；工程物理合理性仍需结合接触重叠和颗粒运动另行验收。\n');
completion = struct('complete', true, 'segments', p.wheelSegments,      'particles', d.mo.mNum, 'nativeSteps', size(forceTrace,1),      'wheelLoad', p.wheelLoad, 'actualLoadRange', [min(forceTrace(:,5)), max(forceTrace(:,5))],      'maxRelativeOverlap', max(forceTrace(:,8)), 'frameFolder', rec.folder,      'wheelFinalCenter', tri.SET.BodyOrigin);
fid = fopen([resultFolder '/completion.json'], 'w');
fprintf(fid, '%s', jsonencode(completion));
fclose(fid);

step3Timing=struct('complete',true,'particles',d.mo.mNum,'nativeSteps',size(forceTrace,1),'physicalTravelSeconds',forceTrace(end,2),'marchSeconds',wheelMarchSeconds,'totalStep3Seconds',toc(step3WallClock),'particleBackend',p.particleBackend,'contactBackend','cpu'); % 记录物理通车时间、通车耗时及第三步总耗时
fid=fopen([resultFolder '/RoadStep3_Timing.json'],'w');
assert(fid>=0,'第三步计时文件无法写入。');
fprintf(fid,'%s',jsonencode(step3Timing));fclose(fid);
fprintf('第三步独立计时：颗粒%d，原生步%d；通车循环%.1f秒，第三步总计%.1f秒（%.2f分钟）。\n',step3Timing.particles,step3Timing.nativeSteps,step3Timing.marchSeconds,step3Timing.totalStep3Seconds,step3Timing.totalStep3Seconds/60);
