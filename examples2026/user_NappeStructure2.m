% 功能（第二步）：把初始试样切成薄板，赋予弱岩材料并胶结成可推覆的岩层。
% 流程：载入第一步结果 → 删上部颗粒与顶板 → 赋材料、改重力 → 散体平衡 → 胶结平衡 → 保存 TempModel/NappeStructure2.mat。

clear;                          % 清空工作区
load('TempModel/NappeStructure1.mat');   % 载入第一步保存的 B 与 d
B.setUIoutput();                % 输出运行信息
d=B.d;                          % 取得 data 对象
d.calculateData();              % 重算刚度与接触力，使模型可算可绘
d.mo.setGPU('off');             % 关闭 GPU，便于在内存中按坐标筛选、删除颗粒
d.getModel();                   % 把 mo 中的坐标同步回 d 的原始数组
%---------删除不需要的部分并腾出上部空间
ballid = find(d.mo.aZ(d.GROUP.sample)>6e3);   % sample 组中 z>6e3 颗粒的组内序号
d.delElement(d.GROUP.sample(ballid));         % 换成全局编号后删除，上部留空供逆冲抬升
d.delElement(d.GROUP.topPlaten);%删除上压力板，使顶面自由

%----------set material of model
matTxt=load('Mats/WeakRock_of_Nappe.txt');    % 材料参数 [E v Tu Cu Mui den]
Mats{1,1}=material('WeakRock_of_Nappe',matTxt,B.ballR);   % 由宏观参数生成材料并换算出微观参数
Mats{1,1}.Id=1;                 % 材料编号为 1
d.Mats=Mats;                    % 把材料表挂到模型数据上

d.groupMat2Model({'sample'},1); % 把 1 号材料赋给 sample 组，并重建模型参数

d.mo.mGZ(1:d.mo.mNum) = -9.81*2500*pi*d.mo.aR(1:d.mo.mNum).*d.mo.aR(1:d.mo.mNum);%将颗粒的重力统一为按圆盘计算（ρgπr²）

%先按无胶结状态进行重新平衡
d.mo.setGPU('auto');           
d.breakGroup();                 % 断开全部胶结，颗粒间只保留接触与摩擦
d.balance('Standard',0.5);      % 平衡半个标准时长，消除改材料和重力后的不平衡力
%进行胶结构造岩石
d.connectGroup();               % 按当前接触重新建立胶结
d.balance('Standard',0.5);      % 胶结后再平衡，得到稳定的岩层

%---------save the data
d.mo.setGPU('off');             % 关 GPU 后再保存
d.clearData(1);                 % 清理派生数据，减小文件体积
d.recordCalHour('BoxModel2Finish');   % 记录本步计算耗时
save(['TempModel/' B.name '2.mat'],'B','d');   % 保存第二步结果
save(['TempModel/' B.name '2R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 重算绘图所需数据
d.show('mV','--');              % 显示速度场，检查模型是否已平衡