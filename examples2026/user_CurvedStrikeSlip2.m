% 功能（第二步）：删顶板并用三角面拼出分段的刚性围墙，赋高强度岩石材料，形成走滑模型的围岩。
% 流程：载入第一步结果 → 删顶板、外扩框架 → 生成前/后/左/右三角面墙体 → 赋材料 → 散体+胶结平衡 → 保存 TempModel/CurvedStrikeSlip2.mat。

clear;                          % 清空工作区
load('TempModel/CurvedStrikeSlip1.mat');   % 载入第一步保存的 B、d 与 frame
%------------initialize model-------------------
B.setUIoutput();                % 输出运行信息
d=B.d;                          % 取得 data 对象
d.calculateData();              % 重算刚度与接触力
d.mo.setGPU('off');             % 关 GPU，便于添加墙体等操作

d.delElement('topPlaten');      % 删除顶部加载板，使顶面自由

circlejidi = B.sampleW*0.75;    % 弧形断层半径参数，决定墙体分段位置
%移动freme边界腾出变形空间
d.mo.frame.minX=-1e3;           % 框架左边界外扩 1 km
d.mo.frame.minY=-1e3;           % 框架前边界外扩 1 km
d.mo.frame.maxX=B.sampleW+1e3;  % 框架右边界外扩 1 km
d.mo.frame.maxY=B.sampleL+1e3;  % 框架后边界外扩 1 km

% 生成'left','right','front','back'墙体
boundwall=triangle();           % 创建三角面对象，用来拼装刚性墙体
%生成前面墙体1
froObj.X = [0;B.sampleW-circlejidi;B.sampleW-circlejidi;0];   % 4 个角点的 X
froObj.Y = [0;0;0;0];                                          % 4 个角点的 Y
froObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
froObj.DT = delaunay(froObj.X,froObj.Z);                       % 四点三角化为 2 个三角形
froId=boundwall.addTriangle(froObj);                           % 生成三角面
boundwall.addGroup('frowall1',froId);                          % 命名为 frowall1 组
%生成前面墙体2
froObj.X = [B.sampleW-circlejidi;B.sampleW;B.sampleW;B.sampleW-circlejidi];   % 4 个角点的 X
froObj.Y = [0;0;0;0];                                          % 4 个角点的 Y
froObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
froObj.DT = delaunay(froObj.X,froObj.Z);                       % 四点三角化为 2 个三角形
froId=boundwall.addTriangle(froObj);                           % 生成三角面
boundwall.addGroup('frowall2',froId);                          % 命名为 frowall2 组（第三步随基底旋转）
%生成前面墙体3
froObj.X = [B.sampleW-circlejidi;B.sampleW-circlejidi;B.sampleW-circlejidi;B.sampleW-circlejidi];   % 4 个角点的 X
froObj.Y = [0;-200;-200;0];                                    % Y 从 0 到 -200，宽 200 的隔条
froObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
froObj.DT = delaunay(froObj.Y,froObj.Z);                       % 在 YZ 面内三角化
froId=boundwall.addTriangle(froObj);                           % 生成三角面
boundwall.addGroup('frowall3',froId);                          % 命名为 frowall3 组（随基底旋转）
%生成后面墙体
bacObj.X = [0;B.sampleW;B.sampleW;0];                          % 4 个角点的 X
bacObj.Y = [B.sampleL;B.sampleL;B.sampleL;B.sampleL];          % 4 个角点的 Y
bacObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
bacObj.DT = delaunay(bacObj.X,bacObj.Z);                       % 四点三角化为 2 个三角形
bacId=boundwall.addTriangle(bacObj);                           % 生成三角面
boundwall.addGroup('bacwall',bacId);                           % 命名为 bacwall 组
%生成左边墙体
lefObj.X = [0;0;0;0];                                          % 4 个角点的 X
lefObj.Y = [0;B.sampleL;B.sampleL;0];                          % 4 个角点的 Y
lefObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
lefObj.DT = delaunay(lefObj.Y,lefObj.Z);                       % 在 YZ 面内三角化
lefId=boundwall.addTriangle(lefObj);                           % 生成三角面
boundwall.addGroup('lefwall',lefId);                           % 命名为 lefwall 组
%生成右边墙体1
rigObj.X = [B.sampleW;B.sampleW;B.sampleW;B.sampleW];          % 4 个角点的 X
rigObj.Y = [0;circlejidi;circlejidi;0];                        % Y 从 0 到 circlejidi
rigObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
rigObj.DT = delaunay(rigObj.Y,rigObj.Z);                       % 在 YZ 面内三角化
rigId=boundwall.addTriangle(rigObj);                           % 生成三角面
boundwall.addGroup('rigwall1',rigId);                          % 命名为 rigwall1 组（第三步随基底旋转）
%生成右边墙体2
rigObj.X = [B.sampleW;B.sampleW;B.sampleW;B.sampleW];          % 4 个角点的 X（X=W 面，靠后段）
rigObj.Y = [circlejidi;B.sampleL;B.sampleL;circlejidi];        % Y 从 circlejidi 到 L
rigObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
rigObj.DT = delaunay(rigObj.Y,rigObj.Z);                       % 在 YZ 面内三角化
rigId=boundwall.addTriangle(rigObj);                           % 生成三角面
boundwall.addGroup('rigwall2',rigId);                          % 命名为 rigwall2 组
%生成右边墙体3
rigObj.X = [B.sampleW;B.sampleW+200;B.sampleW+200;B.sampleW];  % X 从 W 到 W+200，宽 200 的隔条
rigObj.Y = [circlejidi;circlejidi;circlejidi;circlejidi];      % 4 个角点的 Y
rigObj.Z = [0;0;B.sampleH;B.sampleH];                          % 4 个角点的 Z
rigObj.DT = delaunay(rigObj.X,rigObj.Z);                       % 在 XZ 面内三角化
rigId=boundwall.addTriangle(rigObj);                           % 生成三角面
boundwall.addGroup('rigwall3',rigId);                          % 命名为 rigwall3 组（随基底旋转）

d.addNewTriangle(boundwall);    % 把三角面墙体正式加入模型，作为刚性边界

d.getModel();                   % 把 mo 中的坐标（xyz）同步回 d
%赋材料
matTxt3=load('Mats/StrongRock.txt');   % 读入高强度岩石参数 [E v Tu Cu Mui den]
Mats{1,1}=material('StrongRock',matTxt3,B.ballR);   % 由宏观参数生成材料并换算微观参数
Mats{1,1}.Id=1;                 % 材料编号为 1
d.Mats=Mats;                    % 把材料表挂到模型上
d.groupMat2Model({'sample'},1); % 把 1 号材料赋给 sample 组，并重建模型参数
%先按无胶结状态进行重新平衡
d.mo.setGPU('auto');           
d.breakGroup();                 % 断开全部胶结，只保留接触与摩擦
d.balance('Standard',0.5);      % 平衡半个标准时长，消除赋材料后的不平衡力
%进行胶结构造岩石
d.connectGroup();               % 按当前接触重新建立胶结
d.balance('Standard',0.5);      % 胶结后再平衡，得到稳定岩体

%---------save the data
d.mo.setGPU('off');             % 关 GPU 后再保存
d.clearData(1);                 % 清理派生数据，减小文件体积
d.recordCalHour('BoxModel2Finish');   % 记录本步计算耗时
save(['TempModel/' B.name '2.mat']);   % 保存工作区全部变量（含 circlejidi），供第三步载入
save(['TempModel/' B.name '2R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 重算绘图所需数据
d.show('mV');                   % 显示速度场，检查模型是否已平衡
%d.showTri();