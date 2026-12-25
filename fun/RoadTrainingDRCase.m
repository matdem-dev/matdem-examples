function [out1,out2,out3,out4,out5,out6,out7,out8,out9]=RoadTrainingDRCase(action,args)
% UINew兼容的唯一案例辅助入口；不增加或替换原生classdef、CUDA/MEX。
% %|段是解释执行的MATLAB代码，前缀供旧EXE加载器识别，修改时保留。
[out1,out2,out3,out4,out5,out6,out7,out8,out9]=deal([]);
global ROAD_CASE_ACTIONS ROAD_CASE_FAILURE ROAD_CASE_DEPTH
if isempty(ROAD_CASE_DEPTH)||ROAD_CASE_DEPTH==0
    ROAD_CASE_DEPTH=0;ROAD_CASE_FAILURE=[];
end
if isempty(ROAD_CASE_ACTIONS)
    text=fileread('fun/RoadTrainingDRCase.m');
    parts=regexp(text,'(?m)^%[|]@action ([A-Za-z0-9_]+)\r?\n','split');
    names=regexp(text,'(?m)^%[|]@action ([A-Za-z0-9_]+)\r?\n','tokens');
    ROAD_CASE_ACTIONS=struct;
    for k=1:numel(names)
        ROAD_CASE_ACTIONS.(names{k}{1})=regexprep(parts{k+1},'(?m)^%[|]','');
    end
end
ROAD_CASE_DEPTH=ROAD_CASE_DEPTH+1;
try
    assert(isfield(ROAD_CASE_ACTIONS,action),'未知道路案例操作。');
    eval(ROAD_CASE_ACTIONS.(action));
catch caseFailure
    if ~strcmp(caseFailure.identifier,'RoadCase:ActionReturn')
        ROAD_CASE_FAILURE=caseFailure;ROAD_CASE_DEPTH=max(0,ROAD_CASE_DEPTH-1);
        error('RoadCase:ActionFailed','%s: %s',action,getReport(caseFailure,'extended','hyperlinks','off'));
    end
end
ROAD_CASE_DEPTH=max(0,ROAD_CASE_DEPTH-1);
end

%|@action addGroup
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    gName=args{2};
%|end
%|if nIn>=3
%|    gId=args{3};
%|end
%|if nIn>=4
%|    triMatId=args{4};
%|end
%|if nIn>=5
%|    isAppend=args{5};
%|end
%|if nIn==3
%|    triMatId=obj.SET.aTriMatId(gId);
%|    triMatId=triMatId(1);
%|    isAppend=false;
%|elseif nIn==4
%|    isAppend=false;
%|end
%|if (length(gName)>=5&&strcmp(gName(1:5),'group'))
%|    fs.disp(['A group name can not start with ''group'', please change the name, e.g. my' gName '. The group is not added']);
%|    error('RoadCase:ActionReturn','completed');
%|elseif isfield(obj.SET.GROUP,gName)
%|    if isAppend==false
%|        fs.disp(['The group ' gName ' is already exist in the GROUP! The group is replaced@@@']);
%|    else
%|        obj.SET.GROUP.(gName)=[obj.SET.GROUP.(gName);gId];
%|        obj.SET.GROUP.groupMat.(gName)=triMatId;
%|        fs.disp(['The group ' gName ' is already exist in the GROUP! The group is appended@@@']);
%|        error('RoadCase:ActionReturn','completed');
%|    end
%|end
%|gIdPoint=obj.SET.aTriP3(gId,:);
%|gIdPoint=unique(gIdPoint(:));
%|obj.SET.GROUP.(gName)=gId;
%|obj.SET.GROUP.([gName 'Point'])=gIdPoint;
%|obj.SET.GROUP.groupMat.(gName)=triMatId;
%|@action moveGroup
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    gName=args{2};
%|end
%|if nIn>=3
%|    dX=args{3};
%|end
%|if nIn>=4
%|    dY=args{4};
%|end
%|if nIn>=5
%|    dZ=args{5};
%|end
%|% 只更新网格几何，不触发全局粒-粒邻居重建。
%|% 三角面运动只改几何。粒-粒邻域仍由原生积分器按颗粒位移维护。
%|if ischar(gName)
%|    ids=obj.SET.GROUP.([gName 'Point']);
%|else
%|    ids=gName;
%|end
%|if ~isempty(ids)
%|    obj.SET.aPointX(ids)=obj.SET.aPointX(ids)+dX;
%|    obj.SET.aPointY(ids)=obj.SET.aPointY(ids)+dY;
%|    obj.SET.aPointZ(ids)=obj.SET.aPointZ(ids)+dZ;
%|    obj.SET.dis_PXYZ(ids,:)=obj.SET.dis_PXYZ(ids,:)+[dX,dY,dZ];
%|    if ischar(gName)&&strcmp(gName,'wheel')&&isscalar(dX)&&isscalar(dY)&&isscalar(dZ)
%|        obj.SET.BodyOrigin=obj.SET.BodyOrigin+[dX dY dZ];
%|    end
%|    f.run('fun/RoadTrainingDRCase.m','setTriXYZ',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    f.run('fun/RoadTrainingDRCase.m','updateTriangle',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|@action setGPU
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    type0=args{2};
%|end
%|% 设置三角面后端；不替代颗粒GPULevel设置。
%|type=char(type0);
%|if startsWith(type,'-')
%|    type=type(2:end);
%|end
%|data=struct('policy','explicit auto benchmarks CPU and GPU; default follows model');
%|if strcmp(type,'unfixed')
%|    obj.SET.isGPU=mod(gather(obj.SET.isGPU),2);
%|    gpuStatus=f.run('fun/RoadTrainingDRCase.m','backendName',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=gpuStatus;
%|    out2=data;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|if strcmp(type,'fixed')
%|    if mod(gather(obj.SET.isGPU),2)==1
%|        obj.SET.ExecutionMode='gpu';
%|    else
%|        obj.SET.ExecutionMode='cpu';
%|    end
%|    obj.SET.isGPU=mod(gather(obj.SET.isGPU),2)+2;
%|    gpuStatus=f.run('fun/RoadTrainingDRCase.m','backendName',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=gpuStatus;
%|    out2=data;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|if gather(obj.SET.isGPU)>=2
%|    gpuStatus=f.run('fun/RoadTrainingDRCase.m','backendName',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=gpuStatus;
%|    out2=data;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|assert(any(strcmp(type,{'on','off','auto'})),'triangle:InvalidGPUOption','GPU选项应为on/off/auto/fixed/unfixed。');
%|if strcmp(type,'auto')
%|    % Preserve the native explicit auto-selection contract. The
%|    % default object still follows the model without benchmarking.
%|    assert(~isempty(obj.mo),'triangle:MissingModel','自动测速需要先关联模型。');
%|    available=canUseGPU;
%|    elapsed=[Inf,Inf];
%|    modes={'off','on'};
%|    for trial=1:(1+double(available))
%|        f.run('fun/RoadTrainingDRCase.m','setGPU',{obj,modes{trial}});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        f.run('fun/RoadTrainingDRCase.m','updateForce',{obj});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        sync=available&&(isa(obj.mo.aX,'gpuArray')||trial==2);
%|        if sync
%|            device=gpuDevice;
%|            wait(device);
%|        end
%|        clock=tic;
%|        for repeat=1:3
%|            f.run('fun/RoadTrainingDRCase.m','updateForce',{obj});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|        if sync
%|            wait(device);
%|        end
%|        elapsed(trial)=toc(clock);
%|    end
%|    data.CPUspeed=3/elapsed(1);
%|    data.GPUspeed=3/elapsed(2);
%|    [~,winner]=min(elapsed);
%|    [gpuStatus,~]=f.run('fun/RoadTrainingDRCase.m','setGPU',{obj,modes{winner}});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    f.run('fun/RoadTrainingDRCase.m','updateForce',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=gpuStatus;
%|    out2=data;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|if strcmp(type,'on')
%|    assert(canUseGPU,'triangle:GPUUnavailable','MATLAB GPU不可用；没有静默改用CPU。');
%|    obj.SET.ExecutionMode='gpu';
%|elseif strcmp(type,'off')
%|    obj.SET.ExecutionMode='cpu';
%|else
%|    obj.SET.ExecutionMode='auto';
%|end
%|modelGPU=~isempty(obj.mo)&&isa(obj.mo.aX,'gpuArray');
%|useGPU=strcmp(obj.SET.ExecutionMode,'gpu')||(strcmp(obj.SET.ExecutionMode,'auto')&&modelGPU);
%|obj.SET.LastModelGPU=modelGPU;
%|f.run('fun/RoadTrainingDRCase.m','clearDeviceCache',{obj});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','ensureGeometryDevice',{obj,useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.isGPU=double(useGPU);
%|obj.SET.mTriFX=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFX,useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.mTriFY=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFY,useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.mTriFZ=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFZ,useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|gpuStatus=f.run('fun/RoadTrainingDRCase.m','backendName',{obj});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|out1=gpuStatus;
%|out2=data;
%|@action addTriangle
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    PX=args{2};
%|end
%|if nIn>=3
%|    PY=args{3};
%|end
%|if nIn>=4
%|    PZ=args{4};
%|end
%|if nIn>=5
%|    TriP3=args{5};
%|end
%|if nIn==2
%|    objIn=PX;
%|    PX=objIn.X;
%|    PY=objIn.Y;
%|    PZ=objIn.Z;
%|    TriP3=objIn.DT;
%|end
%|if isempty(obj.SET.aTriP3)
%|    if ~isempty(TriP3)
%|        obj.SET.aTriP3=[TriP3;TriP3(end,:)];
%|        obj.SET.aTriMatId=ones(size(TriP3,1)+1,1);
%|    end
%|else
%|    TriP3=TriP3+obj.SET.aPointNum-1;
%|    obj.SET.aTriP3=[obj.SET.aTriP3(1:end-1,:);TriP3;obj.SET.aTriP3(end,:)];
%|    obj.SET.aTriMatId=[obj.SET.aTriMatId(1:end-1);ones(size(TriP3,1),1);obj.SET.aTriMatId(end)];
%|end
%|addId=(1:size(TriP3,1))'+(obj.SET.aTriNum-1);
%|obj.SET.aTriNum=obj.SET.aTriNum+length(addId);
%|obj.SET.aPointNum=obj.SET.aPointNum+length(PX);
%|obj.SET.aPointX=[obj.SET.aPointX(1:end-1);PX;PX(end)];
%|obj.SET.aPointY=[obj.SET.aPointY(1:end-1);PY;PY(end)];
%|obj.SET.aPointZ=[obj.SET.aPointZ(1:end-1);PZ;PZ(end)];
%|[LineP,TriL]= f.run('fun/RoadTrainingDRCase.m','tri2Line',{obj.SET.aTriP3});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|LineP(end+1,:)=LineP(end,:);
%|obj.SET.aLineP2=LineP;
%|obj.SET.aLineNum=size(LineP,1);
%|obj.SET.aTriL3=TriL;
%|addDis_PXYZ=zeros(length(PX),3);
%|obj.SET.dis_PXYZ=[obj.SET.dis_PXYZ(1:end-1,:);addDis_PXYZ;obj.SET.dis_PXYZ(end,:)];
%|f.run('fun/RoadTrainingDRCase.m','setTriXYZ',{obj});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','updateTriangle',{obj});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.FrictionHistory=[];
%|obj.SET.FrictionTrial=[];
%|% 拓扑变化后旧特征编号不可复用。
%|obj.SET.BoundaryPointFaces=[];
%|obj.SET.BoundaryLineFaces=[];
%|out1=addId;
%|@action setMaterial
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    akn=args{2};
%|end
%|% 设置本接触分支的法向刚度KN，单位N/m。
%|obj.SET.aTriKN=ones(obj.SET.aTriNum,1)*akn;
%|obj.SET.aLineKN=ones(size(obj.SET.aLineP2,1),1)*akn;
%|obj.SET.aPointKN=ones(size(obj.SET.aPointX))*akn;
%|obj.SET.aTriKN(end)=0;
%|obj.SET.aLineKN(end)=0;
%|obj.SET.aPointKN(end)=0;
%|@action updateTriangle
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 道路案例接触分支；接口说明见本函数正文。
%|% get the normal vector of the triangle ABC
%|AB_X=obj.SET.aTriPX3(:,2)-obj.SET.aTriPX3(:,1);
%|AC_X=obj.SET.aTriPX3(:,3)-obj.SET.aTriPX3(:,1);
%|AB_Y=obj.SET.aTriPY3(:,2)-obj.SET.aTriPY3(:,1);
%|AC_Y=obj.SET.aTriPY3(:,3)-obj.SET.aTriPY3(:,1);
%|AB_Z=obj.SET.aTriPZ3(:,2)-obj.SET.aTriPZ3(:,1);
%|AC_Z=obj.SET.aTriPZ3(:,3)-obj.SET.aTriPZ3(:,1);
%|[NX,NY,NZ]=mfs.crossProduct(AB_X,AB_Y,AB_Z,AC_X,AC_Y,AC_Z);
%|vectorL=sqrt(NX.*NX+NY.*NY+NZ.*NZ);
%|obj.SET.aTriNX=NX./vectorL;
%|obj.SET.aTriNY=NY./vectorL;
%|obj.SET.aTriNZ=NZ./vectorL;
%|@action setTriXYZ
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 道路案例接触分支；接口说明见本函数正文。
%|obj.SET.aTriPX3=obj.SET.aPointX(obj.SET.aTriP3);
%|obj.SET.aTriPY3=obj.SET.aPointY(obj.SET.aTriP3);
%|obj.SET.aTriPZ3=obj.SET.aPointZ(obj.SET.aTriP3);
%|@action setNearbyTri
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 原生粒-粒重建可以通知本对象失效，但不再同步执行大规模面搜索。
%|obj.SET.CacheReady=false;
%|@action updateForce
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 有界搜索、真实接触求力和稀疏历史更新。
%|% Older CPU checkpoints do not contain these diagnostic bufferFields.
%|for stat={'gpuForceCalls','cpuForceCalls','particleUploadBytes','outputDownloadBytes'}
%|    if ~isfield(obj.SET.Stats,stat{1})
%|        obj.SET.Stats.(stat{1})=0;
%|    end
%|end
%|modelGPU=isa(obj.mo.aX,'gpuArray');
%|if ~isempty(obj.SET.LastModelGPU)&&modelGPU~=obj.SET.LastModelGPU
%|    obj.SET.ExecutionMode='auto';
%|    % 原生模型的全局on/off优先于此前的局部设备设置。
%|end
%|obj.SET.LastModelGPU=modelGPU;
%|useGPU=strcmp(obj.SET.ExecutionMode,'gpu')||(strcmp(obj.SET.ExecutionMode,'auto')&&modelGPU);
%|if modelGPU
%|    precision=classUnderlying(obj.mo.aX);
%|else
%|    precision=class(obj.mo.aX);
%|end
%|assert(any(strcmp(precision,{'single','double'})),'triangle:UnsupportedPrecision','坐标精度必须为single或double。');
%|backend='cpu';
%|if useGPU
%|    backend='gpu';
%|end
%|if ~strcmp(obj.SET.LastBackend,backend)||~strcmp(obj.SET.LastPrecision,precision)
%|    f.run('fun/RoadTrainingDRCase.m','clearDeviceCache',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    obj.SET.LastBackend=backend;
%|    obj.SET.LastPrecision=precision;
%|end
%|obj.SET.isGPU=double(useGPU)+2*double(gather(obj.SET.isGPU)>=2);
%|f.run('fun/RoadTrainingDRCase.m','ensureGeometryDevice',{obj,useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.DeviceModel=struct;
%|bufferFields={'aX','aY','aZ','aR','aKN'};
%|for field=bufferFields
%|    value=obj.mo.(field{1});
%|    if useGPU&&~isa(value,'gpuArray')
%|        obj.SET.Stats.particleUploadBytes=obj.SET.Stats.particleUploadBytes+numel(value)*f.run('fun/RoadTrainingDRCase.m','numericBytes',{class(value)});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|    obj.SET.DeviceModel.(field{1})=f.run('fun/RoadTrainingDRCase.m','computeArray',{value,useGPU,precision});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|assert(ismember(obj.SET.isShear,[0 1]),'RoadFriction:InvalidMode','isShear必须为0或1。');
%|assert(iscolumn(obj.mo.aX)&&iscolumn(obj.mo.aY)&&iscolumn(obj.mo.aZ)&&iscolumn(obj.mo.aR),                  'TriangleBounded:SingleModelOnly','此原型只验证单模型列向量坐标，未支持多模型矩阵布局。');
%|n=gather(obj.mo.mNum);
%|ids=(1:n)';
%|if n==0
%|    obj.SET.mTriFX=zeros(0,1,'like',obj.mo.aX);
%|    obj.SET.mTriFY=obj.SET.mTriFX;
%|    obj.SET.mTriFZ=obj.SET.mTriFX;
%|    obj.SET.cId=[];
%|    obj.SET.cNum=0;
%|    if obj.SET.isShear
%|        [~,obj.SET.FrictionTrial,obj.SET.ContactWrench]=f.run('fun/RoadTrainingDRCase.m','evaluate',{zeros(0,11),obj});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|    error('RoadCase:ActionReturn','completed');
%|end
%|if strcmp(precision,'single')
%|    assert(max([gather(obj.SET.aTriNum),gather(obj.SET.aLineNum),gather(obj.SET.aPointNum)])<=flintmax('single'),                      'triangle:SingleIndexRange','单精度候选编号超过精确整数范围，请使用double。');
%|end
%|f.run('fun/RoadTrainingDRCase.m','prepareGeometry',{obj,useGPU,precision});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|xyz=[obj.SET.DeviceModel.aX(ids),obj.SET.DeviceModel.aY(ids),obj.SET.DeviceModel.aZ(ids)];
%|radius=obj.SET.DeviceModel.aR(ids);
%|mesh=[obj.SET.Worker.aPointX,obj.SET.Worker.aPointY,obj.SET.Worker.aPointZ];
%|skin=gather(obj.mo.dSide);
%|materials=[obj.SET.DeviceModel.aKN(ids);obj.SET.Worker.aTriKN;obj.SET.Worker.aLineKN;obj.SET.Worker.aPointKN];
%|options=[obj.SET.MaxRows,obj.SET.MaxPairSlots,obj.SET.MaxFrontierPairs,obj.SET.MaxCacheBytes];
%|assert(all(isfinite(options))&&all(options==floor(options))&&all(options>=[1,2,2,0]),                  'TriangleBounded:InvalidBudget','分块与缓存预算必须是合法的非负整数。');
%|assert(skin>=0&&gather(all(isfinite(xyz),'all'))&&gather(all(isfinite(mesh),'all')),'无效几何或邻域裕量。');
%|valid=obj.SET.CacheReady&&isequal(size(xyz),size(obj.SET.ReferenceXYZ))&&                  isequal(size(mesh),size(obj.SET.ReferenceMesh))&&skin==obj.SET.CachedSkin&&                  isequal(obj.SET.Topology,obj.SET.Worker.aTriP3(1:end-1,:))&&                  isequal(materials,obj.SET.ReferenceMaterial)&&isequal(options,obj.SET.CachedOptions);
%|if valid
%|    particleMove=max(vecnorm(xyz-obj.SET.ReferenceXYZ,2,2),[],'omitnan');
%|    meshMove=max(vecnorm(mesh-obj.SET.ReferenceMesh,2,2),[],'omitnan');
%|    radiusGrowth=max(max(radius-obj.SET.ReferenceR),0);
%|    valid=gather(particleMove+meshMove+radiusGrowth<skin);
%|end
%|if ~valid
%|    f.run('fun/RoadTrainingDRCase.m','refitTree',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    obj.SET.Blocks={};
%|    obj.SET.ReferenceXYZ=xyz;
%|    obj.SET.ReferenceR=radius;
%|    obj.SET.ReferenceMesh=mesh;
%|    obj.SET.CachedSkin=skin;
%|    obj.SET.Stats.cacheBytes=0;
%|    obj.SET.ReferenceMaterial=materials;
%|    obj.SET.CachedOptions=options;
%|    % 只改变计算调度顺序，不重编号颗粒。空间相近颗粒放在同一块，降低局部补齐浪费。
%|    assert(gather(all(isfinite(materials)&materials>=0,'all')),'trifs:InvalidStiffness','材料刚度必须有限非负。');
%|    cellSize=max(2*median(radius)+skin,eps);
%|    bins=floor((xyz-min(xyz,[],1))/cellSize);
%|    [~,obj.SET.ParticleOrder]=sortrows(bins,[3,2,1]);
%|else
%|    obj.SET.Stats.cacheHits=obj.SET.Stats.cacheHits+1;
%|end
%|obj.SET.mTriFX=zeros(n,1,'like',xyz);
%|obj.SET.mTriFY=obj.SET.mTriFX;
%|obj.SET.mTriFZ=obj.SET.mTriFX;
%|contacts=zeros(0,11);
%|forceCounters=zeros(1,3,'like',xyz);
%|first=1;
%|blockIndex=0;
%|canCache=true;
%|allConnected=f.run('fun/RoadTrainingDRCase.m','computeArray',{zeros(0,1),useGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|while first<=n
%|    blockIndex=blockIndex+1;
%|    if valid
%|        block=obj.SET.Blocks{blockIndex};
%|    else
%|        count=min(obj.SET.MaxRows,n-first+1);
%|        pairLimit=obj.SET.MaxPairSlots;
%|        frontierLimit=obj.SET.MaxFrontierPairs;
%|        while true
%|            chosen=obj.SET.ParticleOrder(first:first+count-1);
%|            [rows,faces,overflow]=f.run('fun/RoadTrainingDRCase.m','query',{obj,xyz(chosen,:),radius(chosen)+skin,pairLimit,frontierLimit});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            if ~overflow
%|                counts=f.run('fun/RoadTrainingDRCase.m','rowCounts',{rows,count});
%|                if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|                width=gather(max(counts))+1;
%|                % 哨兵列明确保留，避免空列裁剪依赖整批形状。
%|                overflow=count*width>pairLimit;
%|            end
%|            if ~overflow
%|                break;
%|            end
%|            if count>1
%|                count=max(1,floor(count/2));
%|            else
%|                % 分块参数不是模型规模上限。单粒需要时放大工作区，保留全部候选。
%|                pairLimit=max(pairLimit,obj.SET.aTriNum+1);
%|                frontierLimit=max(frontierLimit,2*obj.SET.aTriNum);
%|            end
%|        end
%|        block=struct('ids',uint32(chosen),'rows',rows,'faces',faces,'width',width,                          'hasContact',~isempty(faces),'prepared',[]);
%|    end
%|    chosen=double(block.ids);
%|    count=numel(chosen);
%|    obj.SET.Stats.peakPairSlots=max(obj.SET.Stats.peakPairSlots,count*block.width);
%|    if block.hasContact
%|        if isempty(block.prepared)
%|            candidates=ones(count,block.width,'like',xyz)*obj.SET.aTriNum;
%|            % 确定性排序：先颗粒行，再面编号；面、边、点公式保持原有归约顺序。
%|            pairs=sortrows([double(block.rows),double(block.faces)],[1,2]);
%|            starts=cumsum([f.run('fun/RoadTrainingDRCase.m','computeArray',{1,useGPU});f.run('fun/RoadTrainingDRCase.m','rowCounts',{pairs(:,1),count})]);
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            column=f.run('fun/RoadTrainingDRCase.m','computeArray',{(1:size(pairs,1))',useGPU})-starts(pairs(:,1))+1;
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            candidates(pairs(:,1)+(column-1)*count)=pairs(:,2);
%|            f.run('fun/RoadTrainingDRCase.m','prepareBlock',{obj,chosen,candidates});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            w=obj.SET.Worker;
%|            bufferFields={'cId','cNum','nTri','nKNe','nTriL_AB','nTriL_BC','nTriL_AC','nLineOrigin',                          'nTriP_A','nTriP_B','nTriP_C','nTriP','nPoint','cPointId','nPointKNe'};
%|            prepared=struct;
%|            for j=1:numel(bufferFields)
%|                prepared.(bufferFields{j})=w.(bufferFields{j});
%|            end
%|            block.prepared=prepared;
%|            block=rmfield(block,{'rows','faces'});
%|        else
%|            w=obj.SET.Worker;
%|            w.mo=f.run('fun/RoadTrainingDRCase.m','localModel',{obj,chosen});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            bufferFields=fieldnames(block.prepared);
%|            for j=1:numel(bufferFields)
%|                w.(bufferFields{j})=block.prepared.(bufferFields{j});
%|            end
%|            w.triTime=0;
%|            w.lineTime=0;
%|            w.pointTime=0;
%|        end
%|        w=f.run('fun/RoadTrainingDRCase.m','triangleForceBlock',{w});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        obj.SET.Worker=w;
%|        local=w.cId;
%|        if obj.SET.isShear || obj.SET.MergeSmoothContacts || obj.SET.OneSidedBoundary
%|            c=gather(w.ContactRecords);
%|            c(:,1)=gather(chosen(c(:,1)-1));
%|            contacts=[contacts;c];
%|            %#ok<AGROW> % O(真实接触数)，不存全局候选矩阵。
%|        end
%|        globalIds=chosen(local-1);
%|        obj.SET.mTriFX(globalIds)=w.mTriFX(local);
%|        obj.SET.mTriFY(globalIds)=w.mTriFY(local);
%|        obj.SET.mTriFZ(globalIds)=w.mTriFZ(local);
%|        forceCounters=forceCounters+[w.triTime,w.lineTime,w.pointTime];
%|        allConnected=[allConnected;globalIds];
%|        %#ok<AGROW>
%|        obj.SET.Stats.forceBlocks=obj.SET.Stats.forceBlocks+1;
%|    end
%|    if ~valid&&canCache
%|        blockBytes=f.run('fun/RoadTrainingDRCase.m','payloadBytes',{block});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        if obj.SET.Stats.cacheBytes+blockBytes<=obj.SET.MaxCacheBytes
%|            obj.SET.Blocks{blockIndex}=block;
%|            obj.SET.Stats.cacheBytes=obj.SET.Stats.cacheBytes+blockBytes;
%|        else
%|            canCache=false;
%|            obj.SET.Blocks={};
%|            obj.SET.Stats.cacheBytes=0;
%|        end
%|    end
%|    first=first+count;
%|end
%|if ~valid
%|    obj.SET.CacheReady=canCache;
%|    if ~canCache
%|        obj.SET.Stats.cacheBudgetFallbacks=obj.SET.Stats.cacheBudgetFallbacks+1;
%|    end
%|end
%|counters=gather(forceCounters);
%|obj.SET.triTime=gather(obj.SET.triTime)+counters(1);
%|obj.SET.lineTime=gather(obj.SET.lineTime)+counters(2);
%|obj.SET.pointTime=gather(obj.SET.pointTime)+counters(3);
%|obj.SET.cId=gather(sort(allConnected));
%|obj.SET.cNum=numel(allConnected);
%|if useGPU
%|    obj.SET.Stats.gpuForceCalls=obj.SET.Stats.gpuForceCalls+1;
%|else
%|    obj.SET.Stats.cpuForceCalls=obj.SET.Stats.cpuForceCalls+1;
%|end
%|if useGPU&&~modelGPU
%|    obj.SET.Stats.outputDownloadBytes=obj.SET.Stats.outputDownloadBytes+3*n*f.run('fun/RoadTrainingDRCase.m','numericBytes',{precision});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|obj.SET.mTriFX=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFX,modelGPU,precision});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.mTriFY=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFY,modelGPU,precision});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.mTriFZ=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.mTriFZ,modelGPU,precision});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|if obj.SET.OneSidedBoundary
%|    contacts=f.run('fun/RoadTrainingDRCase.m','filterBoundaryContacts',{contacts,obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|if obj.SET.MergeSmoothContacts || obj.SET.OneSidedBoundary
%|    if obj.SET.MergeSmoothContacts
%|        contacts=f.run('fun/RoadTrainingDRCase.m','reduceManifold',{contacts,obj});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|    obj.SET.mTriFX(:)=0;
%|    obj.SET.mTriFY(:)=0;
%|    obj.SET.mTriFZ(:)=0;
%|    if ~isempty(contacts)
%|        [pid,~,row]=unique(contacts(:,1));
%|        for axis=1:3
%|            forceField=['mTriF' char('X'+axis-1)];
%|            obj.SET.(forceField)(pid)=f.run('fun/RoadTrainingDRCase.m','computeArray',{accumarray(row,contacts(:,5+axis).*contacts(:,9),                              [numel(pid),1]),modelGPU,precision});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|    end
%|end
%|if obj.SET.isShear
%|    [ft,obj.SET.FrictionTrial,obj.SET.ContactWrench]=f.run('fun/RoadTrainingDRCase.m','evaluate',{contacts,obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    if ~isempty(contacts)
%|        [pid,~,row]=unique(contacts(:,1));
%|        for axis=1:3
%|            forceField=['mTriF' char('X'+axis-1)];
%|            delta=accumarray(row,ft(:,axis),[numel(pid),1]);
%|            obj.SET.(forceField)(pid)=obj.SET.(forceField)(pid)+f.run('fun/RoadTrainingDRCase.m','computeArray',{delta,modelGPU,precision});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|    end
%|end
%|assert(gather(all(isfinite([obj.SET.mTriFX;obj.SET.mTriFY;obj.SET.mTriFZ]))),                  'TriangleBounded:NonFiniteForce','参考接触核产生非有限力；未静默跳过奇异接触。');
%|% 内部全局矩形缓冲不再对外构造；mTriF*和公开运动入口继续有效。
%|obj.SET.nTri=[];
%|obj.SET.nLine=[];
%|obj.SET.nPoint=[];
%|@action beginFrictionStep
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    dt=args{2};
%|end
%|if nIn>=3
%|    origin=args{3};
%|end
%|if nIn>=4
%|    velocity=args{4};
%|end
%|if nIn>=5
%|    omega=args{5};
%|end
%|% 开始一次摩擦试算，尚不提交历史。
%|assert(obj.SET.isShear==1&&~obj.SET.FrictionActive,'RoadFriction:StepState','摩擦步重复开始或未启用。');
%|assert(isscalar(dt)&&isfinite(dt)&&dt>0&&all(isfinite([origin velocity omega])));
%|obj.SET.FrictionActive=true;
%|obj.SET.FrictionDT=dt;
%|obj.SET.NativeDisplacement=[];
%|obj.SET.BodyOrigin=origin;
%|obj.SET.BodyStartOrigin=origin;
%|obj.SET.BodyVelocity=velocity;
%|obj.SET.BodyOmega=omega;
%|@action commitFrictionStep
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    reuseNativeForce=args{2};
%|end
%|% 每个原生积分步只提交一次摩擦历史。
%|assert(obj.SET.FrictionActive,'RoadFriction:StepState','未开始摩擦步。');
%|if nIn<2
%|    reuseNativeForce=false;
%|end
%|if reuseNativeForce
%|    assert(obj.SET.NativeForceTime==gather(obj.mo.totalT),                      'RoadFriction:StaleForce','没有可提交的当前原生积分接触结果。');
%|else
%|    f.run('fun/RoadTrainingDRCase.m','updateForce',{obj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    % Legacy explicit re-evaluation remains available.
%|end
%|obj.SET.FrictionHistory=obj.SET.FrictionTrial;
%|if obj.SET.NativeVerticalMass>0 && reuseNativeForce
%|    obj.SET.VerticalVelocity=gather(obj.SET.VerticalVelocity)+.5*obj.SET.FrictionDT*                      (gather(obj.SET.VerticalAcceleration)+gather(obj.SET.VerticalTrialAcceleration));
%|    obj.SET.VerticalAcceleration=gather(obj.SET.VerticalTrialAcceleration);
%|end
%|obj.SET.BodyVelocity(3)=obj.SET.BodyVelocity(3)+(obj.SET.BodyOrigin(3)-obj.SET.BodyStartOrigin(3))/obj.SET.FrictionDT;
%|obj.SET.FrictionActive=false;
%|obj.SET.FrictionDT=0;
%|@action refitTree
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 按当前网格位置更新包围盒树。
%|topology=obj.SET.Worker.aTriP3(1:end-1,:);
%|t=size(topology,1);
%|assert(t>0&&t<double(intmax('uint32')),'空网格或三角面数量超限。');
%|lo=[min(obj.SET.Worker.aTriPX3(1:t,:),[],2),min(obj.SET.Worker.aTriPY3(1:t,:),[],2),min(obj.SET.Worker.aTriPZ3(1:t,:),[],2)];
%|hi=[max(obj.SET.Worker.aTriPX3(1:t,:),[],2),max(obj.SET.Worker.aTriPY3(1:t,:),[],2),max(obj.SET.Worker.aTriPZ3(1:t,:),[],2)];
%|assert(gather(all(isfinite(lo),'all'))&&gather(all(isfinite(hi),'all'))&&gather(all(isfinite(obj.SET.Worker.aTriNX(1:t)))),                  'TriangleBounded:DegenerateGeometry','退化面或非有限几何须先修复。');
%|if ~isequal(obj.SET.Topology,topology)
%|    obj.SET.Topology=topology;
%|    obj.SET.Tree=f.run('fun/RoadTrainingDRCase.m','buildTriangleBVH',{lo,hi});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|else
%|    obj.SET.Tree=f.run('fun/RoadTrainingDRCase.m','refitTriangleBVH',{obj.SET.Tree,lo,hi});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|obj.SET.Stats.refits=obj.SET.Stats.refits+1;
%|@action query
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    xyz=args{2};
%|end
%|if nIn>=3
%|    pad=args{3};
%|end
%|if nIn>=4
%|    pairLimit=args{4};
%|end
%|if nIn>=5
%|    frontierLimit=args{5};
%|end
%|% 查询候选三角片，并按工作区分块。
%|if nIn<4
%|    pairLimit=obj.SET.MaxPairSlots;
%|end
%|if nIn<5
%|    frontierLimit=obj.SET.MaxFrontierPairs;
%|end
%|[rows,faces,overflow,peak]=f.run('fun/RoadTrainingDRCase.m','queryTriangleBVH',{obj.SET.Tree,xyz,pad,pairLimit,frontierLimit});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|obj.SET.Stats.peakFrontierPairs=max(obj.SET.Stats.peakFrontierPairs,peak);
%|obj.SET.Stats.queries=obj.SET.Stats.queries+1;
%|out1=rows;
%|out2=faces;
%|out3=overflow;
%|@action prepareBlock
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    ids=args{2};
%|end
%|if nIn>=3
%|    nTri_m=args{3};
%|end
%|% 准备一个有界局部接触块。
%|w=obj.SET.Worker;
%|% 独立局部只读模型，输出力仅O(块大小)。第1个虚拟行保留原核的全局首粒材料语义。
%|w.mo=f.run('fun/RoadTrainingDRCase.m','localModel',{obj,ids});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|cIdFilter=any(nTri_m~=w.aTriNum,2);
%|w.cId=find(cIdFilter)+1;
%|w.cNum=numel(w.cId);
%|w.nTri=nTri_m(cIdFilter,:);
%|w.triTime=0;
%|w.lineTime=0;
%|w.pointTime=0;
%|obj.SET.Worker=f.run('fun/RoadTrainingDRCase.m','prepareTriangleBlock',{w});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|@action localModel
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    ids=args{2};
%|end
%|% 建立局部颗粒视图，不复制全局候选矩阵。
%|m=obj.SET.DeviceModel;
%|z=zeros(1,1,'like',m.aX);
%|proxy=struct('mNum',numel(ids)+1,'aX',[z;m.aX(ids);z],                  'aY',[z;m.aY(ids);z],'aZ',[z;m.aZ(ids);z],                  'aR',[z;m.aR(ids);z],'aKN',[m.aKN(1);m.aKN(ids);z],                  'dSide',gather(obj.mo.dSide),'dSideRate',gather(obj.mo.dSideRate));
%|out1=proxy;
%|@action backendName
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 读取三角面接触实际使用的后端。
%|backend='off';
%|if mod(gather(obj.SET.isGPU),2)==1
%|    backend='on';
%|end
%|out1=backend;
%|@action clearDeviceCache
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|% 释放并失效当前设备的接触缓存。
%|obj.SET.BoundaryPointFaces=[];
%|obj.SET.BoundaryLineFaces=[];
%|obj.SET.Worker=[];
%|obj.SET.Tree=[];
%|obj.SET.Topology=[];
%|obj.SET.Blocks={};
%|obj.SET.ReferenceXYZ=[];
%|obj.SET.ReferenceR=[];
%|obj.SET.ReferenceMesh=[];
%|obj.SET.ReferenceMaterial=[];
%|obj.SET.CacheReady=false;
%|obj.SET.CachedOptions=[];
%|obj.SET.ParticleOrder=[];
%|obj.SET.DeviceModel=[];
%|obj.SET.Stats.cacheBytes=0;
%|@action ensureGeometryDevice
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    useGPU=args{2};
%|end
%|% 迁移几何数组，不改变颗粒积分后端。
%|names={'aTriP3','aTriL3','aTriPX3','aTriPY3','aTriPZ3','aTriNX','aTriNY','aTriNZ',                  'aTriKN','aLineP2','aLineKN','aPointX','aPointY','aPointZ','aPointKN','dis_PXYZ'};
%|for k=1:numel(names)
%|    % CPU分支直接取CPU数组，省去逐字段解释调用；GPU分支保持原入口。
%|    if ~useGPU
%|        if isa(obj.SET.(names{k}),'gpuArray'),obj.SET.(names{k})=gather(obj.SET.(names{k}));end
%|    else
%|        obj.SET.(names{k})=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.(names{k}),useGPU});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|end
%|@action prepareGeometry
%|nIn=numel(args);
%|if nIn>=1
%|    obj=args{1};
%|end
%|if nIn>=2
%|    useGPU=args{2};
%|end
%|if nIn>=3
%|    precision=args{3};
%|end
%|% 准备网格、材料及单侧接触法向。
%|if isempty(obj.SET.Worker)
%|    obj.SET.Worker=struct;
%|end
%|floatNames={'aTriPX3','aTriPY3','aTriPZ3','aTriNX','aTriNY','aTriNZ',                  'aTriKN','aLineKN','aPointX','aPointY','aPointZ','aPointKN'};
%|indexNames={'aTriP3','aTriL3','aLineP2'};
%|scalarNames={'aTriNum','aLineNum','aPointNum'};
%|for k=1:numel(floatNames)
%|    obj.SET.Worker.(floatNames{k})=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.(floatNames{k}),useGPU,precision});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|for k=1:numel(indexNames)
%|    obj.SET.Worker.(indexNames{k})=f.run('fun/RoadTrainingDRCase.m','computeArray',{obj.SET.(indexNames{k}),useGPU});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|for k=1:numel(scalarNames)
%|    obj.SET.Worker.(scalarNames{k})=gather(obj.SET.(scalarNames{k}));
%|end
%|obj.SET.Worker.aTriKN(end)=0;
%|obj.SET.Worker.aLineKN(end)=0;
%|obj.SET.Worker.aPointKN(end)=0;
%|obj.SET.Worker.isShear=0;
%|obj.SET.Worker.collectContacts=logical(obj.SET.isShear || obj.SET.MergeSmoothContacts || obj.SET.OneSidedBoundary);
%|obj.SET.Worker.oneSidedBoundary=logical(gather(obj.SET.OneSidedBoundary));
%|if obj.SET.OneSidedBoundary
%|    signNormal=gather(obj.SET.SolidNormalSign);
%|    assert(ismember(signNormal,[-1 1]));
%|    for axis='XYZ'
%|        normalField=['aTriN' axis];
%|        obj.SET.Worker.(normalField)=obj.SET.Worker.(normalField)*signNormal;
%|    end
%|    face=double(gather(obj.SET.Worker.aTriP3(1:end-1,:)));
%|    edge=double(gather(obj.SET.Worker.aTriL3(1:end-1,:)));
%|    if isempty(obj.SET.BoundaryPointFaces)
%|        facetIds=repmat((1:size(face,1))',3,1);
%|        obj.SET.BoundaryPointFaces=sparse(face(:),facetIds,1,obj.SET.aPointNum,size(face,1));
%|        obj.SET.BoundaryLineFaces=sparse(edge(:),facetIds,1,obj.SET.aLineNum,size(face,1));
%|    end
%|    normal=gather([obj.SET.Worker.aTriNX(1:end-1),obj.SET.Worker.aTriNY(1:end-1),obj.SET.Worker.aTriNZ(1:end-1)]);
%|    normal=normal.*gather(obj.SET.Worker.aTriKN(1:end-1)>0);
%|    vertexNormal=zeros(obj.SET.aPointNum,3);
%|    edgeNormal=zeros(obj.SET.aLineNum,3);
%|    for axis=1:3
%|        values=repmat(normal(:,axis),3,1);
%|        vertexNormal(:,axis)=accumarray(face(:),values,[obj.SET.aPointNum 1]);
%|        edgeNormal(:,axis)=accumarray(edge(:),values,[obj.SET.aLineNum 1]);
%|    end
%|    vertexNormal=vertexNormal./max(vecnorm(vertexNormal,2,2),eps);
%|    edgeNormal=edgeNormal./max(vecnorm(edgeNormal,2,2),eps);
%|    for axis=1:3
%|        obj.SET.Worker.(['aPointN' char('X'+axis-1)])=f.run('fun/RoadTrainingDRCase.m','computeArray',{vertexNormal(:,axis),useGPU,precision});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        obj.SET.Worker.(['aLineN' char('X'+axis-1)])=f.run('fun/RoadTrainingDRCase.m','computeArray',{edgeNormal(:,axis),useGPU,precision});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|end
%|@action recordFrame
%|d = args{1};
%|rec = args{2};
%|phase = args{3};
%|time = gather(d.mo.totalT);
%|count = gather(d.mo.mNum);
%|ids = (1:count)';
%|snapshot.schemaVersion = 1;
%|snapshot.stepNumber = rec.step;
%|snapshot.phase = phase;
%|snapshot.stage = phase;
%|snapshot.modelTime = time;
%|snapshot.stageTime = time - rec.startTime;
%|snapshot.particleId = ids;
%|snapshot.positions = gather([d.mo.aX(ids), d.mo.aY(ids), d.mo.aZ(ids)]);
%|snapshot.velocity = gather([d.mo.mVX(ids), d.mo.mVY(ids), d.mo.mVZ(ids)]);
%|snapshot.acceleration = gather([d.mo.mAX(ids), d.mo.mAY(ids), d.mo.mAZ(ids)]);
%|snapshot.radius = gather(d.mo.aR(ids));
%|snapshot.material = gather(d.mo.aMatId(ids));
%|snapshot.nativeTimeStep = gather(d.mo.dT);
%|snapshot.GPULevel = gather(d.mo.GPULevel);
%|snapshot.onGPU = isa(d.mo.aX, 'gpuArray');
%|snapshot.isInterpolated = false;
%|snapshot.particleBackend='MatDEM native CPU';
%|if isa(d.mo.aX,'gpuArray'),snapshot.particleBackend='MatDEM native GPU Level 5';end
%|snapshot.softId = d.GROUP.softSoil;
%|snapshot.fillId = d.GROUP.temporaryFill;
%|if isfield(d.TAG,'roadWheel')
%|    tri = d.TAG.roadWheel;
%|    snapshot.wheelPoints = gather([tri.SET.aPointX, tri.SET.aPointY, tri.SET.aPointZ]);
%|    snapshot.wheelFaces = gather(tri.SET.aTriP3);
%|    snapshot.wheelFacePartId = gather(tri.TAG.wheelFacePartId);
%|    snapshot.wheelCenter = gather(tri.SET.BodyOrigin);
%|    snapshot.wheelReaction = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    snapshot.wheelContactWrench = f.run('fun/RoadTrainingDRCase.m','cpuValue',{tri.SET.ContactWrench});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    snapshot.wheelVelocity = gather(tri.SET.BodyVelocity);
%|    snapshot.wheelOmega = gather(tri.SET.BodyOmega);
%|end
%|rec.index = rec.index + 1;
%|file = [rec.folder sprintf('/frame_%05d.mat', rec.index)];
%|save(file, 'snapshot', '-v7');
%|out1=rec;
%|@action advance
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|if nIn>=2
%|    rec=args{2};
%|end
%|if nIn>=3
%|    duration=args{3};
%|end
%|if nIn>=4
%|    phase=args{4};
%|end
%|% 推进指定物理时长duration，并在跨越保存时刻时记录帧。
%|% 分段仅为了按真实时间保存；每次积分仍由d.balance和当前dT决定。
%|% 用原生积分推进指定物理时长，定时保存；每次记录之间没有人为停留。
%|assert(gather(d.mo.GPULevel) == 5, '原生后端等级应保持5。');
%|endTime = gather(d.mo.totalT) + duration;
%|nextTime = gather(d.mo.totalT) + rec.interval;
%|while gather(d.mo.totalT) < endTime - gather(d.mo.dT) / 2
%|    count = max(1, ceil((min(nextTime, endTime) - gather(d.mo.totalT)) / gather(d.mo.dT)));
%|    f.run('fun/RoadTrainingDRCase.m','integrate',{d,count});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, phase});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    nextTime = nextTime + rec.interval;
%|end
%|out1=rec;
%|@action deposit
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|if nIn>=2
%|    rec=args{2};
%|end
%|if nIn>=3
%|    p=args{3};
%|end
%|if nIn>=4
%|    duration=args{4};
%|end
%|if nIn>=5
%|    finishStage=args{5};
%|end
%|if nIn>=6
%|    phase=args{6};
%|end
%|% finishStage=false：计算这一批应有的落料时间；true：持续到标准阻尼下的平衡验证完成。
%|% 先按接触支撑关系调整制样阻尼，末尾恢复标准阻尼；可选残余颗粒数值消能后，必须另行通过标准阻尼验证。
%|% 无直接接触的颗粒数只用于诊断；最终仍按原有速度、能量、自重残差判据结束。
%|% 终止条件仍包含RMS速度、动能/弹性能比和自重残差连续达标，不能把“没接网”当作任意删除条件。
%|% 投料时推进自由落体间隔；最后一批后直接判断物理平衡。
%|% 不再等“全部颗粒同时接触”，不再接着调用第二套平衡循环。
%|% physical模式仍要求原有严格平衡；majorityReady模式按用户要求采用多数稳定转入通车。
%|assert(gather(d.mo.GPULevel) == 5, '原生后端等级应保持5。');
%|assert(p.airborneDamping >= 0 && p.airborneDamping <= 1 && p.dampingCheckInterval > 0, '落料阻尼参数无效。');
%|fillId = d.GROUP.temporaryFill;
%|moving = setdiff([d.GROUP.softSoil(:); fillId(:)], gather(d.mo.FixZId));
%|standardVis = d.mo.mVis(fillId);
%|% 调用前执行原生d.setStandardVis。
%|preparationDamping = 1;
%|if isfield(p,'preparationDamping')
%|    preparationDamping=p.preparationDamping;
%|end
%|assert(isfinite(preparationDamping) && preparationDamping>=0,'制样阻尼系数无效。');
%|time = gather(d.mo.totalT);
%|endTime = time + duration;
%|nextFrame = time + rec.interval;
%|checkInterval=0.02;
%|if isfield(p,'settlementCheckInterval'),checkInterval=p.settlementCheckInterval;end
%|assert(isfinite(checkInterval)&&checkInterval>0,'平衡检查间隔必须为正。');
%|kineticMode=finishStage && isfield(p,'settlementMethod') && strcmp(p.settlementMethod,'kineticDamping');
%|majorityMode=finishStage && isfield(p,'settlementMethod') && strcmp(p.settlementMethod,'majorityReady');
%|majorityReady=false;majorityCount=0;majorityHeight=nan;majorityStats=struct;
%|if majorityMode
%|    assert(p.majorityFraction>0&&p.majorityFraction<=1&&p.majoritySpeed>0&&p.majorityStableChecks>=1&&p.majorityStableChecks==round(p.majorityStableChecks),'多数稳定参数无效。');
%|end
%|lastKineticEnergy=nan;lastRelaxHeight=nan;relaxHeightStable=0;
%|checkpointClock=tic;checkpointWritten=false;
%|nextCheck = time + checkInterval;
%|history = zeros(0, 3);
%|% 时间、未连通基底/路板支撑的颗粒数、最高表面。
%|normalHistory = zeros(0, 4);
%|% 仅记录标准阻尼验证时的原有四项指标。
%|% 碰撞历史与底部支撑网分开；反弹失去接触时不再恢复无阻尼。
%|touched=any(d.mo.cFilter(fillId,:),2) | d.mo.mVZ(fillId)>0 | hypot(d.mo.mVX(fillId),d.mo.mVY(fillId))>1e-8;
%|reboundTime=0.02;
%|if isfield(p,'reboundRelaxationTime'),reboundTime=p.reboundRelaxationTime;end
%|assert(isfinite(reboundTime)&&reboundTime>0,'反弹阻尼时间必须为正。');
%|normalMode = false;
%|consecutive = 0;
%|% 只在最终沉降阶段检查；不删除颗粒，不修改质量、坐标、接触力或加速度。
%|cleanupEnabled=finishStage && ~kineticMode && ~majorityMode && isfield(p,'tailCleanupMode') && strcmp(p.tailCleanupMode,'quench');
%|cleanupStable=0;cleanupPreviousHeight=nan;
%|cleanupUsed=zeros(0,1);
%|if isfield(d.TAG,'roadPreparationQuench') && ~isempty(d.TAG.roadPreparationQuench)
%|    cleanupUsed=unique(vertcat(d.TAG.roadPreparationQuench.ids));
%|end
%|if cleanupEnabled
%|    assert(p.tailCleanupFraction>0 && p.tailCleanupFraction<1 && p.tailCleanupSpeed>0 && p.tailBulkRmsSpeed>0 && p.tailBulkDriftRadii>0 && p.tailStableChecks>=1 && p.tailStableChecks==round(p.tailStableChecks),'末端消能参数无效。');
%|end
%|while true
%|    time = gather(d.mo.totalT);
%|    % 先按上一段实际使用的阻尼计算残差，再改变阻尼；避免指标与受力时刻错配。
%|    if finishStage && time >= nextCheck - gather(d.mo.dT) / 2
%|        row = f.run('fun/RoadTrainingDRCase.m','balanceMetrics',{d, moving, fillId});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        if majorityMode
%|            fillV2=d.mo.mVX(fillId).^2+d.mo.mVY(fillId).^2+d.mo.mVZ(fillId).^2;
%|            movingV2=d.mo.mVX(moving).^2+d.mo.mVY(moving).^2+d.mo.mVZ(moving).^2;
%|            fillQuiet=gather(mean(fillV2<=p.majoritySpeed^2));
%|            movingQuiet=gather(mean(movingV2<=p.majoritySpeed^2));
%|            supportFraction=d.TAG.roadSupportedFillCount/numel(fillId);
%|            medianHeight=gather(median(d.mo.aZ(fillId)));
%|            heightChange=abs(medianHeight-majorityHeight);
%|            heightStable=isfinite(majorityHeight)&&heightChange<p.tailBulkDriftRadii*gather(median(d.mo.aR(fillId)));
%|            majorityPass=fillQuiet>=p.majorityFraction && movingQuiet>=p.majorityFraction && supportFraction>=p.majorityFraction && heightStable;
%|            if majorityPass,majorityCount=majorityCount+1;else,majorityCount=0;end
%|            majorityReady=majorityCount>=p.majorityStableChecks;
%|            majorityHeight=medianHeight;
%|            majorityStats=struct('fillQuietFraction',fillQuiet,'movingQuietFraction',movingQuiet,'supportedFillFraction',supportFraction,'consecutiveChecks',majorityCount,'requiredFraction',p.majorityFraction,'speedThreshold',p.majoritySpeed);
%|            fprintf('多数稳定检查：填料低速%.1f%%，活动土体低速%.1f%%，填料支撑%.1f%%，连续%d/%d次。\n',100*fillQuiet,100*movingQuiet,100*supportFraction,majorityCount,p.majorityStableChecks);
%|        end
%|        didCleanup=false;
%|        if kineticMode
%|            kineticEnergy=gather(d.status.kineticEs(end));
%|            height=gather(median(d.mo.aZ(fillId)));
%|            heightTolerance=p.tailBulkDriftRadii*gather(median(d.mo.aR(fillId)));
%|            if isfinite(lastRelaxHeight) && abs(height-lastRelaxHeight)<heightTolerance
%|                relaxHeightStable=relaxHeightStable+1;
%|            else
%|                relaxHeightStable=0;
%|            end
%|            % 速度已达标时不再清零，必须让真实受力残差自行通过验证。
%|            descending=isfinite(lastKineticEnergy) && kineticEnergy<lastKineticEnergy;
%|            if relaxHeightStable>=p.relaxationStableChecks && descending && row(2)>=0.005
%|                selected=moving;
%|                before=gather([d.mo.mVX(selected),d.mo.mVY(selected),d.mo.mVZ(selected)]);
%|                removed=gather(sum(0.5*d.mo.mM(selected).*sum(before.^2,2)));
%|                angular=zeros(numel(selected),3);
%|                if d.mo.isRotate && ~isempty(d.mo.mRVX)
%|                    angular=gather([d.mo.mRVX(selected),d.mo.mRVY(selected),d.mo.mRVZ(selected)]);
%|                    removed=removed+gather(sum(0.5*d.mo.mJ(selected).*sum(angular.^2,2)));
%|                    d.mo.mRVX(selected)=0;d.mo.mRVY(selected)=0;d.mo.mRVZ(selected)=0;
%|                end
%|                event=struct('physicalTime',time,'ids',selected(:),'positions',gather([d.mo.aX(selected),d.mo.aY(selected),d.mo.aZ(selected)]),'velocityBefore',before,'angularVelocityBefore',angular,'removedKineticEnergy',removed,'bulkRmsBefore',row(2),'bulkResidualBefore',row(4),'operation','kinetic damping during static preparation; not physical settling dynamics');
%|                if ~isfield(d.TAG,'roadPreparationQuench') || isempty(d.TAG.roadPreparationQuench)
%|                    d.TAG.roadPreparationQuench=event;
%|                else
%|                    d.TAG.roadPreparationQuench(end+1)=event;
%|                end
%|                d.mo.mVX(selected)=0;d.mo.mVY(selected)=0;d.mo.mVZ(selected)=0;
%|                didCleanup=true;consecutive=0;normalMode=true;
%|                relaxHeightStable=0;kineticEnergy=0;
%|                cleanupLog=d.TAG.roadPreparationQuench;
%|                save(fullfile(rec.folder,'preparation_quench_log.mat'),'cleanupLog');
%|                fprintf('静力制样动能消除：活动颗粒%d，移除动能%.6g J；继续标准阻尼受力验证。\n',numel(selected),removed);
%|            end
%|            lastRelaxHeight=height;lastKineticEnergy=kineticEnergy;
%|        end
%|        if cleanupEnabled
%|            fillSpeed2=d.mo.mVX(fillId).^2+d.mo.mVY(fillId).^2+d.mo.mVZ(fillId).^2;
%|            hot=fillId(gather(fillSpeed2)>p.tailCleanupSpeed^2);
%|            quiet=setdiff(fillId,hot);
%|            bulk=setdiff(moving,hot);
%|            currentHeight=gather(median(d.mo.aZ(fillId)));
%|            heightTolerance=p.tailBulkDriftRadii*gather(median(d.mo.aR(fillId)));
%|            bulkSpeed2=d.mo.mVX(bulk).^2+d.mo.mVY(bulk).^2+d.mo.mVZ(bulk).^2;
%|            bulkRms=gather(sqrt(sum(bulkSpeed2)/max(numel(bulk),1)));
%|            viscosity=d.mo.mVis;if isempty(viscosity),viscosity=d.mo.mVisZ;end
%|            bulkForce=d.mo.mM(quiet).*d.mo.mAZ(quiet)+viscosity(quiet).*d.mo.mVZ(quiet);
%|            bulkResidual=gather(abs(sum(bulkForce))/max(sum(abs(d.mo.mGZ(quiet))),eps));
%|            hotMassFraction=gather(sum(d.mo.mM(hot))/max(sum(d.mo.mM(fillId)),eps));
%|            localized=~isempty(hot) && numel(hot)/numel(fillId)<=p.tailCleanupFraction && hotMassFraction<=p.tailCleanupFraction;
%|            heightStable=isfinite(cleanupPreviousHeight) && abs(currentHeight-cleanupPreviousHeight)<heightTolerance;
%|            eligible=localized && ~isempty(bulk) && bulkRms<p.tailBulkRmsSpeed && bulkResidual<0.02 && heightStable;
%|            if eligible,cleanupStable=cleanupStable+1;else,cleanupStable=0;end
%|            cleanupPreviousHeight=currentHeight;
%|            % 只处理从未消能过的残余颗粒，防止反复清零掩盖持续受力不平衡。
%|            selected=setdiff(hot,cleanupUsed);
%|            if cleanupStable>=p.tailStableChecks && ~isempty(selected)
%|                velocityBefore=gather([d.mo.mVX(selected),d.mo.mVY(selected),d.mo.mVZ(selected)]);
%|                removedEnergy=gather(sum(0.5*d.mo.mM(selected).*sum(velocityBefore.^2,2)));
%|                rotationalBefore=zeros(numel(selected),3);
%|                if d.mo.isRotate && ~isempty(d.mo.mRVX)
%|                    rotationalBefore=gather([d.mo.mRVX(selected),d.mo.mRVY(selected),d.mo.mRVZ(selected)]);
%|                    removedEnergy=removedEnergy+gather(sum(0.5*d.mo.mJ(selected).*sum(rotationalBefore.^2,2)));
%|                    d.mo.mRVX(selected)=0;d.mo.mRVY(selected)=0;d.mo.mRVZ(selected)=0;
%|                end
%|                event=struct('physicalTime',time,'ids',selected(:),'positions',gather([d.mo.aX(selected),d.mo.aY(selected),d.mo.aZ(selected)]),'velocityBefore',velocityBefore,'angularVelocityBefore',rotationalBefore,'removedKineticEnergy',removedEnergy,'bulkRmsBefore',bulkRms,'bulkResidualBefore',bulkResidual,'operation','preparation-only velocity quench; not equilibrium acceptance');
%|                if ~isfield(d.TAG,'roadPreparationQuench') || isempty(d.TAG.roadPreparationQuench)
%|                    d.TAG.roadPreparationQuench=event;
%|                else
%|                    d.TAG.roadPreparationQuench(end+1)=event;
%|                end
%|                % 保留当前真实加速度及接触历史；下一步仍由原生积分更新受力，未固定自由度。
%|                d.mo.mVX(selected)=0;d.mo.mVY(selected)=0;d.mo.mVZ(selected)=0;
%|                cleanupUsed=unique([cleanupUsed;selected(:)]);
%|                cleanupStable=0;consecutive=0;normalMode=true;didCleanup=true;
%|                fprintf('末端制样消能：%d颗，移除动能%.6g J；继续标准阻尼积分验证，当前不判定平衡。\n',numel(selected),removedEnergy);
%|                % 保存操作明细，通车前可审计，不以零速瞬间作为完成帧。
%|                cleanupLog=d.TAG.roadPreparationQuench;
%|                save(fullfile(rec.folder,'preparation_quench_log.mat'),'cleanupLog');
%|            end
%|        end
%|        passed = row(2) < 0.005 && row(3) < 0.001 && row(4) < 0.02;
%|        if didCleanup
%|            % 当前row是消能前状态；下一检查点前必须真实积分0.02秒，不能在清零瞬间通过。
%|            consecutive=0;
%|        elseif normalMode
%|            normalHistory(end + 1, :) = row;
%|            %#ok<AGROW>
%|            consecutive = (consecutive + 1) * passed;
%|            normalMode = passed;
%|            % 标准阻尼验证失败时继续真实沉降。
%|            fprintf('%s：标准阻尼验证，RMS=%.4g，能量比=%.4g，自重残差=%.4g，连续通过%d次\n',                              phase, row(2), row(3), row(4), consecutive);
%|        else
%|            normalMode = passed;
%|            fprintf('%s：沉降，RMS=%.4g，能量比=%.4g，自重残差=%.4g\n',                              phase, row(2), row(3), row(4));
%|        end
%|        % 每个检查点保存完整力学状态及明确的未通过指标。
%|        failed={};
%|        if row(2)>=0.005,failed{end+1}='RMS速度';end
%|        if row(3)>=0.001,failed{end+1}='动能/弹性能';end
%|        if row(4)>=0.02,failed{end+1}='自重残差';end
%|        status=struct('physicalTime',time,'rmsSpeed',row(2),'energyRatio',row(3),'weightResidual',row(4),'failedCriteria',{failed},'consecutivePasses',consecutive,'frameFolder',rec.folder,'numericallyQuenched',didCleanup);
%|        if isfield(d.TAG,'roadUnsupportedFillCount'),status.unsupportedFillCount=d.TAG.roadUnsupportedFillCount;status.supportedFillCount=d.TAG.roadSupportedFillCount;end
%|        if majorityMode,status.majority=majorityStats;status.readyForTraffic=majorityReady;end
%|        if cleanupEnabled
%|            status.movingFillCount=numel(hot);status.bulkRmsSpeed=bulkRms;status.bulkWeightResidual=bulkResidual;status.cleanupStableChecks=cleanupStable;
%|        end
%|        checkpointFolder=fullfile(pwd,'TempModel',p.caseName);
%|        fid=fopen(fullfile(checkpointFolder,'RoadStep2_Status.json'),'w');
%|        assert(fid>=0,'无法写入第二步状态文件。');
%|        fprintf(fid,'%s',jsonencode(status));fclose(fid);
%|        checkpointDue=~checkpointWritten || didCleanup || consecutive==3 || majorityReady;
%|        if isfield(p,'settlementCheckpointSeconds'),checkpointDue=checkpointDue || toc(checkpointClock)>=p.settlementCheckpointSeconds;end
%|        if numel(args)>=7 && checkpointDue
%|            B=args{7};batch=p.feedBatchCount;
%|            wasGPU=isa(d.mo.aX,'gpuArray');
%|            d.mo.setGPU('unfixed');d.mo.setGPU('off');
%|            f.run('fun/RoadTrainingDRCase.m','makeCPU',{B});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|            save(fullfile(checkpointFolder,'RoadStep2_Settlement.pending.mat'),'B','d','p','rec','batch','-v7.3');
%|            movefile(fullfile(checkpointFolder,'RoadStep2_Settlement.pending.mat'),fullfile(checkpointFolder,'RoadStep2_Settlement.mat'),'f');
%|            if wasGPU,d.mo.setGPU('on');else,d.mo.setGPU('off');end
%|            d.mo.GPULevel=5;
%|            checkpointWritten=true;checkpointClock=tic;
%|        end
%|        nextCheck = nextCheck + checkInterval;
%|    end
%|    if (finishStage && (consecutive == 3 || majorityReady)) || (~finishStage && time >= endTime - gather(d.mo.dT) / 2)
%|        break;
%|    end
%|    % 标准阻尼只施加给已连接基底/路板支撑的填料。
%|    % 悬空颗粒团内部也可能有接触，不能仅凭“有接触”就赋予大黏性阻尼。
%|    % 邻居表只下载一次，在CPU求布尔连通闭包，避免每次迭代同步GPU。
%|    neighborsCPU=gather(d.mo.nBall(fillId,:));
%|    contactsCPU=gather(d.mo.cFilter(fillId,:));
%|    supportedCPU=true(numel(d.mo.aX),1);supportedCPU(fillId)=false;supportedCPU(end)=false;
%|    while true
%|        nextSupport=supportedCPU;
%|        nextSupport(fillId)=supportedCPU(fillId) | any(contactsCPU & supportedCPU(neighborsCPU),2);
%|        if isequal(nextSupport,supportedCPU),break;end
%|        supportedCPU=nextSupport;
%|    end
%|    grounded=supportedCPU(fillId);
%|    contactNow=any(contactsCPU,2);
%|    touched=touched | contactNow | d.mo.mVZ(fillId)>0 | hypot(d.mo.mVX(fillId),d.mo.mVY(fillId))>1e-8;
%|    unconnected=nnz(~grounded);
%|    viscosity=standardVis*p.airborneDamping;
%|    groundMultiplier=preparationDamping;
%|    if normalMode || kineticMode,groundMultiplier=1;end
%|    viscosity(grounded)=standardVis(grounded)*groundMultiplier;
%|    free=touched & ~grounded;
%|    reboundVis=min(standardVis,d.mo.mM(fillId)/reboundTime);
%|    viscosity(free)=max(viscosity(free),reboundVis(free));
%|    d.mo.mVis(fillId)=viscosity;
%|    d.TAG.roadSupportedFillCount=nnz(grounded);
%|    d.TAG.roadUnsupportedFillCount=unconnected;
%|    time = gather(d.mo.totalT);
%|    if time >= nextFrame - gather(d.mo.dT) / 2
%|        rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, phase});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        history(end + 1, :) = [time, unconnected,                          gather(max(d.mo.aZ(fillId) + d.mo.aR(fillId)))];
%|        %#ok<AGROW>
%|        nextFrame = nextFrame + rec.interval;
%|    end
%|    nextTime = min(time + p.dampingCheckInterval, nextFrame);
%|    if finishStage
%|        nextTime = min(nextTime, nextCheck);
%|    else
%|        nextTime = min(nextTime, endTime);
%|    end
%|    count = max(1, ceil((nextTime - time) / gather(d.mo.dT)));
%|    f.run('fun/RoadTrainingDRCase.m','integrate',{d,count});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|if finishStage
%|    acceptanceMethod='physical';if isfield(p,'settlementMethod'),acceptanceMethod=p.settlementMethod;end
%|    acceptance=struct('readyForTraffic',true,'fullyStaticallyEquilibrated',consecutive==3,'method',acceptanceMethod,'physicalTime',gather(d.mo.totalT),'finalMetrics',row,'criteria','majority ready for traffic; residual velocities and forces retained');
%|    if majorityMode,acceptance.majority=majorityStats;end
%|    d.TAG.roadStage2Acceptance=acceptance;
%|end
%|d.mo.mVis(fillId) = standardVis;
%|rec = f.run('fun/RoadTrainingDRCase.m','recordFrame',{d, rec, phase});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|out1=rec;
%|out2=history;
%|out3=normalHistory;
%|@action balanceMetrics
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|if nIn>=2
%|    moving=args{2};
%|end
%|if nIn>=3
%|    fillId=args{3};
%|end
%|% 返回四列：[物理时间s，活动颗粒RMS速度m/s，动能/弹性能比，自重残差比]。
%|% moving排除完全固定自由度；fillId为空时不计算填料自重残差，因此该项为0。
%|% 原平衡判据共用计算；速度在GPU归约，不下载整块速度矩阵。
%|d.recordStatus();
%|speed2 = d.mo.mVX(moving).^2 + d.mo.mVY(moving).^2 + d.mo.mVZ(moving).^2;
%|rmsSpeed = gather(sqrt(sum(speed2) / numel(moving)));
%|energyRatio = gather(d.status.kineticEs(end) / max(abs(d.status.elasticEs(end)), eps));
%|residual = 0;
%|if ~isempty(fillId)
%|    viscosity = d.mo.mVis;
%|    if isempty(viscosity)
%|        viscosity = d.mo.mVisZ;
%|    end
%|    force = d.mo.mM(fillId) .* d.mo.mAZ(fillId) + viscosity(fillId) .* d.mo.mVZ(fillId);
%|    residual = gather(abs(sum(force)) / max(sum(abs(d.mo.mGZ(fillId))), eps));
%|end
%|row = [gather(d.mo.totalT), rmsSpeed, energyRatio, residual];
%|assert(all(isfinite(row)), '平衡指标出现非有限值。');
%|out1=row;
%|@action equilibrate
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|if nIn>=2
%|    moving=args{2};
%|end
%|if nIn>=3
%|    fillId=args{3};
%|end
%|if nIn>=4
%|    rec=args{4};
%|end
%|if nIn>=5
%|    phase=args{5};
%|end
%|% 底土平衡共用入口。按当前判据连续三次通过才结束，失败会重新累计，不设置迭代次数上限。
%|% 0.005、0.001、0.02分别为现有速度、能量比、自重残差判据，属于数值收敛标准。
%|% 底土仍按原标准检查；复用GPU归约指标计算，不设置迭代上限。
%|history = zeros(0, 4);
%|consecutive = 0;
%|while consecutive < 3
%|    rec = f.run('fun/RoadTrainingDRCase.m','advance',{d, rec, 0.02, phase});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    row = f.run('fun/RoadTrainingDRCase.m','balanceMetrics',{d, moving, fillId});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    history(end + 1, :) = row;
%|    %#ok<AGROW>
%|    passed = row(2) < 0.005 && row(3) < 0.001 && row(4) < 0.02;
%|    consecutive = (consecutive + 1) * passed;
%|    fprintf('%s：检查%d，RMS=%.4g，能量比=%.4g，自重残差=%.4g\n',                      phase, size(history, 1), row(2), row(3), row(4));
%|end
%|out1=rec;
%|out2=history;
%|@action setTimeStep
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|% 排除XYZ均固定的粒子后，按活动颗粒最短固有周期/50取dT。
%|% 改变半径、刚度、密度后应重新调用，不能仅为压缩耗时随意放大稳定时间步。
%|% 沿用原生周期/50规则；完全固定颗粒不作为惯性自由度限制时间步。
%|fixed = intersect(intersect(d.mo.FixXId, d.mo.FixYId), d.mo.FixZId);
%|moving = setdiff((1:d.mo.mNum)', fixed);
%|periods = fs.getBallPeriod(d.mo.aKN(moving), d.mo.aKS(moving), d.mo.mM(moving));
%|d.mo.dT = min(periods) / 50;
%|@action makeCPU
%|nIn=numel(args);
%|if nIn>=1
%|    B=args{1};
%|end
%|% 保存前把已识别的GPU数组收回CPU，保证下次加载及后处理不依赖原GPU数组状态。
%|% 这是存储形式转换，不是复位、压密、重新赋材或重新平衡。
%|% 保存前收集GPU标量和结构体字段；不移动颗粒、不重置速度或物理时钟。
%|objects = {B, B.d, B.d.mo, B.d.status};
%|objects = [objects, B.d.tri];
%|if isfield(B.d.TAG,'roadWheel')
%|    backend=B.d.TAG.roadWheel;
%|    f.run('fun/RoadTrainingDRCase.m','clearDeviceCache',{backend});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    objects{end+1}=backend;
%|end
%|for i = 1:numel(objects)
%|    obj = objects{i};
%|    names = fieldnames(obj);
%|    for j = 1:numel(names)
%|        value = obj.(names{j});
%|        if isa(value, 'gpuArray') || isstruct(value) || iscell(value)
%|            obj.(names{j}) = f.run('fun/RoadTrainingDRCase.m','cpuValue',{value});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|    end
%|end
%|@action cpuValue
%|nIn=numel(args);
%|if nIn>=1
%|    value=args{1};
%|end
%|% 递归处理gpuArray、struct和cell；用于坐标快照和切向历史中的嵌套数组。
%|% 递归收集普通数组、结构体和cell中的GPU数据；供记录和接触历史共用。
%|if isa(value, 'gpuArray')
%|    value = gather(value);
%|elseif isstruct(value)
%|    names = fieldnames(value);
%|    for i = 1:numel(value)
%|        for j = 1:numel(names)
%|            value(i).(names{j}) = f.run('fun/RoadTrainingDRCase.m','cpuValue',{value(i).(names{j})});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|    end
%|elseif iscell(value)
%|    for i = 1:numel(value)
%|        value{i} = f.run('fun/RoadTrainingDRCase.m','cpuValue',{value{i}});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|end
%|out1=value;
%|@action wheelForce
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|% 读取颗粒对车轮的竖向合反力，单位N；符号与加到颗粒上的mTriFZ相反。
%|% 读取颗粒对车轮的竖向合反力；只下载一个GPU归约标量。
%|reaction = gather(-sum(tri.SET.mTriFZ(:)));
%|assert(isfinite(reaction), '车轮反力非有限值。');
%|reaction = max(0, reaction);
%|out1=reaction;
%|@action wheelStiffness
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|% 按实际最小半径的1/1000向下探测，估计竖向反力斜率，最后恢复轮高。
%|% 只进行接触试算，不推进颗粒时间；该斜率供轮载求解加速，不能当成已标定轮胎刚度。
%|% 探测距离随粒径变化；只移动车轮，不推进颗粒时间。
%|f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|before = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|radii=gather(tri.mo.aR(1:tri.mo.mNum));
%|probe=max(min(radii(radii>0))*1e-3,64*eps(max(1,abs(gather(tri.SET.BodyOrigin(3))))));
%|f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel', 0, 0, -probe});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|after = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel', 0, 0, probe});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|stiffness = (after - before) / probe;
%|assert(isfinite(stiffness), '车轮接触刚度非有限值。');
%|out1=stiffness;
%|@action loadWheel
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|if nIn>=2
%|    center=args{2};
%|end
%|if nIn>=3
%|    target=args{3};
%|end
%|if nIn>=4
%|    zRange=args{4};
%|end
%|% 先搜索能够包围目标反力的轮高区间，再二分；现有轮载容差为目标值的2%。
%|% 按实际最小半径的1/4步幅寻找首次接触分支。
%|% 旧指数放大搜索可能一次跨过小颗粒的整个接触带，落在薄壳另一侧。
%|% 区间无法包围目标或浮点精度耗尽仍不达标时明确报错，不把目标4500N直接写成真实反力。
%|% 括号搜索及二分法加载。保留真实不收敛错误，不伪造目标反力。
%|f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|force0 = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|z0 = center(3);
%|history = [z0, force0];
%|assert(target>0 && isfinite(target) && numel(zRange)==2 && zRange(1)<zRange(2));
%|radii=gather(tri.mo.aR(1:tri.mo.mNum));
%|scanStep=min(radii(radii>0))/4;
%|if abs(force0 - target) <= 0.02 * target
%|    reaction = force0;
%|    out1=center;
%|    out2=reaction;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|direction = sign(force0 - target);
%|bracketed = false;
%|trial = 0;
%|previousZ = z0;
%|while ~bracketed
%|    trial = trial + 1;
%|    z = max(zRange(1), min(zRange(2), z0 + direction * scanStep * trial));
%|    if z == previousZ
%|        break;
%|    end
%|    previousZ = z;
%|    f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel', 0, 0, z - center(3)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    center(3) = z;
%|    f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    force = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    history(end + 1, :) = [z, force];
%|    %#ok<AGROW> 不预设数值搜索次数。
%|    if abs(force - target) <= 0.02 * target
%|        tri.TAG.roadLoadTrace=history;
%|        reaction = force;
%|        out1=center;
%|        out2=reaction;
%|        error('RoadCase:ActionReturn','completed');
%|    end
%|    if (force0 - target) * (force - target) <= 0
%|        lo = min(z0, z);
%|        hi = max(z0, z);
%|        if z0 < z
%|            flo = force0 - target;
%|        else
%|            flo = force - target;
%|        end
%|        bracketed = true;
%|    end
%|end
%|tri.TAG.roadLoadTrace = history;
%|if ~bracketed
%|    error('RoadTraining:NoLoadBracket', '轮高搜索不能包围目标反力，请检查接触状态。');
%|end
%|while true
%|    z = (lo + hi) / 2;
%|    if z == lo || z == hi
%|        break;
%|        % 浮点精度耗尽，不是人为迭代次数限制。
%|    end
%|    f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel', 0, 0, z - center(3)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    center(3) = z;
%|    f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    reaction = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    history(end + 1, :) = [z, reaction];
%|    %#ok<AGROW> 不预设数值搜索次数。
%|    if abs(reaction - target) <= 0.02 * target
%|        tri.TAG.roadLoadTrace=history;
%|        out1=center;
%|        out2=reaction;
%|        error('RoadCase:ActionReturn','completed');
%|    end
%|    if sign(reaction - target) == sign(flo)
%|        lo = z;
%|        flo = reaction - target;
%|    else
%|        hi = z;
%|    end
%|end
%|tri.TAG.roadLoadTrace = history;
%|tri.TAG.roadLoadBracket = [lo, hi];
%|error('RoadTraining:LoadNotConverged',                  '轮载未收敛：目标%.6g N，当前%.6g N，轮高[%.17g,%.17g] m。', target, reaction, lo, hi);
%|out1=center;
%|out2=reaction;
%|@action balanceWheel
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|if nIn>=2
%|    center=args{2};
%|end
%|if nIn>=3
%|    target=args{3};
%|end
%|if nIn>=4
%|    stiffness=args{4};
%|end
%|if nIn>=5
%|    zRange=args{5};
%|end
%|% 每个原生力学步的轮高求解入口：优先用上次局部刚度修正，必要时退回括号搜索。
%|% 局部修正的2毫米步幅仅控制数值搜索，不是路面沉降上限，也不是车辆物理速度。
%|% 原生积分回调中的轮载求解。该算法仍需完整工程工况验证。
%|f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|reaction = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|while abs(reaction - target) > 0.02 * target
%|    if ~isfinite(stiffness) || stiffness <= 0
%|        break;
%|    end
%|    z0 = center(3);
%|    force0 = reaction;
%|    dz = max(-0.002, min(0.002, (reaction - target) / stiffness));
%|    z = max(zRange(1), min(zRange(2), z0 + dz));
%|    if abs(z - z0) < 1e-12
%|        break;
%|    end
%|    f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel', 0, 0, z - z0});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    center(3) = z;
%|    f.run('fun/RoadTrainingDRCase.m','updateForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    reaction = f.run('fun/RoadTrainingDRCase.m','wheelForce',{tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    estimate = -(reaction - force0) / (z - z0);
%|    if isfinite(estimate) && estimate > 0
%|        stiffness = estimate;
%|    end
%|    if abs(reaction - target) >= abs(force0 - target)
%|        break;
%|    end
%|end
%|if abs(reaction - target) <= 0.02 * target
%|    out1=center;
%|    out2=stiffness;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|[center, ~] = f.run('fun/RoadTrainingDRCase.m','loadWheel',{tri, center, target, zRange});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|stiffness = f.run('fun/RoadTrainingDRCase.m','wheelStiffness',{tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|out1=center;
%|out2=stiffness;
%|@action filterBoundaryContacts
%|nIn=numel(args);
%|if nIn>=1
%|    c=args{1};
%|end
%|if nIn>=2
%|    tri=args{2};
%|end
%|% 接触记录每行11列：[颗粒ID，特征编号，接触点XYZ，法向XYZ，Fn，KN有效值，颗粒R]。
%|% 根据实际原生漂移和接触历史检查边界可见性，避免薄壳背面通过前面重复施力。
%|% 边/顶点切换采用相邻有效面的方向信息，修复本案例曾出现的平均法向翻转与反力跳变。
%|% 排除隐藏背面，保持越面后原接触的恢复方向。
%|% Hidden back surfaces of a thin solid must not act through its front
%|% surface. A contact crossing the wall retains the outward force,
%|% using exact native drift plus rigid-body motion and contact history.
%|if isempty(c)
%|    out1=c;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|ids=c(:,1);
%|p=gather([tri.mo.aX(ids),tri.mo.aY(ids),tri.mo.aZ(ids)]);
%|previous=p;
%|if tri.SET.FrictionActive && ~isempty(tri.SET.NativeDisplacement)
%|    previous=p-gather(tri.SET.NativeDisplacement(ids,:));
%|    previous=previous-gather(tri.SET.BodyStartOrigin);
%|    angle=gather(tri.SET.BodyOmega(2))*tri.SET.FrictionDT;
%|    x=previous(:,1);
%|    z=previous(:,3);
%|    previous(:,1)=cos(angle)*x+sin(angle)*z;
%|    previous(:,3)=-sin(angle)*x+cos(angle)*z;
%|    previous=previous+gather(tri.SET.BodyOrigin);
%|end
%|front=sum((previous-c(:,3:5)).*c(:,6:8),2)>=0;
%|% 按相邻有效面的可接触方向识别边和顶点，避免平均法向反转。
%|% Feature normals must not change sign when a nearest point moves
%|% from an endpoint onto its edge. Averaged pseudo-normals are
%|% ambiguous at sharp/open tread seams. Check incident active facets
%|% and reconstruct the same radial spring on either feature.
%|nt=gather(tri.SET.aTriNum);
%|nl=gather(tri.SET.aLineNum);
%|for i=find(c(:,2)>nt)'
%|    key=c(i,2);
%|    if key<nt+nl
%|        incident=find(tri.SET.BoundaryLineFaces(key-nt,:));
%|    else
%|        incident=find(tri.SET.BoundaryPointFaces(key-nt-nl,:));
%|    end
%|    incident=incident(gather(tri.SET.aTriKN(incident))>0);
%|    if isempty(incident)
%|        front(i)=false;
%|        continue;
%|    end
%|    normals=gather([tri.SET.aTriNX(incident),tri.SET.aTriNY(incident),tri.SET.aTriNZ(incident)])*gather(tri.SET.SolidNormalSign);
%|    delta=p(i,:)-c(i,3:5);
%|    distance=norm(delta);
%|    currentSide=max(normals*delta')>=0;
%|    front(i)=max(normals*(previous(i,:)-c(i,3:5))')>=0;
%|    signNormal=2*double(currentSide)-1;
%|    if distance>0
%|        c(i,6:8)=signNormal*delta/distance;
%|    end
%|    c(i,9)=c(i,10)*(c(i,11)-signNormal*distance);
%|end
%|if ~isempty(tri.SET.FrictionHistory)
%|    old=f.run('fun/RoadTrainingDRCase.m','cpuValue',{tri.SET.FrictionHistory.contacts});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    back=find(~front);
%|    if ~isempty(back)
%|        match=f.run('fun/RoadTrainingDRCase.m','match',{c(back,:),old,tri});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        front(back(match>0))=true;
%|    end
%|    % A second wall behind the currently active boundary cannot
%|    % become a new contact merely because the center penetrated a
%|    % thin shell. Opposed walls across an open groove stay visible.
%|    q=old(:,3:5)-gather(tri.SET.BodyStartOrigin);
%|    n=old(:,6:8);
%|    angle=gather(tri.SET.BodyOmega(2))*tri.SET.FrictionDT;
%|    ca=cos(angle);
%|    sa=sin(angle);
%|    x=q(:,1);
%|    z=q(:,3);
%|    q(:,1)=ca*x+sa*z;
%|    q(:,3)=-sa*x+ca*z;
%|    x=n(:,1);
%|    z=n(:,3);
%|    n(:,1)=ca*x+sa*z;
%|    n(:,3)=-sa*x+ca*z;
%|    q=q+gather(tri.SET.BodyOrigin);
%|    for i=find(front)'
%|        j=find(old(:,1)==c(i,1));
%|        if isempty(j)
%|            continue;
%|        end
%|        offset=c(i,3:5)-q(j,:);
%|        hidden=sum(n(j,:).*c(i,6:8),2)<-.5 & sum(offset.*n(j,:),2)<-1e-10*c(i,11) & vecnorm(offset,2,2)<2*c(i,11);
%|        if any(hidden)
%|            front(i)=false;
%|        end
%|    end
%|end
%|c=c(front,:);
%|out1=c;
%|@action reduceManifold
%|nIn=numel(args);
%|if nIn>=1
%|    c=args{1};
%|end
%|if nIn>=2
%|    tri=args{2};
%|end
%|% 同一颗粒可能同时命中同一平滑片上的多个三角面；合并这些重复弹簧，保留尖锐或分离表面的接触。
%|% 这是接触流形处理，不是减少颗粒数或降低STL显示精度。
%|% 合并相邻平滑网格片的重复接触。
%|% One closest contact per connected smooth mesh patch. Neighboring
%|% facets approximate one surface and must not act as parallel springs.
%|% Disconnected ribs and sharp/remote surfaces keep separate contacts.
%|if isempty(c)
%|    out1=c;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|assert(tri.SET.SmoothPatchAngle>0&&tri.SET.SmoothPatchAngle<90);
%|mergeSeams=isfield(tri.TAG,'mergeTireSeams') && tri.TAG.mergeTireSeams;
%|if ~mergeSeams
%|    support=f.run('fun/RoadTrainingDRCase.m','featureVertices',{c(:,2),tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|threshold=cosd(gather(tri.SET.SmoothPatchAngle));
%|keep=false(size(c,1),1);
%|[~,order]=sort(c(:,1));
%|sorted=c(order,1);
%|first=[1;find(diff(sorted))+1];
%|last=[first(2:end)-1;numel(sorted)];
%|for group=1:numel(first)
%|    ids=order(first(group):last(group));
%|    n=numel(ids);
%|    if n==1
%|        keep(ids)=true;
%|        continue;
%|    end
%|    parent=1:n;
%|    for a=1:n-1
%|        for b=a+1:n
%|            if dot(c(ids(a),6:8),c(ids(b),6:8))<threshold
%|                continue;
%|            end
%|            if norm(c(ids(a),3:5)-c(ids(b),3:5))>.5*min(c(ids([a b]),11))
%|                continue;
%|            end
%|            if ~mergeSeams
%|                va=support(ids(a),:);va=va(va>0);
%|                if ~any(ismember(support(ids(b),:),va)),continue;end
%|            end
%|            ra=a;
%|            while parent(ra)~=ra
%|                ra=parent(ra);
%|            end
%|            rb=b;
%|            while parent(rb)~=rb
%|                rb=parent(rb);
%|            end
%|            parent(rb)=ra;
%|        end
%|    end
%|    for a=1:n
%|        r=a;
%|        while parent(r)~=r
%|            r=parent(r);
%|        end;
%|        parent(a)=r;
%|    end
%|    for patch=unique(parent)
%|        block=ids(parent==patch);
%|        [~,selected]=max(c(block,9)./c(block,10));
%|        keep(block(selected))=true;
%|    end
%|end
%|c=c(keep,:);
%|out1=c;
%|@action readAssembly
%|nIn=numel(args);
%|if nIn>=1
%|    file=args{1};
%|end
%|if nIn>=2
%|    radius=args{2};
%|end
%|if nIn>=3
%|    particleRadius=args{3};
%|end
%|if nIn>=4
%|    edgeToDiameter=args{4};
%|end
%|% 按轮胎最大径向坐标统一缩放完整装配体，使输入radius成为实际外半径。
%|% 返回wheel几何和info统计；部件编号1参与轮胎接触，其他零件仅显示，Y为轮轴方向。
%|% 读取完整车轮，区分接触轮胎和显示零件。
%|% 本地简化MAT已使用轮轴Y。完整几何用于显示，partId=1为接触轮胎。
%|assert(isscalar(radius)&&isfinite(radius)&&radius>0,'车轮半径必须为正。');
%|source=load(file,'parts','vertices','faces','partId');
%|assert(all(isfield(source,{'parts','vertices','faces','partId'})),'RoadFriction:Assembly','不是分件车轮MAT。');
%|adaptive=nIn>=3;
%|if adaptive
%|    % 按本次模型实际最小半径匹配接触网格。
%|    % 两参数旧调用保持原网格；第三参数是实际半径，不是标称直径。
%|    % 目标最长边=最小颗粒直径*edgeToDiameter，默认比例1；没有面数上限。
%|    if nIn<4
%|        edgeToDiameter=1;
%|    end
%|    assert(isscalar(particleRadius)&&isfinite(particleRadius)&&particleRadius>0);
%|    assert(isscalar(edgeToDiameter)&&isfinite(edgeToDiameter)&&edgeToDiameter>0);
%|    targetEdge=2*particleRadius*edgeToDiameter;
%|    % 从同一轮胎的粗/中/原始STL导入网格选择起点。
%|    % 小粒径优先用更完整的原始几何，而非仅在粗平面上增加无效小面。
%|    selected=file;
%|    levels={'coarse','medium','full'};
%|    [~,baseName]=fileparts(file);
%|    if startsWith(baseName,'local_complete_wheel_') && ~endsWith(baseName,'_training')
%|        for level=1:numel(levels)
%|            candidate=fullfile(fileparts(file),['local_complete_wheel_' levels{level} '.mat']);
%|            assert(isfile(candidate),'RoadFriction:MissingMesh','缺少配套轮胎网格：%s',candidate);
%|            candidateData=load(candidate,'parts');
%|            t=candidateData.parts{1};
%|            scale=radius/max(hypot(t.vertices(:,1),t.vertices(:,3)));
%|            e=sort([t.faces(:,[1 2]);t.faces(:,[2 3]);t.faces(:,[3 1])],2);
%|            e=unique(e,'rows');
%|            lengths=vecnorm(t.vertices(e(:,1),:)-t.vertices(e(:,2),:),2,2)*scale;
%|            lengths=sort(lengths);
%|            selected=candidate;
%|            if lengths(ceil(.90*numel(lengths)))<=targetEdge
%|                break;
%|            end
%|        end
%|    end
%|    tireData=load(selected,'parts');
%|    t=tireData.parts{1};
%|    scale=radius/max(hypot(t.vertices(:,1),t.vertices(:,3)));
%|    [v,tireFaces]=f.run('fun/RoadTrainingDRCase.m','refineTire',{t.vertices*scale,t.faces,targetEdge});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    % 轮毂/螺栓只显示，保持输入粗装配体精度，不随接触网格一起膨胀。
%|    source.vertices=v;
%|    source.faces=tireFaces;
%|    source.partId=ones(size(tireFaces,1),1);
%|    for part=2:numel(source.parts)
%|        component=source.parts{part};
%|        offset=size(source.vertices,1);
%|        source.vertices=[source.vertices;component.vertices*scale];
%|        source.faces=[source.faces;component.faces+offset];
%|        source.partId=[source.partId;repmat(part,size(component.faces,1),1)];
%|    end
%|    source.parts{1}=struct('vertices',v,'faces',tireFaces);
%|    % 已换算为m，不重复缩放。
%|end
%|tire=source.parts{1}.vertices;
%|scale=radius/max(hypot(tire(:,1),tire(:,3)));
%|if adaptive
%|    scale=1;
%|end
%|vertices=source.vertices*scale;
%|wheel=struct('X',vertices(:,1),'Y',vertices(:,2),'Z',vertices(:,3),                  'R',ones(size(vertices,1),1)*radius/20,'DT',source.faces,'partId',source.partId);
%|faces=source.parts{1}.faces;
%|edges=sort([faces(:,[1 2]);faces(:,[2 3]);faces(:,[3 1])],2);
%|[~,~,j]=unique(edges,'rows');
%|count=accumarray(j,1);
%|assert(~any(count>2),'RoadFriction:Assembly','接触胎面存在非流形边。');
%|info=struct('source',file,'triangles',size(source.faces,1),'contactTriangles',nnz(source.partId==1),                  'vertices',size(vertices,1),'radiusM',radius,'widthM',(max(tire(:,2))-min(tire(:,2)))*scale,                  'boundaryEdges',nnz(count==1),'geometry','Complete wheel; tire contact only; Y axle; uniform scale');
%|if adaptive
%|    lengths=vecnorm(vertices(edges(:,1),:)-vertices(edges(:,2),:),2,2);
%|    info.selectedTireSource=selected;
%|    info.minimumParticleRadiusM=particleRadius;
%|    info.targetMaxEdgeM=targetEdge;
%|    info.maxContactEdgeM=max(lengths);
%|    info.edgeToParticleDiameter=edgeToDiameter;
%|    info.adaptive=true;
%|    assert(info.maxContactEdgeM<=targetEdge*(1+1e-12),'接触网格最长边未达标。');
%|    fprintf('自适应轮胎：最小颗粒R=%.6g m，目标最长边=%.6g m，实际最长边=%.6g m，接触面%d。\n',                      particleRadius,targetEdge,info.maxContactEdgeM,info.contactTriangles);
%|end
%|out1=wheel;
%|out2=info;
%|@action refineTire
%|nIn=numel(args);
%|if nIn>=1
%|    v=args{1};
%|end
%|if nIn>=2
%|    tireFaces=args{2};
%|end
%|if nIn>=3
%|    maxEdge=args{3};
%|end
%|% 共享边同步二分，保持朝向及胎纹尖边，不产生悬挂节点。
%|% 细分保留选定STL的分片线性表面，不虚构STL中不存在的曲率或修补开放边。
%|% 只有超过目标长度的边被切分；相邻三角形共用同一个中点。
%|while true
%|    n=size(tireFaces,1);
%|    raw=[tireFaces(:,[1 2]);tireFaces(:,[2 3]);tireFaces(:,[3 1])];
%|    [edges,~,mapping]=unique(sort(raw,2),'rows');
%|    long=vecnorm(v(edges(:,1),:)-v(edges(:,2),:),2,2)>maxEdge*(1+1e-12);
%|    if ~any(long)
%|        break;
%|    end
%|    middle=zeros(size(edges,1),1);
%|    middle(long)=size(v,1)+(1:nnz(long));
%|    v=[v;(v(edges(long,1),:)+v(edges(long,2),:))/2];
%|    %#ok<AGROW>
%|    m=reshape(middle(mapping),n,3);
%|    code=(m(:,1)>0)+2*(m(:,2)>0)+4*(m(:,3)>0);
%|    blocks=cell(8,1);
%|    blocks{1}=tireFaces(code==0,:);
%|    % 同时切1条、2条、3条边，共7种拓扑；每个子面保持原面法向。
%|    patterns={ [1 4 3;4 2 3], [2 5 1;5 3 1],                      [4 2 5;1 4 5;1 5 3], [3 6 2;6 1 2],                      [6 1 4;3 6 4;3 4 2], [5 3 6;2 5 6;2 6 1],                      [1 4 6;4 2 5;6 5 3;4 5 6] };
%|    for c=1:7
%|        p=[tireFaces(code==c,:),m(code==c,:)];
%|        pattern=patterns{c};
%|        children=cell(size(pattern,1),1);
%|        for j=1:size(pattern,1)
%|            children{j}=p(:,pattern(j,:));
%|        end
%|        blocks{c+1}=vertcat(children{:});
%|    end
%|    tireFaces=vertcat(blocks{:});
%|end
%|out1=v;
%|out2=tireFaces;
%|@action advancePose
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|if nIn>=2
%|    cfg=args{2};
%|end
%|% 按一个原生dT推进一次平移和旋转，返回轮心、前进速度和角速度。
%|% omega默认由v、滚动半径和滑转率换算；仅在设置NativeVerticalMass>0时使用相应竖向惯性分支。
%|% 按当前时间步一次更新车轮平移和旋转。
%|% 正式积分与设备测速共用同一运动步，避免测速漏算切向历史。
%|dt=gather(tri.mo.dT);
%|steps=ceil(cfg.wheelSegmentTime/dt);
%|dx=(cfg.wheelEndX-cfg.wheelStartX)/cfg.wheelSegments/steps;
%|speed=dx/dt;
%|omega=cfg.wheelAngularVelocity;
%|if isempty(omega)
%|    omega=speed/(cfg.wheelRollingRadius*(1-cfg.wheelSlipRatio));
%|end
%|center=gather(tri.SET.BodyOrigin);
%|dz=0;
%|if tri.SET.NativeVerticalMass>0
%|    dz=dt*gather(tri.SET.VerticalVelocity)+.5*dt^2*gather(tri.SET.VerticalAcceleration);
%|end
%|f.run('fun/RoadTrainingDRCase.m','beginFrictionStep',{tri,dt,center,[speed 0 0],[0 omega 0]});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|% Combine translation and rotation: update mesh geometry once.
%|ids=tri.SET.GROUP.wheelPoint;
%|x=tri.SET.aPointX(ids)-center(1);
%|z=tri.SET.aPointZ(ids)-center(3);
%|angle=omega*dt;
%|ca=cos(angle);
%|sa=sin(angle);
%|tx=ca*x+sa*z-x+dx;
%|tz=-sa*x+ca*z-z+dz;
%|f.run('fun/RoadTrainingDRCase.m','moveGroup',{tri,'wheel',tx,zeros(size(tx),'like',tx),tz});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|center(1)=center(1)+dx;
%|center(3)=center(3)+dz;
%|tri.SET.BodyOrigin=center;
%|out1=center;
%|out2=speed;
%|out3=omega;
%|@action evaluate
%|nIn=numel(args);
%|if nIn>=1
%|    c=args{1};
%|end
%|if nIn>=2
%|    tri=args{2};
%|end
%|% 根据接触点的粒子-轮面相对切向速度更新切向弹簧，并以mu*Fn执行库仑滑动返回映射。
%|% 返回颗粒切向力、待提交的历史，以及轮轴合力/力矩和接触数等统计。
%|% 本原生颗粒模型只含其已有的平动自由度，这里没有额外假设颗粒自转积分。
%|% 计算轮面切向弹簧、库仑滑动和轮轴合力矩。
%|mu=gather(tri.SET.FrictionMu);
%|ratio=gather(tri.SET.FrictionKtRatio);
%|damping=gather(tri.SET.FrictionDamping);
%|assert(isscalar(mu)&&isfinite(mu)&&mu>=0&&isscalar(ratio)&&isfinite(ratio)&&ratio>0&&                  isscalar(damping)&&isfinite(damping)&&damping>=0,'RoadFriction:Material','无效切向接触材料。');
%|count=size(c,1);
%|xi=zeros(count,3);
%|n=c(:,6:8);
%|old=f.run('fun/RoadTrainingDRCase.m','cpuValue',{tri.SET.FrictionHistory});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|if ~isempty(old)&&~isempty(c)
%|    match=f.run('fun/RoadTrainingDRCase.m','match',{c,old.contacts,tri});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    active=find(match>0);
%|    j=match(active);
%|    % 最短旋转平行输运，避免跨平滑面时丢失已有切向弹簧。
%|    a=old.contacts(j,6:8);
%|    b=n(active,:);
%|    v=cross(a,b,2);
%|    u=old.xi(j,:);
%|    cosine=sum(a.*b,2);
%|    rotated=u+cross(v,u,2)+cross(v,cross(v,u,2),2)./(1+cosine);
%|    xi(active,:)=rotated-sum(rotated.*b,2).*b;
%|end
%|pid=c(:,1);
%|vp=zeros(count,3);
%|if count>0
%|    vp=gather([tri.mo.mVX(pid),tri.mo.mVY(pid),tri.mo.mVZ(pid)]);
%|end
%|dt=0;
%|if tri.SET.FrictionActive
%|    dt=tri.SET.FrictionDT;
%|end
%|velocity=gather(tri.SET.BodyVelocity);
%|if dt>0
%|    velocity(3)=velocity(3)+(gather(tri.SET.BodyOrigin(3))-gather(tri.SET.BodyStartOrigin(3)))/dt;
%|end
%|wall=velocity+cross(repmat(gather(tri.SET.BodyOmega),count,1),c(:,3:5)-gather(tri.SET.BodyOrigin),2);
%|relative=vp-wall;
%|vt=relative-sum(relative.*n,2).*n;
%|xi=xi+dt*vt;
%|kt=ratio*c(:,10);
%|trial=-kt.*xi-damping*vt;
%|magnitude=vecnorm(trial,2,2);
%|limit=mu*c(:,9);
%|sliding=magnitude>limit;
%|scale=ones(count,1);
%|scale(sliding)=limit(sliding)./magnitude(sliding);
%|ft=trial.*scale;
%|% 返回映射：滑动后的弹性历史与截断后的力保持一致。
%|if any(sliding)
%|    xi(sliding,:)=-(ft(sliding,:)+damping*vt(sliding,:))./kt(sliding);
%|end
%|if mu==0
%|    xi(:)=0;
%|end
%|state=struct('contacts',c,'xi',xi);
%|forceOnWheel=-(n.*c(:,9)+ft);
%|torque=cross(c(:,3:5)-gather(tri.SET.BodyOrigin),forceOnWheel,2);
%|wrench=struct('force',sum(forceOnWheel,1),'moment',sum(torque,1),                  'contactCount',count,'slidingContacts',nnz(sliding),                  'elasticEnergy',sum(.5*kt.*sum(xi.^2,2)),                  'tangentialPowerOnRelativeMotion',sum(sum(ft.*vt,2)),                  'historyBackend','CPU sparse matching; selected CPU/GPU normal kernel');
%|assert(all(isfinite([ft(:);xi(:)])),'RoadFriction:NonFinite','非有限切向力或历史。');
%|out1=ft;
%|out2=state;
%|out3=wrench;
%|@action match
%|nIn=numel(args);
%|if nIn>=1
%|    c=args{1};
%|end
%|if nIn>=2
%|    old=args{2};
%|end
%|if nIn>=3
%|    tri=args{3};
%|end
%|% 在同一颗粒内部匹配前后时间步的面、边、点接触，避免历史错传到空间相近的另一条胎纹。
%|% 先匹配相同特征，再检查相邻拓扑与法向连续性；采用稀疏真实接触，不建颗粒数乘面数矩阵。
%|% 在同一颗粒内匹配前后接触历史。
%|% 只在同一颗粒内一对一匹配，不建立颗粒数×面数矩阵。
%|% 相同特征优先；跨面仅在接触点相近、法向连续时转移。
%|match=zeros(size(c,1),1);
%|used=false(size(old,1),1);
%|[shared,newRow,oldRow]=intersect(c(:,1:2),old(:,1:2),'rows','stable');
%|%#ok<ASGLU>
%|for k=1:numel(newRow)
%|    i=newRow(k);
%|    j=oldRow(k);
%|    if dot(c(i,6:8),old(j,6:8))>.5&&norm(c(i,3:5)-old(j,3:5))<=2*c(i,11)
%|        match(i)=j;
%|        used(j)=true;
%|    end
%|end
%|remaining=find(match==0);
%|support=f.run('fun/RoadTrainingDRCase.m','featureVertices',{c(:,2),tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|oldSupport=f.run('fun/RoadTrainingDRCase.m','featureVertices',{old(:,2),tri});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|[oldIds,order]=sort(old(:,1));
%|uniqueIds=unique(oldIds);
%|first=[1;find(diff(oldIds))+1];
%|last=[first(2:end)-1;numel(oldIds)];
%|[has,location]=ismember(c(remaining,1),uniqueIds);
%|for k=find(has)'
%|    i=remaining(k);
%|    block=order(first(location(k)):last(location(k)));
%|    block=block(~used(block));
%|    if isempty(block)
%|        continue;
%|    end
%|    distance=vecnorm(old(block,3:5)-c(i,3:5),2,2);
%|    vertices=support(i,:);
%|    vertices=vertices(vertices>0);
%|    adjacent=any(ismember(oldSupport(block,:),vertices),2);
%|    eligible=adjacent & sum(old(block,6:8).*c(i,6:8),2)>.5 & distance<=.5*c(i,11);
%|    distance(~eligible)=inf;
%|    [value,j]=min(distance);
%|    if isfinite(value)
%|        match(i)=block(j);
%|        used(block(j))=true;
%|    end
%|end
%|out1=match;
%|@action featureVertices
%|nIn=numel(args);
%|if nIn>=1
%|    keys=args{1};
%|end
%|if nIn>=2
%|    tri=args{2};
%|end
%|% 将面/边/点的统一编号还原为支撑顶点，用来判断拓扑相邻；哨兵编号不作为真实接触特征。
%|% 取得面、边、点的拓扑支撑顶点。
%|% 特征必须在网格拓扑上相邻；不把历史传给空间接近的另一条胎纹。
%|nt=gather(tri.SET.aTriNum);
%|nl=gather(tri.SET.aLineNum);
%|support=zeros(numel(keys),3);
%|face=keys<nt;
%|line=keys>nt & keys<nt+nl;
%|point=keys>nt+nl;
%|support(face,:)=gather(tri.SET.aTriP3(keys(face),:));
%|support(line,1:2)=gather(tri.SET.aLineP2(keys(line)-nt,:));
%|support(point,1)=keys(point)-nt-nl;
%|out1=support;
%|@action readTire
%|nIn=numel(args);
%|if nIn>=1
%|    file=args{1};
%|end
%|if nIn>=2
%|    radius=args{2};
%|end
%|% 另一种轮胎几何读取入口；当前第三步装配体调用的是readAssembly，并非此函数。
%|% 读取并等比缩放轮胎STL。
%|% 本地候选是二进制STL，原轴向Z；转为MatDEM轮轴Y，等比缩放。
%|assert(isscalar(radius)&&isfinite(radius)&&radius>0,'RoadFriction:Radius','半径必须有限且为正。');
%|fid=fopen(file,'rb','ieee-le');
%|assert(fid>=0,'RoadFriction:STL','无法读取轮胎STL。');
%|cleanup=onCleanup(@()fclose(fid));
%|fseek(fid,80,'bof');
%|count=fread(fid,1,'uint32');
%|data=fread(fid,[50,count],'*uint8');
%|assert(numel(data)==50*count,'RoadFriction:STL','STL长度错误。');
%|raw=reshape(typecast(reshape(data(13:48,:),[],1),'single'),3,[])';
%|[p,~,index]=unique(double(raw),'rows');
%|faces=reshape(index,3,[])';
%|p=p-(min(p,[],1)+max(p,[],1))/2;
%|p=p(:,[1 3 2]);
%|scale=radius/max(hypot(p(:,1),p(:,3)));
%|p=p*scale;
%|area=vecnorm(cross(p(faces(:,2),:)-p(faces(:,1),:),p(faces(:,3),:)-p(faces(:,1),:),2),2,2);
%|assert(all(area>0),'RoadFriction:STL','网格存在退化面，需要先修复。');
%|[~,keep]=unique(sort(faces,2),'rows','stable');
%|faces=faces(keep,:);
%|edges=sort([faces(:,[1 2]);faces(:,[2 3]);faces(:,[3 1])],2);
%|[~,~,eid]=unique(edges,'rows');
%|edgeCount=accumarray(eid,1);
%|assert(~any(edgeCount>2),'RoadFriction:STL','轮胎存在非流形边。');
%|wheel=struct('X',p(:,1),'Y',p(:,2),'Z',p(:,3),'DT',faces,                  'R',ones(size(p,1),1)*radius/20);
%|info=struct('source',file,'triangles',size(faces,1),'vertices',size(p,1),                  'radiusM',max(hypot(p(:,1),p(:,3))),'widthM',max(p(:,2))-min(p(:,2)),                  'scaleFromSourceUnits',scale,'boundaryEdges',nnz(edgeCount==1),                  'geometry','Imported CAD tire; uniform scale, rigid, no rubber deformation');
%|out1=wheel;
%|out2=info;
%|@action setup
%|nIn=numel(args);
%|if nIn>=1
%|    caseRoot=args{1};
%|end
%|assert(isfolder(fullfile(caseRoot,'fun')) && isfile(fullfile(caseRoot,'fun','RoadTrainingDRCase.m')),                  '请按案例包相对路径合入MatDEM运行目录，再运行三个阶段脚本。');
%|% 本案例材料在第二步内定义，车轮文件由第三步单独检查。
%|% CPU/GPU均使用原生积分；启用GPU时等级固定5。
%|@action nativeParticles
%|nIn=numel(args);
%|if nIn>=1
%|    mo=args{1};
%|end
%|% 关闭旧检查点可能带入的专用融合标记，恢复原生受力/热统计路径。
%|mo.SET.roadStep2CUDA=false;
%|if isfield(mo.SET,'roadOriginalIsHeat')
%|    mo.isHeat=mo.SET.roadOriginalIsHeat;
%|end
%|assert(gather(mo.GPULevel)==5,'原生后端等级应保持5。');
%|@action getIndexValue
%|nIn=numel(args);
%|if nIn>=1
%|    Index=args{1};
%|end
%|varargin=args(2:end);
%|varargout=cell(size(varargin));
%|for i=1:length(varargin)
%|    vIn=varargin{i};
%|    varargout{i}=vIn(Index);
%|end
%|if (sum(size(varargout{1})==size(Index))~=2)
%|    for i=1:length(varargin)
%|        varargout{i}=varargout{i}';
%|    end
%|end
%|if numel(varargout)>=1
%|    out1=varargout{1};
%|end;
%|if numel(varargout)>=2
%|    out2=varargout{2};
%|end;
%|if numel(varargout)>=3
%|    out3=varargout{3};
%|end;
%|if numel(varargout)>=4
%|    out4=varargout{4};
%|end;
%|if numel(varargout)>=5
%|    out5=varargout{5};
%|end;
%|if numel(varargout)>=6
%|    out6=varargout{6};
%|end;
%|if numel(varargout)>=7
%|    out7=varargout{7};
%|end;
%|if numel(varargout)>=8
%|    out8=varargout{8};
%|end;
%|if numel(varargout)>=9
%|    out9=varargout{9};
%|end;
%|@action cleanNMatrix
%|nIn=numel(args);
%|if nIn>=1
%|    nMatrix=args{1};
%|end
%|if nIn>=2
%|    contactFilter=args{2};
%|end
%|if nIn>=3
%|    aNum=args{3};
%|end
%|[mNum,nNum]=size(nMatrix);
%|nNum2=max(sum(contactFilter,2));
%|nNum2=gather(nNum2);
%|nMatrix2=ones(mNum,nNum2,'like',nMatrix)*aNum;
%|nRowI=f.run('fun/RoadTrainingDRCase.m','computeArray',{(1:mNum)',isa(nMatrix,'gpuArray')})*ones(1,nNum,'like',nMatrix);
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nRowI=nRowI(contactFilter);
%|nColumnI=cumsum(contactFilter,2);
%|nColumnI=nColumnI(contactFilter);
%|ic=nRowI+(nColumnI-1)*mNum;
%|nMatrix2(ic)=nMatrix(contactFilter);
%|out1=nMatrix2;
%|@action getNPoint
%|nIn=numel(args);
%|if nIn>=1
%|    nTriP1=args{1};
%|end
%|if nIn>=2
%|    aX0=args{2};
%|end
%|if nIn>=3
%|    aY0=args{3};
%|end
%|if nIn>=4
%|    aZ0=args{4};
%|end
%|if nIn>=5
%|    aR0=args{5};
%|end
%|if nIn>=6
%|    cId0=args{6};
%|end
%|if nIn>=7
%|    aPointX=args{7};
%|end
%|if nIn>=8
%|    aPointY=args{8};
%|end
%|if nIn>=9
%|    aPointZ=args{9};
%|end
%|if nIn>=10
%|    dSide=args{10};
%|end
%|% 保留旧接口；无哨兵列、无候选行、空候选都明确处理。
%|aPointNum=numel(aPointX);
%|if isempty(nTriP1)||isempty(cId0)
%|    nPoint=zeros(0,0,'like',nTriP1);
%|    cPointId=zeros(0,1);
%|    out1=nPoint;
%|    out2=cPointId;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|xt=aPointX';
%|yt=aPointY';
%|zt=aPointZ';
%|window=(aR0(cId0)+dSide)*ones(1,size(nTriP1,2));
%|keep=abs(xt(nTriP1)-aX0(cId0))<window;
%|keep=keep&abs(yt(nTriP1)-aY0(cId0))<window;
%|keep=keep&abs(zt(nTriP1)-aZ0(cId0))<window;
%|% 哨兵即使复制了真实点坐标，也不构成真实点候选。
%|keep=keep&nTriP1~=aPointNum;
%|cPointId=find(any(keep,2));
%|selected=nTriP1(cPointId,:);
%|selected(~keep(cPointId,:))=aPointNum;
%|selected=sort(selected,2);
%|if isempty(cPointId)
%|    nPoint=zeros(0,0,'like',nTriP1);
%|    out1=nPoint;
%|    out2=cPointId;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|width=max(sum(selected~=aPointNum,2));
%|nPoint=selected(:,1:width);
%|out1=nPoint;
%|out2=cPointId;
%|@action markSameValue
%|nIn=numel(args);
%|if nIn>=1
%|    A=args{1};
%|end
%|if nIn>=2
%|    B=args{2};
%|end
%|if nIn>=3
%|    aNum=args{3};
%|end
%|% 按行集合成员关系；重复B值全部正确匹配，工作临时量按行分块。
%|assert(size(A,1)==size(B,1),'trifs:RowMismatch','A/B必须具有相同行数。');
%|wasGPU=isa(A,'gpuArray')||isa(B,'gpuArray');
%|if wasGPU
%|    A=gpuArray(A);
%|    B=gpuArray(B);
%|end
%|[m,nb]=size(B);
%|na=size(A,2);
%|width=na+nb;
%|sameFilter=false(m,nb);
%|if wasGPU
%|    sameFilter=gpuArray(sameFilter);
%|end
%|if m>0&&nb>0
%|    blockRows=max(1,floor(65536/max(width,1)));
%|    for first=1:blockRows:m
%|        ids=first:min(first+blockRows-1,m);
%|        count=numel(ids);
%|        [values,order]=sort([A(ids,:),B(ids,:)],2);
%|        % MATLAB稳定排序使相同值的A位于B之前；前缀保存最近A的位置。
%|        % 重复B共享同一最近A，既不依赖原B排序，也没有首列回绕。
%|        columns=f.run('fun/RoadTrainingDRCase.m','computeArray',{1:width,wasGPU});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        lastA=cummax((order<=na).*columns,2);
%|        row=repmat(f.run('fun/RoadTrainingDRCase.m','computeArray',{(1:count)',wasGPU}),1,width);
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        found=lastA>0&values(row+max(lastA-1,0)*count)==values;
%|        if wasGPU
%|            nextA=width+1-fliplr(cummax(fliplr((order<=na).*(width+1-columns)),2));
%|            found=found|(nextA<=width&values(row+(min(nextA,width)-1)*count)==values);
%|        end
%|        fromB=order>na;
%|        position=row(fromB)+(order(fromB)-na-1)*count;
%|        result=false(count,nb);
%|        if wasGPU
%|            result=gpuArray(result);
%|        end;
%|        result(position)=found(fromB);
%|        sameFilter(ids,:)=result|(B(ids,:)==aNum);
%|    end
%|end
%|if wasGPU
%|    sameFilter=gpuArray(sameFilter);
%|end
%|out1=sameFilter;
%|@action uniqueMatrix
%|nIn=numel(args);
%|if nIn>=1
%|    A=args{1};
%|end
%|if nIn>=2
%|    defaultV=args{2};
%|end
%|if nIn==1
%|    defaultV=0;
%|end
%|mNum=size(A,1);
%|N0Sort=sort(A,2,'ascend');
%|nDiff=[true(mNum,1),diff(N0Sort,1,2)~=0];
%|nNum0=size(A,2);
%|nNum=gather(max(sum(nDiff,2)));
%|nColumnI=cumsum(nDiff,2);
%|nColumnI=nColumnI(nDiff);
%|nRowI=f.run('fun/RoadTrainingDRCase.m','computeArray',{(1:mNum)',isa(A,'gpuArray')})*ones(1,nNum0,'like',A);
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nRowI=nRowI(nDiff);
%|ic=nRowI+(nColumnI-1)*mNum;
%|C=ones(mNum,nNum,'like',A)*defaultV;
%|C(ic)=N0Sort(nDiff);
%|out1=C;
%|out2=ic;
%|@action getNBoundingBox2
%|nIn=numel(args);
%|if nIn>=1
%|    nBallGrid=args{1};
%|end
%|if nIn>=2
%|    B1X=args{2};
%|end
%|if nIn>=3
%|    B1Y=args{3};
%|end
%|if nIn>=4
%|    B1Z=args{4};
%|end
%|if nIn>=5
%|    B1RX=args{5};
%|end
%|if nIn>=6
%|    B1RY=args{6};
%|end
%|if nIn>=7
%|    B1RZ=args{7};
%|end
%|if nIn>=8
%|    B2X=args{8};
%|end
%|if nIn>=9
%|    B2Y=args{9};
%|end
%|if nIn>=10
%|    B2Z=args{10};
%|end
%|if nIn>=11
%|    B2RX=args{11};
%|end
%|if nIn>=12
%|    B2RY=args{12};
%|end
%|if nIn>=13
%|    B2RZ=args{13};
%|end
%|if nIn>=14
%|    dSide=args{14};
%|end
%|if nIn>=15
%|    gpuLevel=args{15};
%|end
%|m_Num1=length(B1X);
%|a_Num2=length(B2X);
%|if gpuLevel==0
%|    % will not use GPU
%|    B1X=gather(B1X);
%|    B1Y=gather(B1Y);
%|    B1Z=gather(B1Z);
%|    B1RX=gather(B1RX);
%|    B1RY=gather(B1RY);
%|    B1RZ=gather(B1RZ);
%|    B2X=gather(B2X);
%|    B2Y=gather(B2Y);
%|    B2Z=gather(B2Z);
%|    B2RX=gather(B2RX);
%|    B2RY=gather(B2RY);
%|    B2RZ=gather(B2RZ);
%|    nBallGrid=gather(nBallGrid);
%|else
%|    nBallGrid=gpuArray(nBallGrid);
%|end
%|% B2RXT, Bounding box 2, Radius, X direction, Transform
%|if size(nBallGrid,2)~=1
%|    B2XT=B2X';
%|    B2YT=B2Y';
%|    B2ZT=B2Z';
%|    B2RXT=B2RX';
%|    B2RYT=B2RY';
%|    B2RZT=B2RZ';
%|else
%|    B2XT=B2X;
%|    B2YT=B2Y;
%|    B2ZT=B2Z;
%|    B2RXT=B2RX;
%|    B2RYT=B2RY;
%|    B2RZT=B2RZ;
%|end
%|nBallGrid=nBallGrid+(nBallGrid==0)*a_Num2;
%|% find the self value
%|% center distance is lower than the radius+dSide
%|xFilter=abs(B2XT(nBallGrid)-B1X)<B1RX+dSide+B2RXT(nBallGrid);
%|yFilter=abs(B2YT(nBallGrid)-B1Y)<B1RY+dSide+B2RYT(nBallGrid);
%|zFilter=abs(B2ZT(nBallGrid)-B1Z)<B1RZ+dSide+B2RZT(nBallGrid);
%|xyzFilter=xFilter&yFilter&zFilter;
%|nBallGrid=nBallGrid.*xyzFilter+(~xyzFilter)*a_Num2;
%|% clear xyzFilter xFilter yFilter zFilter;
%|nBallGrid=sort(nBallGrid,2);
%|% sort and delete the maximum values
%|firstMax=find(sum(nBallGrid,1)==a_Num2*m_Num1,1);
%|if isempty(firstMax)
%|    nBallNew=nBallGrid;
%|else
%|    nBallNew=nBallGrid(:,1:(firstMax-1));
%|end
%|out1=nBallNew;
%|@action getTriangleBoundingBox
%|nIn=numel(args);
%|if nIn>=1
%|    TriX=args{1};
%|end
%|if nIn>=2
%|    TriY=args{2};
%|end
%|if nIn>=3
%|    TriZ=args{3};
%|end
%|X1=min(TriX,[],2);
%|X2=max(TriX,[],2);
%|Y1=min(TriY,[],2);
%|Y2=max(TriY,[],2);
%|Z1=min(TriZ,[],2);
%|Z2=max(TriZ,[],2);
%|B.Xc=(X1+X2)/2;
%|B.Yc=(Y1+Y2)/2;
%|B.Zc=(Z1+Z2)/2;
%|B.RX=(X2-X1)/2;
%|B.RY=(Y2-Y1)/2;
%|B.RZ=(Z2-Z1)/2;
%|out1=B;
%|@action tri2Line
%|nIn=numel(args);
%|if nIn>=1
%|    TriP=args{1};
%|end
%|% 用整数端点对去重，避免 a*b+a/b 浮点键碰撞；保留首次出现的边编号。
%|wasGPU=isa(TriP,'gpuArray');
%|if wasGPU
%|    TriP=gather(TriP);
%|end
%|if isempty(TriP)
%|    LineP2=zeros(0,2,'like',TriP);
%|    TriL3=zeros(0,3);
%|else
%|    assert(size(TriP,2)==3&&all(isfinite(TriP),'all')&&all(TriP>0,'all')&&                      all(TriP==floor(TriP),'all'),'trifs:InvalidTopology','三角形顶点编号必须为正整数。');
%|    edges=reshape(TriP(:,[1,2,2,3,3,1])',2,[])';
%|    edges=sort(edges,2);
%|    [~,first,group]=unique(edges,'rows','first');
%|    [first,permutation]=sort(first);
%|    number=zeros(numel(first),1);
%|    number(permutation)=1:numel(first);
%|    LineP2=edges(first,:);
%|    TriL3=reshape(number(group),3,[])';
%|end
%|if wasGPU
%|    LineP2=gpuArray(LineP2);
%|    TriL3=gpuArray(TriL3);
%|end
%|out1=LineP2;
%|out2=TriL3;
%|@action equivalentNormalStiffness
%|nIn=numel(args);
%|if nIn>=1
%|    k1=args{1};
%|end
%|if nIn>=2
%|    k2=args{2};
%|end
%|% 两侧法向弹簧的串联等效刚度。
%|% 接触弹簧串联；两个零刚度哨兵/非作用单元不得产生0/0。
%|assert(gather(all(isfinite(k1)&k1>=0,'all'))&&gather(all(isfinite(k2)&k2>=0,'all')),                  'trifs:InvalidStiffness','法向刚度必须为有限非负数。');
%|denominator=k1+k2;
%|denominator(denominator==0)=1;
%|stiffness=k1.*k2./denominator;
%|out1=stiffness;
%|@action buildTriangleBVH
%|nIn=numel(args);
%|if nIn>=1
%|    lo=args{1};
%|end
%|if nIn>=2
%|    hi=args{2};
%|end
%|onGPU=isa(lo,'gpuArray')||isa(hi,'gpuArray');
%|lo=gather(lo);
%|hi=gather(hi);
%|t=size(lo,1);
%|total=2*t-1;
%|centers=(lo+hi)/2;
%|tree=struct('lo',zeros(total,3),'hi',zeros(total,3),'left',zeros(total,1,'uint32'),                  'right',zeros(total,1,'uint32'),'face',zeros(total,1,'uint32'),'faceNode',zeros(t,1,'uint32'),'levels',{{}});
%|jobs={(1:t)'};
%|nodes=1;
%|depths=1;
%|nextNode=1;
%|while ~isempty(nodes)
%|    node=nodes(end);
%|    nodes(end)=[];
%|    depth=depths(end);
%|    depths(end)=[];
%|    faceIds=jobs{end};
%|    jobs(end)=[];
%|    tree.lo(node,:)=min(lo(faceIds,:),[],1);
%|    tree.hi(node,:)=max(hi(faceIds,:),[],1);
%|    if numel(faceIds)==1
%|        tree.face(node)=faceIds;
%|        tree.faceNode(faceIds)=node;
%|    else
%|        if numel(tree.levels)<depth
%|            tree.levels{depth}=[];
%|        end
%|        tree.levels{depth}(end+1)=node;
%|        [~,axis]=max(max(centers(faceIds,:),[],1)-min(centers(faceIds,:),[],1));
%|        [~,order]=sort(centers(faceIds,axis));
%|        middle=floor(numel(faceIds)/2);
%|        left=nextNode+1;
%|        right=nextNode+2;
%|        nextNode=nextNode+2;
%|        tree.left(node)=left;
%|        tree.right(node)=right;
%|        nodes=[nodes,right,left];
%|        depths=[depths,depth+1,depth+1];
%|        jobs=[jobs,{faceIds(order(middle+1:end)),faceIds(order(1:middle))}];
%|    end
%|end
%|tree=f.run('fun/RoadTrainingDRCase.m','treeDevice',{tree,onGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|out1=tree;
%|@action refitTriangleBVH
%|nIn=numel(args);
%|if nIn>=1
%|    tree=args{1};
%|end
%|if nIn>=2
%|    lo=args{2};
%|end
%|if nIn>=3
%|    hi=args{3};
%|end
%|% 道路案例接触分支；接口说明见本函数正文。
%|onGPU=isa(lo,'gpuArray');
%|tree=f.run('fun/RoadTrainingDRCase.m','treeDevice',{tree,onGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|tree.lo(tree.faceNode,:)=lo;
%|tree.hi(tree.faceNode,:)=hi;
%|for depth=numel(tree.levels):-1:1
%|    nodes=tree.levels{depth};
%|    left=tree.left(nodes);
%|    right=tree.right(nodes);
%|    tree.lo(nodes,:)=min(tree.lo(left,:),tree.lo(right,:));
%|    tree.hi(nodes,:)=max(tree.hi(left,:),tree.hi(right,:));
%|end
%|out1=tree;
%|@action queryTriangleBVH
%|nIn=numel(args);
%|if nIn>=1
%|    tree=args{1};
%|end
%|if nIn>=2
%|    xyz=args{2};
%|end
%|if nIn>=3
%|    pad=args{3};
%|end
%|if nIn>=4
%|    maxPairs=args{4};
%|end
%|if nIn>=5
%|    maxFrontier=args{5};
%|end
%|% 用颗粒位置和半径查询局部候选面。
%|onGPU=isa(xyz,'gpuArray');
%|tree=f.run('fun/RoadTrainingDRCase.m','treeDevice',{tree,onGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|particle=f.run('fun/RoadTrainingDRCase.m','computeArray',{uint32((1:size(xyz,1))'),onGPU});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|node=ones(size(particle),'like',particle);
%|rows=zeros(0,1,'like',particle);
%|faces=rows;
%|overflow=false;
%|peak=0;
%|while ~isempty(node)
%|    peak=max(peak,numel(node));
%|    if numel(node)>maxFrontier
%|        overflow=true;
%|        break;
%|    end
%|    p=double(particle);
%|    q=double(node);
%|    overlap=all(xyz(p,:)+pad(p)>=tree.lo(q,:)&xyz(p,:)-pad(p)<=tree.hi(q,:),2);
%|    particle=particle(overlap);
%|    node=node(overlap);
%|    q=double(node);
%|    leaf=tree.face(q)>0;
%|    rows=[rows;particle(leaf)];
%|    faces=[faces;tree.face(q(leaf))];
%|    %#ok<AGROW>
%|    if numel(rows)>maxPairs
%|        overflow=true;
%|        break;
%|    end
%|    p=particle(~leaf);
%|    q=q(~leaf);
%|    particle=[p;p];
%|    node=[tree.left(q);tree.right(q)];
%|end
%|out1=rows;
%|out2=faces;
%|out3=overflow;
%|out4=peak;
%|@action prepareTriangleBlock
%|nIn=numel(args);
%|if nIn>=1
%|    w=args{1};
%|end
%|% 构造局部接触计算所需的候选索引。
%|% set nKNe
%|nRow=ones(1,size(w.nTri,2),'like',w.mo.aX);
%|% a row whose width is the same as nBall
%|nIKn=(w.mo.aKN(w.cId))*nRow;
%|% stiffness of central balls, matrix
%|% I represents central ball, J represents nearby triangles
%|nJKn=w.aTriKN(w.nTri);
%|% stiffness maxtrix
%|if (sum(size(nJKn)==size(w.nTri))~=2)
%|    nJKn=nJKn';
%|end
%|w.nKNe=f.run('fun/RoadTrainingDRCase.m','equivalentNormalStiffness',{nIKn,nJKn});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|% set nLine
%|w.nTriL_AB=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriL3(:,1)});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nTriL_BC=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriL3(:,2)});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nTriL_AC=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriL3(:,3)});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nTriL1=f.run('fun/RoadTrainingDRCase.m','uniqueMatrix',{[w.nTriL_AB,w.nTriL_BC,w.nTriL_AC],w.aLineNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|cX=w.mo.aX(w.cId);
%|cY=w.mo.aY(w.cId);
%|cZ=w.mo.aZ(w.cId);
%|cR=w.mo.aR(w.cId);
%|aLineX=w.aPointX(w.aLineP2);
%|aLineY=w.aPointY(w.aLineP2);
%|aLineZ=w.aPointZ(w.aLineP2);
%|lB=f.run('fun/RoadTrainingDRCase.m','getTriangleBoundingBox',{aLineX,aLineY,aLineZ});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nLineOrigin=f.run('fun/RoadTrainingDRCase.m','getNBoundingBox2',{nTriL1,cX,cY,cZ,cR,cR,cR,lB.Xc,lB.Yc,lB.Zc,lB.RX,lB.RY,lB.RZ,w.mo.dSide,3*isa(w.mo.aX,'gpuArray')});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|% set points nearby
%|nTriFilter=w.nTri~=w.aTriNum;
%|nTriP_add=~nTriFilter*w.aPointNum;
%|aTriP_A=w.aTriP3(:,1);
%|aTriP_B=w.aTriP3(:,2);
%|aTriP_C=w.aTriP3(:,3);
%|nTriP_A0=aTriP_A(w.nTri);
%|nTriP_B0=aTriP_B(w.nTri);
%|nTriP_C0=aTriP_C(w.nTri);
%|if (sum(size(nTriP_A0)==size(w.nTri))~=2)
%|    nTriP_A0=nTriP_A0';
%|    nTriP_B0=nTriP_B0';
%|    nTriP_C0=nTriP_C0';
%|end
%|w.nTriP_A=nTriP_A0.*nTriFilter+nTriP_add;
%|w.nTriP_B=nTriP_B0.*nTriFilter+nTriP_add;
%|w.nTriP_C=nTriP_C0.*nTriFilter+nTriP_add;
%|nTriP0=[w.nTriP_A,w.nTriP_B,w.nTriP_C];
%|w.nTriP=f.run('fun/RoadTrainingDRCase.m','uniqueMatrix',{nTriP0,w.aPointNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nTriP1=w.nTriP;
%|% clear nearby points
%|[nPointNew,cPointId0]=f.run('fun/RoadTrainingDRCase.m','getNPoint',{nTriP1,w.mo.aX,w.mo.aY,w.mo.aZ,w.mo.aR,w.cId,w.aPointX,w.aPointY,w.aPointZ,w.mo.dSide});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.cPointId=cPointId0;
%|w.nPoint=nPointNew;
%|% set nPointKNe
%|if ~isempty(w.cPointId)
%|    nRow=ones(1,size(w.nPoint,2),'like',w.mo.aX);
%|    % a row whose width is the same as nBall
%|    nPointIKn=(w.mo.aKN(w.cId(w.cPointId)))*nRow;
%|    % stiffness of central balls, matrix
%|    % I represents central ball, J represents nearby triangles
%|    nPointJKn=w.aPointKN(w.nPoint);
%|    % stiffness maxtrix
%|    nPointJKn=reshape(nPointJKn,size(w.nPoint));
%|    w.nPointKNe=f.run('fun/RoadTrainingDRCase.m','equivalentNormalStiffness',{nPointIKn,nPointJKn});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|else
%|    w.nPointKNe=[];
%|end
%|out1=w;
%|@action triangleForceBlock
%|nIn=numel(args);
%|if nIn>=1
%|    w=args{1};
%|end
%|% 道路案例接触分支；接口说明见本函数正文。
%|if isa(w.mo.aX,'gpuArray')||(isfield(w,'collectContacts')&&w.collectContacts)
%|    w=f.run('fun/RoadTrainingDRCase.m','triangleForceBlockGPU',{w});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=w;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|assert(w.isShear==0,'trifs:ShearNotValidated','切向历史接触尚未验收。');
%|w.mTriFX=zeros(w.mo.mNum,1,'like',w.mo.aX);
%|w.mTriFY=w.mTriFX;
%|w.mTriFZ=w.mTriFX;
%|% if not connected
%|if isempty(w.cId)|isempty(w.nTri)
%|    out1=w;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|[cX,cY,cZ,cR]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.cId,w.mo.aX,w.mo.aY,w.mo.aZ,w.mo.aR});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nNum=size(w.nTri,2);
%|nTriRow=ones(1,nNum,'like',w.mo.aX);
%|nPX=cX*nTriRow;
%|nPY=cY*nTriRow;
%|nPZ=cZ*nTriRow;
%|nPR=cR*nTriRow;
%|% 1 normal vector of triangle recorded in aTriNX, Y, Z
%|% 2 deal with three points in one line
%|% 3 find the projection point of ball on triangle plane
%|% ----@@@@@the code parameters are based on the document triangle.doc
%|% get XYZ of triangle point ABC
%|[nAX,nAY,nAZ,nBX,nBY,nBZ,nCX,nCY,nCZ]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriPX3(:,1),w.aTriPY3(:,1),w.aTriPZ3(:,1),w.aTriPX3(:,2),w.aTriPY3(:,2),w.aTriPZ3(:,2),w.aTriPX3(:,3),w.aTriPY3(:,3),w.aTriPZ3(:,3)});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|[nearAB,nearAC,nearBC,nearA,nearB,nearC]=f.run('fun/RoadTrainingDRCase.m','triangleNearestFeatures',{nPX,nPY,nPZ,nAX,nAY,nAZ,nBX,nBY,nBZ,nCX,nCY,nCZ});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|[nTriNX,nTriNY,nTriNZ]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriNX,w.aTriNY,w.aTriNZ});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|nAPX=nPX-nAX;
%|nAPY=nPY-nAY;
%|nAPZ=nPZ-nAZ;
%|% vector AP
%|nd=nAPX.*nTriNX+nAPY.*nTriNY+nAPZ.*nTriNZ;
%|% distance to the plane
%|nQX=nPX-nd.*nTriNX;
%|% Q is the projection on the triangle plane
%|nQY=nPY-nd.*nTriNY;
%|nQZ=nPZ-nd.*nTriNZ;
%|clear nAPX nPX nAPY nPY nAPZ nPZ
%|% 4 whether the projection point within the triangle
%|nABX=nBX-nAX;
%|nABY=nBY-nAY;
%|nABZ=nBZ-nAZ;
%|nACX=nCX-nAX;
%|nACY=nCY-nAY;
%|nACZ=nCZ-nAZ;
%|nAQX=nQX-nAX;
%|nAQY=nQY-nAY;
%|nAQZ=nQZ-nAZ;
%|clear nBX nAX nBY nAY nBZ nAZ nCX nCY nCZ nQX nQY nQZ
%|nACAC=nACX.*nACX+nACY.*nACY+nACZ.*nACZ;
%|nABAB=nABX.*nABX+nABY.*nABY+nABZ.*nABZ;
%|nABAC=nABX.*nACX+nABY.*nACY+nABZ.*nACZ;
%|nABAQ=nABX.*nAQX+nABY.*nAQY+nABZ.*nAQZ;
%|nACAQ=nACX.*nAQX+nACY.*nAQY+nACZ.*nAQZ;
%|clear nACX nACY nACZ nABX nABY nABZ nAQX nAQY nAQZ
%|denom=nABAB.*nACAC-nABAC.*nABAC;
%|u=(nACAC.*nABAQ-nABAC.*nACAQ)./denom;
%|v=(nABAB.*nACAQ-nABAC.*nABAQ)./denom;
%|qInFilter=(u>0&v>0&u+v<1);
%|% projection within the triangle,
%|clear u v denom nACAC nABAC nABAC
%|% if projection within triangle, no interation between ball and
%|% three sides
%|% ----5.1 calculate the distance from ball to triangle
%|nP2Plane=abs(nd);
%|% ------------- calculation of facet to ball
%|nP2PlaneXn=nP2Plane-nPR;
%|cFilterTri=qInFilter&(nP2PlaneXn<0);
%|% compressive filter
%|nFN0=w.nKNe.*nP2PlaneXn;
%|clear nP2Plane nP2PlaneXn nPR
%|nFN=nFN0.*cFilterTri.*sign(-nd);
%|w.nTriFnX=nFN.*nTriNX;
%|w.nTriFnY=nFN.*nTriNY;
%|w.nTriFnZ=nFN.*nTriNZ;
%|clear nFN0 cFilterTri nd nTriNX nTriNY nTriNZ
%|w.mTriFX(w.cId)=w.mTriFX(w.cId)+sum(w.nTriFnX,2);
%|w.mTriFY(w.cId)=w.mTriFY(w.cId)+sum(w.nTriFnY,2);
%|w.mTriFZ(w.cId)=w.mTriFZ(w.cId)+sum(w.nTriFnZ,2);
%|if w.isShear==1
%|    % deal with friction in near future
%|    try
%|        if ~isempty(w.nTriQX)
%|            % ndQX=nQX-w.nTriQX;
%|            % ndQY=nQY-w.nTriQY;
%|            % ndQZ=nQZ-w.nTriQZ;
%|        end
%|    catch
%|        disp('abc');
%|    end
%|    % dmX=w.mo.SET.dmX;
%|    % dmY=w.mo.SET.dmY;
%|    % dmZ=w.mo.SET.dmZ;
%|    % w.nTriQX=nQX;
%|    % w.nTriQY=nQY;
%|    % w.nTriQZ=nQZ;
%|    % clear nQX nQY nQZ
%|end
%|w.triTime=w.triTime+gather(sum(sum(nFN,2)~=0));
%|% ----5.2 calculate the distance from ball to lines
%|% impossible contact due to triangle
%|nNoContactLine=[w.nTriL_AB.*(qInFilter|~nearAB),w.nTriL_AC.*(qInFilter|~nearAC),w.nTriL_BC.*(qInFilter|~nearBC)];
%|% if nFN~=0
%|%     w.data=[w.data;[w.mo.totalT,nFN,nP2PlaneXn,abs(w.mo.mVZ(2)),w.mo.aZ(2)]];
%|% end
%|% if nLine Id is included in nNoContactLine, filter will be true
%|possibleLineFilter=~f.run('fun/RoadTrainingDRCase.m','markSameValue',{nNoContactLine,w.nLineOrigin,w.aLineNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nLine=f.run('fun/RoadTrainingDRCase.m','cleanNMatrix',{w.nLineOrigin,possibleLineFilter,w.aLineNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|% use filter fo clean nLine
%|clear possibleLineFilter nNoContactLine
%|if ~isempty(w.nLine)
%|    [nLinePA,nLinePB]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nLine,w.aLineP2(:,1),w.aLineP2(:,2)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    [nLineAX,nLineAY,nLineAZ]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{nLinePA,w.aPointX,w.aPointY,w.aPointZ});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    [nLineBX,nLineBY,nLineBZ]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{nLinePB,w.aPointX,w.aPointY,w.aPointZ});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    nRowLine=ones(1,size(w.nLine,2),'like',w.mo.aX);
%|    nLinePX=cX*nRowLine;
%|    nLinePY=cY*nRowLine;
%|    nLinePZ=cZ*nRowLine;
%|    nLinePR=cR*nRowLine;
%|    nLineABX=nLineBX-nLineAX;
%|    nLineABY=nLineBY-nLineAY;
%|    nLineABZ=nLineBZ-nLineAZ;
%|    % line vector
%|    nLineAPX=nLinePX-nLineAX;
%|    nLineAPY=nLinePY-nLineAY;
%|    nLineAPZ=nLinePZ-nLineAZ;
%|    % point-ball vector
%|    nLineABAP=nLineABX.*nLineAPX+nLineABY.*nLineAPY+nLineABZ.*nLineAPZ;
%|    nLineABAB=nLineABX.*nLineABX+nLineABY.*nLineABY+nLineABZ.*nLineABZ;
%|    tLineAB=nLineABAP./nLineABAB;
%|    nP_onLineABX=nLineAX+tLineAB.*nLineABX;
%|    % closest point coordinates, P_closest for AB
%|    nP_onLineABY=nLineAY+tLineAB.*nLineABY;
%|    nP_onLineABZ=nLineAZ+tLineAB.*nLineABZ;
%|    nP_LineABX=nP_onLineABX-nLinePX;
%|    % vector of ball to P_closest (projection point)
%|    nP_LineABY=nP_onLineABY-nLinePY;
%|    nP_LineABZ=nP_onLineABZ-nLinePZ;
%|    clear nLinePA nLinePB nLineAX nLineAY nLineAZ nLineBX nLineBY nLineBZ
%|    clear nLinePX nLinePY nLinePZ nLineABX nLineABY nLineABZ nLineAPX nLineAPY nLineAPZ
%|    clear nLineABAP nLineABAB nP_onLineABX nP_onLineABY nP_onLineABZ
%|    nDisP_LineAB=sqrt(nP_LineABX.*nP_LineABX+nP_LineABY.*nP_LineABY+nP_LineABZ.*nP_LineABZ);
%|    % distance between P and P_closest
%|    nIJXnLineAB=nDisP_LineAB-nLinePR;
%|    % overlap between ball and point
%|    tLineABInFilter=(tLineAB>0&tLineAB<1);
%|    % projection on the line
%|    cFilterLine=tLineABInFilter&(nIJXnLineAB<0);
%|    % compressive filter
%|    if sum(cFilterLine(:))>0
%|        nIKn=(w.mo.aKN(w.cId))*nRowLine;
%|        % stiffness of central balls, matrix
%|        % 【本例修改 M1】边接触不再使用无关的第1个土颗粒刚度。
%|        % 【M1-逐行】按边编号读取原生aLineKN，并还原为邻接矩阵的形状。
%|        nJKnLine=reshape(w.aLineKN(w.nLine),size(w.nLine));
%|        % 【M1-逐行】球与边的法向接触弹簧串联，得到等效刚度矩阵。
%|        nKNeLine=f.run('fun/RoadTrainingDRCase.m','equivalentNormalStiffness',{nIKn,nJKnLine});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        nFNLine=nKNeLine.*nIJXnLineAB.*cFilterLine;
%|        % nP_ABNX nearby point P to line AB normalized X component
%|        nP_LineABNX=nP_LineABX./nDisP_LineAB;
%|        nP_LineABNY=nP_LineABY./nDisP_LineAB;
%|        nP_LineABNZ=nP_LineABZ./nDisP_LineAB;
%|        w.nLineFnX=nFNLine.*nP_LineABNX;
%|        w.nLineFnY=nFNLine.*nP_LineABNY;
%|        w.nLineFnZ=nFNLine.*nP_LineABNZ;
%|        w.mTriFX(w.cId)=w.mTriFX(w.cId)+sum(w.nLineFnX,2);
%|        w.mTriFY(w.cId)=w.mTriFY(w.cId)+sum(w.nLineFnY,2);
%|        w.mTriFZ(w.cId)=w.mTriFZ(w.cId)+sum(w.nLineFnZ,2);
%|        w.lineTime=w.lineTime+gather(sum(sum(nFNLine,2)~=0));
%|        clear nIKn nKNeLine nFNLine nP_LineABNX nP_LineABNY nP_LineABNZ
%|    end
%|    clear nDisP_LineAB nP_LineABX nP_LineABY nP_LineABZ nIJXnLineAB nLinePR cFilterLine
%|end
%|% w.showMarkedPoint(nP_onLineABX,nP_onLineABY,nP_onLineABZ,nLinePR,nLine2~=w.aLineNum);
%|% w.show('aR');
%|% common triangle and side should be removed
%|% 6 calculate distance from ball to points
%|% impossible contact due to triangle or line contact
%|if ~isempty(w.cPointId)
%|    nNoContactPoint=[w.nTriP_A.*(qInFilter|~nearA),w.nTriP_B.*(qInFilter|~nearB),w.nTriP_C.*(qInFilter|~nearC)];
%|    if ~isempty(w.nLine)
%|        % 【本例修改 M2】点接触去重必须比较点编号，不能把线编号当作点编号。
%|        % 【M2-逐行】用原生索引工具把候选线编号转换为每条线的两个端点编号。
%|        [linePA,linePB]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nLine,w.aLineP2(:,1),w.aLineP2(:,2)});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        % 【M2-逐行】在线段内部投影的球由线接触处理，把两个端点列入点接触排除表。
%|        nNoContactPoint2=[linePA.*tLineABInFilter,linePB.*tLineABInFilter];
%|        nNoContactPoint=[nNoContactPoint,nNoContactPoint2];
%|    end
%|    nNoContactPoint=nNoContactPoint(w.cPointId,:);
%|    % nPoint Id is included in nNoContactPoint, filter will be true
%|    possiblePointFilter=~f.run('fun/RoadTrainingDRCase.m','markSameValue',{nNoContactPoint,w.nPoint,w.aPointNum});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    % if possible contact point exist
%|    if sum(possiblePointFilter(:))>0
%|        % -----------------calculate force
%|        nRowPoint=ones(1,size(w.nPoint,2),'like',w.mo.aX);
%|        cPointId2=w.cId(w.cPointId);
%|        [nPointJX,nPointJY,nPointJZ]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nPoint,w.aPointX,w.aPointY,w.aPointZ});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        nPointIJX=nPointJX-w.mo.aX(cPointId2)*nRowPoint;
%|        % the relative displacement between central- and nearby balls
%|        nPointIJY=nPointJY-w.mo.aY(cPointId2)*nRowPoint;
%|        nPointIJZ=nPointJZ-w.mo.aZ(cPointId2)*nRowPoint;
%|        nPointIJRsum=w.mo.aR(cPointId2)*nRowPoint;
%|        nPointIJdis=sqrt(nPointIJX.*nPointIJX+nPointIJY.*nPointIJY+nPointIJZ.*nPointIJZ);
%|        % distance between nearby balls and central ball
%|        % overlap along XYZ directions
%|        nPointIJXn=nPointIJdis-nPointIJRsum;
%|        % normal relative displacement
%|        nPointXnorm=nPointIJX./nPointIJdis;
%|        nPointYnorm=nPointIJY./nPointIJdis;
%|        nPointZnorm=nPointIJZ./nPointIJdis;
%|        % normalized vector, i.e. length(X,Y,Z)==1
%|        % compressive filter is contacted and distance<0
%|        cFilterPoint=possiblePointFilter&(nPointIJXn<0);
%|        % compressive filter
%|        nPointFN=w.nPointKNe.*nPointIJXn.*cFilterPoint;
%|        % force along XYZ directions
%|        nPointFnX=nPointFN.*nPointXnorm;
%|        nPointFnY=nPointFN.*nPointYnorm;
%|        nPointFnZ=nPointFN.*nPointZnorm;
%|        cPointId2=w.cId(w.cPointId);
%|        w.mTriFX(cPointId2)=w.mTriFX(cPointId2)+sum(nPointFnX,2);
%|        w.mTriFY(cPointId2)=w.mTriFY(cPointId2)+sum(nPointFnY,2);
%|        w.mTriFZ(cPointId2)=w.mTriFZ(cPointId2)+sum(nPointFnZ,2);
%|        w.pointTime=w.pointTime+gather(sum(sum(nPointFN,2)~=0));
%|    end
%|end
%|out1=w;
%|@action computeArray
%|nIn=numel(args);
%|if nIn>=1
%|    array=args{1};
%|end
%|if nIn>=2
%|    onGPU=args{2};
%|end
%|if nIn>=3
%|    precision=args{3};
%|end
%|% 在指定CPU/GPU后端统一数组类型。
%|if onGPU
%|    if ~isa(array,'gpuArray')
%|        array=gpuArray(array);
%|    end
%|elseif isa(array,'gpuArray')
%|    array=gather(array);
%|end
%|if nIn>=3
%|    if isa(array,'gpuArray')
%|        current=classUnderlying(array);
%|    else
%|        current=class(array);
%|    end
%|    if ~strcmp(current,precision)
%|        array=cast(array,precision);
%|    end
%|end
%|out1=array;
%|@action payloadBytes
%|nIn=numel(args);
%|if nIn>=1
%|    value=args{1};
%|end
%|% 估算接触缓存占用的字节数。
%|% GPU handle metadata from WHOS is not a device payload budget.
%|% Count numeric payload explicitly without downloading array values.
%|if isa(value,'gpuArray')
%|    bytes=numel(value)*f.run('fun/RoadTrainingDRCase.m','numericBytes',{classUnderlying(value)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|elseif isnumeric(value)||islogical(value)
%|    bytes=numel(value)*f.run('fun/RoadTrainingDRCase.m','numericBytes',{class(value)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|elseif isstruct(value)
%|    bytes=0;
%|    names=fieldnames(value);
%|    for i=1:numel(value)
%|        for j=1:numel(names)
%|            bytes=bytes+f.run('fun/RoadTrainingDRCase.m','payloadBytes',{value(i).(names{j})});
%|            if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        end
%|    end
%|elseif iscell(value)
%|    bytes=0;
%|    for i=1:numel(value)
%|        bytes=bytes+f.run('fun/RoadTrainingDRCase.m','payloadBytes',{value{i}});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|else
%|    info=whos('value');
%|    bytes=info.bytes;
%|end
%|out1=bytes;
%|@action numericBytes
%|nIn=numel(args);
%|if nIn>=1
%|    type=args{1};
%|end
%|% 取得数值类型的存储字节数。
%|switch type
%|case {'double','uint64','int64'}
%|    bytes=8;
%|case {'single','uint32','int32'}
%|    bytes=4;
%|case {'uint16','int16'}
%|    bytes=2;
%|otherwise
%|    bytes=1;
%|end
%|out1=bytes;
%|@action rowCounts
%|nIn=numel(args);
%|if nIn>=1
%|    rows=args{1};
%|end
%|if nIn>=2
%|    count=args{2};
%|end
%|% 统计每个颗粒的候选数量。
%|if isa(rows,'gpuArray')
%|    counts=histcounts(rows,.5:1:count+.5)';
%|else
%|    counts=accumarray(double(rows),1,[count,1]);
%|end
%|out1=counts;
%|@action treeDevice
%|nIn=numel(args);
%|if nIn>=1
%|    tree=args{1};
%|end
%|if nIn>=2
%|    onGPU=args{2};
%|end
%|% 迁移包围盒树的CPU/GPU数组。
%|if isa(tree.lo,'gpuArray')==onGPU
%|    out1=tree;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|names={'lo','hi','left','right','face','faceNode'};
%|for k=1:numel(names)
%|    tree.(names{k})=f.run('fun/RoadTrainingDRCase.m','computeArray',{tree.(names{k}),onGPU});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|for k=1:numel(tree.levels)
%|    tree.levels{k}=f.run('fun/RoadTrainingDRCase.m','computeArray',{tree.levels{k},onGPU});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|out1=tree;
%|@action markFeatureValueGPU
%|nIn=numel(args);
%|if nIn>=1
%|    A=args{1};
%|end
%|if nIn>=2
%|    B=args{2};
%|end
%|if nIn>=3
%|    sentinel=args{3};
%|end
%|% CPU/GPU候选特征去重判断。
%|if ~isa(A,'gpuArray')&&~isa(B,'gpuArray')
%|    found=f.run('fun/RoadTrainingDRCase.m','markSameValue',{A,B,sentinel});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    out1=found;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|% Internal mesh-feature IDs only: integer values in [0,sentinel].
%|% Exact double row keys avoid a GPU segmented prefix/suffix sort.
%|% Kept separate from the general NaN/Inf-capable legacy utility.
%|assert(sentinel>=1&&sentinel==floor(sentinel)&&sentinel<flintmax,                  'trifs:FeatureIndexRange','特征编号超出精确整数范围。');
%|found=gpuArray.false(size(B));
%|rows=max(1,min(floor(65536/max(size(A,2)+size(B,2),1)),floor(flintmax/(sentinel+1))));
%|for first=1:rows:size(B,1)
%|    ids=first:min(first+rows-1,size(B,1));
%|    offset=gpuArray((0:numel(ids)-1)')*(sentinel+1);
%|    keyA=double(A(ids,:))+offset;
%|    keyB=double(B(ids,:))+offset;
%|    found(ids,:)=ismember(keyB,keyA)|(B(ids,:)==sentinel);
%|end
%|found=logical(found);
%|out1=found;
%|@action triangleForceBlockGPU
%|nIn=numel(args);
%|if nIn>=1
%|    w=args{1};
%|end
%|% 面、边、点的向量化法向接触核。
%|assert(w.isShear==0,'trifs:ShearNotValidated','切向历史接触尚未验收。');
%|w.mTriFX=zeros(w.mo.mNum,1,'like',w.mo.aX);
%|w.mTriFY=w.mTriFX;
%|w.mTriFZ=w.mTriFX;
%|w.ContactRecords=zeros(0,11,'like',w.mo.aX);
%|w.triTime=zeros(1,1,'like',w.mo.aX);
%|w.lineTime=w.triTime;
%|w.pointTime=w.triTime;
%|if isempty(w.cId)||isempty(w.nTri)
%|    out1=w;
%|    error('RoadCase:ActionReturn','completed');
%|end
%|[x,y,z,r]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.cId,w.mo.aX,w.mo.aY,w.mo.aZ,w.mo.aR});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|row=ones(1,size(w.nTri,2),'like',x);
%|px=x*row;
%|py=y*row;
%|pz=z*row;
%|pr=r*row;
%|[ax,ay,az,bx,by,bz,cx,cy,cz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriPX3(:,1),w.aTriPY3(:,1),w.aTriPZ3(:,1),                  w.aTriPX3(:,2),w.aTriPY3(:,2),w.aTriPZ3(:,2),w.aTriPX3(:,3),w.aTriPY3(:,3),w.aTriPZ3(:,3)});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|[nx,ny,nz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nTri,w.aTriNX,w.aTriNY,w.aTriNZ});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|solid=isfield(w,'oneSidedBoundary')&&w.oneSidedBoundary;
%|[fx,fy,fz,inside,fn]=f.run('fun/RoadTrainingDRCase.m','triGPUFace',{px,py,pz,pr,ax,ay,az,bx,by,bz,cx,cy,cz,nx,ny,nz,w.nKNe,solid});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nTriFnX=fx;
%|w.nTriFnY=fy;
%|w.nTriFnZ=fz;
%|if isfield(w,'collectContacts')&&w.collectContacts
%|    w.ContactRecords=f.run('fun/RoadTrainingDRCase.m','contactRecords',{w.cId,w.nTri,px,py,pz,pr,fx,fy,fz,w.nKNe});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|end
%|w.mTriFX(w.cId)=sum(fx,2);
%|w.mTriFY(w.cId)=sum(fy,2);
%|w.mTriFZ(w.cId)=sum(fz,2);
%|w.triTime=sum(sum(fn,2)~=0);
%|[nearAB,nearAC,nearBC,nearA,nearB,nearC]=f.run('fun/RoadTrainingDRCase.m','triangleNearestFeatures',{px,py,pz,ax,ay,az,bx,by,bz,cx,cy,cz});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|noLine=[w.nTriL_AB.*(inside|~nearAB),w.nTriL_AC.*(inside|~nearAC),w.nTriL_BC.*(inside|~nearBC)];
%|keep=~f.run('fun/RoadTrainingDRCase.m','markFeatureValueGPU',{noLine,w.nLineOrigin,w.aLineNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|w.nLine=f.run('fun/RoadTrainingDRCase.m','cleanNMatrix',{w.nLineOrigin,keep,w.aLineNum});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|if ~isempty(w.nLine)
%|    [pa,pb]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nLine,w.aLineP2(:,1),w.aLineP2(:,2)});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    [ax,ay,az]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{pa,w.aPointX,w.aPointY,w.aPointZ});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    [bx,by,bz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{pb,w.aPointX,w.aPointY,w.aPointZ});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    row=ones(1,size(w.nLine,2),'like',x);
%|    px=x*row;
%|    py=y*row;
%|    pz=z*row;
%|    pr=r*row;
%|    ki=w.mo.aKN(w.cId)*row;
%|    kj=reshape(w.aLineKN(w.nLine),size(w.nLine));
%|    [fx,fy,fz,inSegment,fn]=f.run('fun/RoadTrainingDRCase.m','triGPUEdge',{px,py,pz,pr,ax,ay,az,bx,by,bz,ki,kj});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    if solid
%|        abx=bx-ax;
%|        aby=by-ay;
%|        abz=bz-az;
%|        t=(abx.*(px-ax)+aby.*(py-ay)+abz.*(pz-az))./(abx.^2+aby.^2+abz.^2);
%|        [nx,ny,nz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nLine,w.aLineNX,w.aLineNY,w.aLineNZ});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        [fx,fy,fz,fn]=f.run('fun/RoadTrainingDRCase.m','solidFeatureForce',{px,py,pz,pr,ax+t.*abx,ay+t.*aby,az+t.*abz,                          f.run('fun/RoadTrainingDRCase.m','equivalentNormalStiffness',{ki,kj}),nx,ny,nz,inSegment});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|    w.nLineFnX=fx;
%|    w.nLineFnY=fy;
%|    w.nLineFnZ=fz;
%|    if isfield(w,'collectContacts')&&w.collectContacts
%|        records=f.run('fun/RoadTrainingDRCase.m','contactRecords',{w.cId,w.nLine+w.aTriNum,px,py,pz,pr,fx,fy,fz,f.run('fun/RoadTrainingDRCase.m','equivalentNormalStiffness',{ki,kj})});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        w.ContactRecords=[w.ContactRecords;records];
%|    end
%|    w.mTriFX(w.cId)=w.mTriFX(w.cId)+sum(fx,2);
%|    w.mTriFY(w.cId)=w.mTriFY(w.cId)+sum(fy,2);
%|    w.mTriFZ(w.cId)=w.mTriFZ(w.cId)+sum(fz,2);
%|    w.lineTime=sum(sum(fn,2)~=0);
%|end
%|if ~isempty(w.cPointId)
%|    noPoint=[w.nTriP_A.*(inside|~nearA),w.nTriP_B.*(inside|~nearB),w.nTriP_C.*(inside|~nearC)];
%|    if ~isempty(w.nLine)
%|        noPoint=[noPoint,pa.*inSegment,pb.*inSegment];
%|    end
%|    possible=~f.run('fun/RoadTrainingDRCase.m','markFeatureValueGPU',{noPoint(w.cPointId,:),w.nPoint,w.aPointNum});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    ids=w.cId(w.cPointId);
%|    row=ones(1,size(w.nPoint,2),'like',x);
%|    [qx,qy,qz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nPoint,w.aPointX,w.aPointY,w.aPointZ});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    dx=qx-w.mo.aX(ids)*row;
%|    dy=qy-w.mo.aY(ids)*row;
%|    dz=qz-w.mo.aZ(ids)*row;
%|    pr=w.mo.aR(ids)*row;
%|    [fx,fy,fz,fn]=f.run('fun/RoadTrainingDRCase.m','triGPUPoint',{dx,dy,dz,pr,w.nPointKNe,possible});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    if solid
%|        [nx,ny,nz]=f.run('fun/RoadTrainingDRCase.m','getIndexValue',{w.nPoint,w.aPointNX,w.aPointNY,w.aPointNZ});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        [fx,fy,fz,fn]=f.run('fun/RoadTrainingDRCase.m','solidFeatureForce',{w.mo.aX(ids)*row,w.mo.aY(ids)*row,w.mo.aZ(ids)*row,                          pr,qx,qy,qz,w.nPointKNe,nx,ny,nz,possible});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    end
%|    if isfield(w,'collectContacts')&&w.collectContacts
%|        records=f.run('fun/RoadTrainingDRCase.m','contactRecords',{ids,w.nPoint+w.aTriNum+w.aLineNum,w.mo.aX(ids)*row,w.mo.aY(ids)*row,w.mo.aZ(ids)*row,pr,fx,fy,fz,w.nPointKNe});
%|        if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|        w.ContactRecords=[w.ContactRecords;records];
%|    end
%|    w.mTriFX(ids)=w.mTriFX(ids)+sum(fx,2);
%|    w.mTriFY(ids)=w.mTriFY(ids)+sum(fy,2);
%|    w.mTriFZ(ids)=w.mTriFZ(ids)+sum(fz,2);
%|    w.pointTime=sum(sum(fn,2)~=0);
%|end
%|out1=w;
%|@action contactRecords
%|nIn=numel(args);
%|if nIn>=1
%|    ids=args{1};
%|end
%|if nIn>=2
%|    key=args{2};
%|end
%|if nIn>=3
%|    px=args{3};
%|end
%|if nIn>=4
%|    py=args{4};
%|end
%|if nIn>=5
%|    pz=args{5};
%|end
%|if nIn>=6
%|    r=args{6};
%|end
%|if nIn>=7
%|    fx=args{7};
%|end
%|if nIn>=8
%|    fy=args{8};
%|end
%|if nIn>=9
%|    fz=args{9};
%|end
%|if nIn>=10
%|    k=args{10};
%|end
%|% 收集真实接触的稀疏记录。
%|particle=ids*ones(1,size(fx,2),'like',fx);
%|fx=fx(:);
%|fy=fy(:);
%|fz=fz(:);
%|px=px(:);
%|py=py(:);
%|pz=pz(:);
%|r=r(:);
%|k=k(:);
%|key=key(:);
%|particle=particle(:);
%|normalMagnitude=sqrt(fx.^2+fy.^2+fz.^2);
%|active=normalMagnitude>0;
%|n=[fx(active),fy(active),fz(active)]./normalMagnitude(active);
%|distance=r(active)-normalMagnitude(active)./k(active);
%|q=[px(active),py(active),pz(active)]-distance.*n;
%|c=[particle(active),key(active),q,n,normalMagnitude(active),k(active),r(active)];
%|out1=c;
%|@action triangleNearestFeatures
%|nIn=numel(args);
%|if nIn>=1
%|    px=args{1};
%|end
%|if nIn>=2
%|    py=args{2};
%|end
%|if nIn>=3
%|    pz=args{3};
%|end
%|if nIn>=4
%|    ax=args{4};
%|end
%|if nIn>=5
%|    ay=args{5};
%|end
%|if nIn>=6
%|    az=args{6};
%|end
%|if nIn>=7
%|    bx=args{7};
%|end
%|if nIn>=8
%|    by=args{8};
%|end
%|if nIn>=9
%|    bz=args{9};
%|end
%|if nIn>=10
%|    cx=args{10};
%|end
%|if nIn>=11
%|    cy=args{11};
%|end
%|if nIn>=12
%|    cz=args{12};
%|end
%|% 定位每个三角片的最近边界特征。
%|% Only the closest boundary feature of each triangle is eligible.
%|% Shared edges/vertices must remain eligible for every incident
%|% candidate triangle. This removes spurious internal mesh edges
%|% and the force jump when a projection crosses an unrelated edge.
%|abx=bx-ax;
%|aby=by-ay;
%|abz=bz-az;
%|acx=cx-ax;
%|acy=cy-ay;
%|acz=cz-az;
%|bcx=cx-bx;
%|bcy=cy-by;
%|bcz=cz-bz;
%|tab=((px-ax).*abx+(py-ay).*aby+(pz-az).*abz)./(abx.^2+aby.^2+abz.^2);
%|tac=((px-ax).*acx+(py-ay).*acy+(pz-az).*acz)./(acx.^2+acy.^2+acz.^2);
%|tbc=((px-bx).*bcx+(py-by).*bcy+(pz-bz).*bcz)./(bcx.^2+bcy.^2+bcz.^2);
%|u=max(0,min(1,tab));
%|dab=(px-ax-u.*abx).^2+(py-ay-u.*aby).^2+(pz-az-u.*abz).^2;
%|u=max(0,min(1,tac));
%|dac=(px-ax-u.*acx).^2+(py-ay-u.*acy).^2+(pz-az-u.*acz).^2;
%|u=max(0,min(1,tbc));
%|dbc=(px-bx-u.*bcx).^2+(py-by-u.*bcy).^2+(pz-bz-u.*bcz).^2;
%|closest=min(dab,min(dac,dbc));
%|if isa(px,'gpuArray')
%|    precision=classUnderlying(px);
%|else
%|    precision=class(px);
%|end
%|tolerance=32*eps(precision).*max(closest,abx.^2+aby.^2+abz.^2+acx.^2+acy.^2+acz.^2);
%|ab=dab<=closest+tolerance;
%|ac=dac<=closest+tolerance;
%|bc=dbc<=closest+tolerance;
%|nearAB=ab&tab>0&tab<1;
%|nearAC=ac&tac>0&tac<1;
%|nearBC=bc&tbc>0&tbc<1;
%|nearA=(ab&tab<=0)|(ac&tac<=0);
%|nearB=(ab&tab>=1)|(bc&tbc<=0);
%|nearC=(ac&tac>=1)|(bc&tbc>=1);
%|out1=nearAB;
%|out2=nearAC;
%|out3=nearBC;
%|out4=nearA;
%|out5=nearB;
%|out6=nearC;
%|@action triGPUFace
%|nIn=numel(args);
%|if nIn>=1
%|    px=args{1};
%|end
%|if nIn>=2
%|    py=args{2};
%|end
%|if nIn>=3
%|    pz=args{3};
%|end
%|if nIn>=4
%|    r=args{4};
%|end
%|if nIn>=5
%|    ax=args{5};
%|end
%|if nIn>=6
%|    ay=args{6};
%|end
%|if nIn>=7
%|    az=args{7};
%|end
%|if nIn>=8
%|    bx=args{8};
%|end
%|if nIn>=9
%|    by=args{9};
%|end
%|if nIn>=10
%|    bz=args{10};
%|end
%|if nIn>=11
%|    cx=args{11};
%|end
%|if nIn>=12
%|    cy=args{12};
%|end
%|if nIn>=13
%|    cz=args{13};
%|end
%|if nIn>=14
%|    nx=args{14};
%|end
%|if nIn>=15
%|    ny=args{15};
%|end
%|if nIn>=16
%|    nz=args{16};
%|end
%|if nIn>=17
%|    k=args{17};
%|end
%|if nIn>=18
%|    oneSided=args{18};
%|end
%|% 三角面接触力，支持单侧实体边界。
%|if nIn<18
%|    oneSided=false;
%|end
%|abx=bx-ax;
%|aby=by-ay;
%|abz=bz-az;
%|acx=cx-ax;
%|acy=cy-ay;
%|acz=cz-az;
%|nd=(px-ax).*nx+(py-ay).*ny+(pz-az).*nz;
%|aqx=px-nd.*nx-ax;
%|aqy=py-nd.*ny-ay;
%|aqz=pz-nd.*nz-az;
%|aa=abx.^2+aby.^2+abz.^2;
%|cc=acx.^2+acy.^2+acz.^2;
%|ac=abx.*acx+aby.*acy+abz.*acz;
%|ap=abx.*aqx+aby.*aqy+abz.*aqz;
%|cp=acx.*aqx+acy.*aqy+acz.*aqz;
%|denominator=aa.*cc-ac.^2;
%|u=(cc.*ap-ac.*cp)./denominator;
%|v=(aa.*cp-ac.*ap)./denominator;
%|inside=u>0 & v>0 & u+v<1;
%|fn=zeros(size(px),'like',px);
%|active=inside & abs(nd)<r;
%|if oneSided
%|    fn(active)=k(active).*(r(active)-nd(active));
%|else
%|    fn(active)=k(active).*(abs(nd(active))-r(active)).*sign(-nd(active));
%|end
%|fx=fn.*nx;
%|fy=fn.*ny;
%|fz=fn.*nz;
%|out1=fx;
%|out2=fy;
%|out3=fz;
%|out4=inside;
%|out5=fn;
%|@action solidFeatureForce
%|nIn=numel(args);
%|if nIn>=1
%|    px=args{1};
%|end
%|if nIn>=2
%|    py=args{2};
%|end
%|if nIn>=3
%|    pz=args{3};
%|end
%|if nIn>=4
%|    r=args{4};
%|end
%|if nIn>=5
%|    qx=args{5};
%|end
%|if nIn>=6
%|    qy=args{6};
%|end
%|if nIn>=7
%|    qz=args{7};
%|end
%|if nIn>=8
%|    k=args{8};
%|end
%|if nIn>=9
%|    nx=args{9};
%|end
%|if nIn>=10
%|    ny=args{10};
%|end
%|if nIn>=11
%|    nz=args{11};
%|end
%|if nIn>=12
%|    possible=args{12};
%|end
%|% 单侧边、点接触力；越面时保持恢复力朝向。
%|dx=px-qx;
%|dy=py-qy;
%|dz=pz-qz;
%|distance=sqrt(dx.^2+dy.^2+dz.^2);
%|side=sign(dx.*nx+dy.*ny+dz.*nz);
%|side(side==0)=1;
%|normalLength=sqrt(nx.^2+ny.^2+nz.^2);
%|active=possible & distance<r & k>0 & normalLength>0;
%|fn=zeros(size(px),'like',px);
%|fn(active)=k(active).*(r(active)-side(active).*distance(active));
%|safe=max(distance,eps(ones(1,'like',distance)));
%|ux=side.*dx./safe;
%|uy=side.*dy./safe;
%|uz=side.*dz./safe;
%|zero=distance==0;
%|ux(zero)=nx(zero)./normalLength(zero);
%|uy(zero)=ny(zero)./normalLength(zero);
%|uz(zero)=nz(zero)./normalLength(zero);
%|fx=fn.*ux;
%|fy=fn.*uy;
%|fz=fn.*uz;
%|fx(~active)=0;
%|fy(~active)=0;
%|fz(~active)=0;
%|out1=fx;
%|out2=fy;
%|out3=fz;
%|out4=fn;
%|@action triGPUEdge
%|nIn=numel(args);
%|if nIn>=1
%|    px=args{1};
%|end
%|if nIn>=2
%|    py=args{2};
%|end
%|if nIn>=3
%|    pz=args{3};
%|end
%|if nIn>=4
%|    r=args{4};
%|end
%|if nIn>=5
%|    ax=args{5};
%|end
%|if nIn>=6
%|    ay=args{6};
%|end
%|if nIn>=7
%|    az=args{7};
%|end
%|if nIn>=8
%|    bx=args{8};
%|end
%|if nIn>=9
%|    by=args{9};
%|end
%|if nIn>=10
%|    bz=args{10};
%|end
%|if nIn>=11
%|    k1=args{11};
%|end
%|if nIn>=12
%|    k2=args{12};
%|end
%|% 线段接触力。
%|abx=bx-ax;
%|aby=by-ay;
%|abz=bz-az;
%|denominator=abx.^2+aby.^2+abz.^2;
%|t=(abx.*(px-ax)+aby.*(py-ay)+abz.*(pz-az))./denominator;
%|inside=t>0 & t<1;
%|dx=ax+t.*abx-px;
%|dy=ay+t.*aby-py;
%|dz=az+t.*abz-pz;
%|distance=sqrt(dx.^2+dy.^2+dz.^2);
%|fx=zeros(size(px),'like',px);
%|fy=fx;
%|fz=fx;
%|fn=fx;
%|active=inside & distance<r & k1>0 & k2>0;
%|fn(active)=(k1(active).*k2(active)./(k1(active)+k2(active))).*(distance(active)-r(active));
%|fx(active)=fn(active).*dx(active)./distance(active);
%|fy(active)=fn(active).*dy(active)./distance(active);
%|fz(active)=fn(active).*dz(active)./distance(active);
%|out1=fx;
%|out2=fy;
%|out3=fz;
%|out4=inside;
%|out5=fn;
%|@action triGPUPoint
%|nIn=numel(args);
%|if nIn>=1
%|    dx=args{1};
%|end
%|if nIn>=2
%|    dy=args{2};
%|end
%|if nIn>=3
%|    dz=args{3};
%|end
%|if nIn>=4
%|    r=args{4};
%|end
%|if nIn>=5
%|    k=args{5};
%|end
%|if nIn>=6
%|    possible=args{6};
%|end
%|% 顶点接触力。
%|distance=sqrt(dx.^2+dy.^2+dz.^2);
%|fx=zeros(size(dx),'like',dx);
%|fy=fx;
%|fz=fx;
%|fn=fx;
%|active=possible & distance<r & k>0;
%|fn(active)=k(active).*(distance(active)-r(active));
%|fx(active)=fn(active).*dx(active)./distance(active);
%|fy(active)=fn(active).*dy(active)./distance(active);
%|fz(active)=fn(active).*dz(active)./distance(active);
%|out1=fx;
%|out2=fy;
%|out3=fz;
%|out4=fn;
%|@action createWheel
%|nIn=numel(args);
%|if nIn>=1
%|    d=args{1};
%|end
%|obj=triangle;
%|obj.SET=struct;
%|obj.TAG=struct;
%|obj.SET.name=[];
%|obj.SET.Id=[];
%|obj.SET.data=[];
%|obj.SET.GROUP=[];
%|obj.SET.isShear=0;
%|obj.SET.FrictionMu=0.5;
%|obj.SET.FrictionKtRatio=0.5;
%|obj.SET.FrictionDamping=0;
%|obj.SET.FrictionHistory=[];
%|obj.SET.FrictionTrial=[];
%|obj.SET.FrictionActive=false;
%|obj.SET.FrictionDT=0;
%|obj.SET.BodyStartOrigin=[0 0 0];
%|obj.SET.BodyOrigin=[0 0 0];
%|obj.SET.BodyVelocity=[0 0 0];
%|obj.SET.BodyOmega=[0 0 0];
%|obj.SET.ContactWrench=struct;
%|obj.SET.NativeLoadTarget=0;
%|obj.SET.NativeLoadStiffness=NaN;
%|obj.SET.NativeLoadZRange=[-inf inf];
%|obj.SET.NativeForceTime=NaN;
%|obj.SET.NativeCallbackActive=false;
%|obj.SET.NativeCallbackCount=0;
%|obj.SET.OneSidedBoundary=false;
%|obj.SET.SolidNormalSign=1;
%|obj.SET.NativeDisplacement=[];
%|obj.SET.NativeVerticalMass=0;
%|obj.SET.VerticalVelocity=0;
%|obj.SET.VerticalAcceleration=0;
%|obj.SET.VerticalTrialAcceleration=0;
%|obj.SET.MergeSmoothContacts=false;
%|obj.SET.SmoothPatchAngle=30;
%|obj.SET.aTriNum=1;
%|obj.SET.aTriMatId=[];
%|obj.SET.aTriKN=[];
%|obj.SET.aTriL3=[];
%|obj.SET.aTriP3=[];
%|obj.SET.aTriPX3=[];
%|obj.SET.aTriPY3=[];
%|obj.SET.aTriPZ3=[];
%|obj.SET.aTriNX=[];
%|obj.SET.aTriNY=[];
%|obj.SET.aTriNZ=[];
%|obj.SET.mTriFX=[];
%|obj.SET.mTriFY=[];
%|obj.SET.mTriFZ=[];
%|obj.SET.aLineNum=[];
%|obj.SET.aLineMatId=[];
%|obj.SET.aLineKN=[];
%|obj.SET.aLineP2=[];
%|obj.SET.aPointNum=1;
%|obj.SET.aPointMatId=[];
%|obj.SET.aPointKN=[];
%|obj.SET.aPointX=[];
%|obj.SET.aPointY=[];
%|obj.SET.aPointZ=[];
%|obj.SET.cNum=[];
%|obj.SET.cId=[];
%|obj.SET.nTri=[];
%|obj.SET.nTriQX=[];
%|obj.SET.nTriQY=[];
%|obj.SET.nTriQZ=[];
%|obj.SET.nTriFnX=[];
%|obj.SET.nTriFnY=[];
%|obj.SET.nTriFnZ=[];
%|obj.SET.nKNe=[];
%|obj.SET.nTriL_AB=[];
%|obj.SET.nTriL_BC=[];
%|obj.SET.nTriL_AC=[];
%|obj.SET.nLineOrigin=[];
%|obj.SET.nLine=[];
%|obj.SET.nLineFnX=[];
%|obj.SET.nLineFnY=[];
%|obj.SET.nLineFnZ=[];
%|obj.SET.nTriP_A=[];
%|obj.SET.nTriP_B=[];
%|obj.SET.nTriP_C=[];
%|obj.SET.nTriP=[];
%|obj.SET.cPointId=[];
%|obj.SET.nPointKNe=[];
%|obj.SET.nPoint=[];
%|obj.SET.isGPU=0;
%|obj.SET.triTime=0;
%|obj.SET.lineTime=0;
%|obj.SET.pointTime=0;
%|obj.SET.dis_PXYZ=[];
%|obj.SET.faceAlpha=1;
%|obj.SET.MaxRows=2048;
%|obj.SET.MaxPairSlots=32768;
%|obj.SET.MaxFrontierPairs=262144;
%|obj.SET.MaxCacheBytes=64*1024^2;
%|obj.SET.Stats=struct('queries',0,'cacheHits',0,'refits',0,'peakPairSlots',0,              'peakFrontierPairs',0,'cacheBytes',0,'cacheBudgetFallbacks',0,'forceBlocks',0);
%|obj.SET.Worker=[];
%|obj.SET.Tree=[];
%|obj.SET.Topology=[];
%|obj.SET.Blocks={};
%|obj.SET.ReferenceXYZ=[];
%|obj.SET.ReferenceR=[];
%|obj.SET.ReferenceMesh=[];
%|obj.SET.CacheReady=false;
%|obj.SET.CachedSkin=0;
%|obj.SET.ReferenceMaterial=[];
%|obj.SET.CachedOptions=[];
%|obj.SET.ParticleOrder=[];
%|obj.SET.DeviceModel=[];
%|obj.SET.LastBackend='';
%|obj.SET.LastPrecision='';
%|obj.SET.LastModelGPU=[];
%|obj.SET.BoundaryPointFaces=[];
%|obj.SET.BoundaryLineFaces=[];
%|obj.SET.ExecutionMode='auto';
%|obj.SET.dis_PXYZ=[0,0,0];
%|obj.SET.Stats.gpuForceCalls=0;
%|obj.SET.Stats.cpuForceCalls=0;
%|obj.SET.Stats.particleUploadBytes=0;
%|obj.SET.Stats.outputDownloadBytes=0;
%|obj.d=d;
%|obj.mo=d.mo;
%|d.TAG.roadWheel=obj;
%|d.mo.isTriangle=0;
%|out1=obj;
%|@action stepWheel
%|nIn=numel(args);
%|if nIn>=1
%|    tri=args{1};
%|end
%|if nIn>=2
%|    p=args{2};
%|end
%|mo=tri.mo;
%|assert(isempty(mo.orderOfA) || mo.orderOfA==0,'当前案例仅接入原生默认Verlet积分。');
%|assert(isempty(mo.dmXYZ) && isempty(mo.dbXYZ) && ~mo.isPore,'不允许叠加未验证的外部位移/孔压入口。');
%|assert(~mo.isTriangle && ~tri.SET.FrictionActive,'本案例轮力只施加一次，不与原生三角面重复叠加。');
%|[center,speed,omega]=f.run('fun/RoadTrainingDRCase.m','advancePose',{tri,p});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|n=gather(mo.mNum);
%|dt=gather(mo.dT);
%|oldX=mo.aX;
%|oldY=mo.aY;
%|oldZ=mo.aZ;
%|oldGX=mo.mGX;
%|oldGY=mo.mGY;
%|oldGZ=mo.mGZ;
%|dx=dt*mo.mVX+0.5*(dt*dt)*mo.mAX;
%|dy=dt*mo.mVY+0.5*(dt*dt)*mo.mAY;
%|dz=dt*mo.mVZ+0.5*(dt*dt)*mo.mAZ;
%|futureX=oldX;
%|futureY=oldY;
%|futureZ=oldZ;
%|futureX(1:n)=oldX(1:n)+dx;
%|futureY(1:n)=oldY(1:n)+dy;
%|futureZ(1:n)=oldZ(1:n)+dz;
%|startedNative=false;
%|try
%|    mo.aX=futureX;
%|    mo.aY=futureY;
%|    mo.aZ=futureZ;
%|    tri.SET.NativeDisplacement=[dx,dy,dz];
%|    [center,stiffness]=f.run('fun/RoadTrainingDRCase.m','balanceWheel',                      {tri,tri.SET.BodyOrigin,tri.SET.NativeLoadTarget,tri.SET.NativeLoadStiffness,tri.SET.NativeLoadZRange});
%|    if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|    tri.SET.NativeLoadStiffness=stiffness;
%|    mo.aX=oldX;
%|    mo.aY=oldY;
%|    mo.aZ=oldZ;
%|    mo.mGX=oldGX+tri.SET.mTriFX;
%|    mo.mGY=oldGY+tri.SET.mTriFY;
%|    mo.mGZ=oldGZ+tri.SET.mTriFZ;
%|    startedNative=true;
%|    mo.balance();
%|catch failure
%|    % 仅恢复临时受力入口；保留真实错误，绝不跳过失败积分。
%|    mo.mGX=oldGX;
%|    mo.mGY=oldGY;
%|    mo.mGZ=oldGZ;
%|    if ~startedNative
%|        mo.aX=oldX;
%|        mo.aY=oldY;
%|        mo.aZ=oldZ;
%|    end
%|    rethrow(failure);
%|end
%|mo.mGX=oldGX;
%|mo.mGY=oldGY;
%|mo.mGZ=oldGZ;
%|mismatch=gather(max([max(abs(mo.aX(1:n)-futureX(1:n))),max(abs(mo.aY(1:n)-futureY(1:n))),max(abs(mo.aZ(1:n)-futureZ(1:n)))]));
%|assert(mismatch<=1e-12,'原生实际漂移与接触求力位置不一致，停止计算。');
%|tri.SET.NativeForceTime=gather(mo.totalT);
%|tri.SET.NativeCallbackCount=tri.SET.NativeCallbackCount+1;
%|f.run('fun/RoadTrainingDRCase.m','commitFrictionStep',{tri,true});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|center=tri.SET.BodyOrigin;
%|out1=center;
%|out2=speed;
%|out3=omega;
%|@action integrate
%|d=args{1}; remaining=args{2};
%|while remaining>0
%|    batch=min(remaining,256); % 调度分块，不限制总积分步数。
%|    d.balance(batch);
%|    remaining=remaining-batch;
%|    uiData=get(0,'ApplicationData');
%|    if isfield(uiData,'MatDEMUIExecutionCheckpointFcn')
%|        feval(uiData.MatDEMUIExecutionCheckpointFcn);
%|    else
%|        drawnow limitrate;
%|    end
%|end
%|@action prepareParticles
%|mo=args{1};p=args{2};
%|f.run('fun/RoadTrainingDRCase.m','applyBackend',{mo,p});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','nativeParticles',{mo});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|@action prepareWheelBackend
%|mo=args{1};tri=args{2};p=args{3};
%|f.run('fun/RoadTrainingDRCase.m','applyBackend',{mo,p});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','setGPU',{tri,'unfixed'});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|f.run('fun/RoadTrainingDRCase.m','setGPU',{tri,'off'});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|@action applyBackend
%|mo=args{1};p=args{2};
%|mode='cpu';
%|if isfield(p,'particleBackend'),mode=p.particleBackend;elseif isfield(p,'backendMode')&&strcmp(p.backendMode,'gpu'),mode='gpu';end
%|mo.setGPU('unfixed');
%|if strcmp(mode,'gpu'),mo.setGPU('on');else,mo.setGPU('off');end
%|mo.GPULevel=5;
%|@action selectBackend
%|d=args{1};p=args{2};
%|if ~isfield(p,'backendMode'),p.backendMode='auto';end
%|if ~strcmp(p.backendMode,'auto')
%|    p.particleBackend=p.backendMode;
%|else
%|    testFile=fullfile(pwd,'TempModel',p.caseName,'RoadBackendBenchmark.pending.mat');
%|    save(testFile,'d','-v7.3');
%|    modes={'cpu'};
%|    if gpuDeviceCount>0,modes{2}='gpu';end
%|    timings=zeros(1,numel(modes));
%|    for candidate=1:numel(modes)
%|        restored=load(testFile,'d');trial=restored.d;
%|        trial.mo.setGPU('unfixed');
%|        if strcmp(modes{candidate},'gpu'),trial.mo.setGPU('on');else,trial.mo.setGPU('off');end
%|        trial.mo.GPULevel=5;
%|        for warm=1:8,trial.mo.balance();end
%|        if strcmp(modes{candidate},'gpu'),wait(gpuDevice);end
%|        timer=tic;
%|        for sample=1:64,trial.mo.balance();end
%|        if strcmp(modes{candidate},'gpu'),wait(gpuDevice);end
%|        timings(candidate)=toc(timer);
%|    end
%|    [~,winner]=min(timings);
%|    p.particleBackend=modes{winner};p.backendBenchmarkSeconds64=timings;
%|    delete(testFile); % 只删除本函数刚创建的临时测速副本。
%|    fprintf('原生后端测速64步：%s，选择%s。\n',mat2str(timings,4),p.particleBackend);
%|end
%|f.run('fun/RoadTrainingDRCase.m','applyBackend',{d.mo,p});
%|if ~isempty(ROAD_CASE_FAILURE),rethrow(ROAD_CASE_FAILURE);end
%|out1=p;
