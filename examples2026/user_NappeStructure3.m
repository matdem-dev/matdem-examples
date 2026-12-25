% 功能（第三步）：用左侧墙体匀速推挤岩层，形成沿底部滑脱层的推覆（逆冲）构造。
% 流程：载入第二步结果 → 降阻尼、降底板摩擦 → 重设时间步 → 分级推进并输出位移云图 → 保存 TempModel/NappeStructure3.mat。

clear;                          % 清空工作区
load('TempModel/NappeStructure2.mat');   % 载入第二步保存的 B 与 d
B.setUIoutput();                % 输出运行信息
d=B.d;                          % 取得 data 对象
d.calculateData();              % 重算刚度与接触力
d.mo.setGPU('off');             % 关 GPU，便于逐元素修改参数
d.getModel();                   % 从 mo 取回坐标（xyz）并同步到 d
%调整阻尼系数和底板的摩擦系数来模拟底部滑脱层
d.mo.mVis = d.mo.mVis*0.04;     % 阻尼降为 4%，减小能量耗散，加快大变形
d.mo.aMUp(d.GROUP.botB) = d.mo.aMUp(d.GROUP.botB)*0.7;   % 底板摩擦降为 70%，模拟滑脱层

d.showB=2;                      
d.setStandarddT();              % 按当前刚度与质量重设时间步
v = 2;                          % 左侧边界墙的推进速度
wall_m = d.mo.dT*v;             % 每次平衡墙体前进的距离，必须远小于颗粒半径
totalmove = 30e3;               % 左侧边界墙的总位移量
stepmove = 2e3;                 % 每个加载阶段的位移
numstep = ceil(totalmove/stepmove);      % 总加载阶段数（15 级）
numstepcycle = ceil(stepmove/wall_m);    % 每个阶段需要平衡的步数

disp(['当前时间是: ', datestr(now, 'yyyy-mm-dd HH:MM:SS')]);   % 打印开始时间
d.mo.setGPU('auto');            % 颗粒数较多，启用 GPU 加速
for i=1:numstep                 % 逐级加载
    for j=1:numstepcycle        % 逐时间步推进
        d.moveGroup('lefB',wall_m,0,0);%移动左侧边界墙，通过接触挤压试样
        d.balance();            % 平衡一个时间步
    end
    % save(['data/step/' 'NappeStructure-' num2str(i) '.mat']);
    figureNumber=d.show('XDisplacement');    % 输出 X 向位移云图
    d.figureNumber=figureNumber;% 复用同一图窗，便于观察累积变形
end
disp(['当前时间是: ', datestr(now, 'yyyy-mm-dd HH:MM:SS')]);   % 打印结束时间

%---------save the data
d.mo.setGPU('off');             % 关 GPU 后再保存
d.clearData(1);                 % 清理派生数据，减小文件体积
d.recordCalHour('BoxModel2Finish');   % 记录计算耗时
save(['TempModel/' B.name '3.mat'],'B','d');   % 保存第三步结果
save(['TempModel/' B.name '3R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 重算绘图所需数据
d.show('XDisplacement');        % 输出最终位移云图