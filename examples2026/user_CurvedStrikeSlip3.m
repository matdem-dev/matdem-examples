% 功能（第三步）：切出弧形走滑基底，让基底及对应墙体绕曲率中心分级旋转，模拟弧形走滑错动。
% 流程：载入第二步结果 → 取底部薄层并切出 jidi 基底 → 逐级旋转基底与三段墙并平衡 → 输出位移云图 → 保存 TempModel/CurvedStrikeSlip3.mat。

clear;                          % 清空工作区
load('TempModel/CurvedStrikeSlip2.mat');   % 载入第二步保存的 B、d 与 circlejidi
B.setUIoutput();                % 设置UI输出信息
d=B.d;                          % 取得 data 对象
d.mo.isCrack=1;                 % 开启裂纹记录，便于后处理查看破裂
d.calculateData();              % 重算刚度与接触力
d.mo.setGPU('off');             % 关 GPU，便于按坐标筛选颗粒
d.getModel();                   % 把 mo 中的坐标同步回 d

%通过导入基底几何形状的坐标来划分走滑基底
ballid = find(d.mo.aZ(d.GROUP.sample)-1.5*d.mo.aR(d.GROUP.sample)<=0);   % 找出最底部约 1.5 层颗粒
d.addGroup('diceng',d.GROUP.sample(ballid));%得到基底薄层
d.addFixId('XYZ',d.GROUP.diceng);   % 把基底薄层固定，作为驱动用的边界颗粒
quadCorners0 = readmatrix('slope/弧型走滑.csv');   % 读弧形断层的多边形坐标
% ballid = InpolygonBallid(d,'XY','diceng',quadCorners0'.*1e3);%切割薄层得到走滑基底
ballid = f.run('fun/InpolygonBallid.m',d,'XY','diceng',quadCorners0'.*1e3);%切割薄层得到走滑基底
d.addGroup('jidi',d.GROUP.diceng(ballid));   % 取出多边形内的基底颗粒，即走滑基底

%位移循环模块
totalmove = 100;                % 总位移量
stepmove = 20;                  % 每一级加载的位移量
circle_r = circlejidi;          % 旋转半径，沿用第二步保存在 .mat 中的 circlejidi
sita = stepmove/circle_r/pi*180;%每一步的旋转角度，角度制
move_v=1;                       % 切线速度
stepdangle = move_v*d.mo.dT/circle_r/pi*180;%每一次迭代循环旋转的角度
stepmovetotalcycle = ceil(sita/stepdangle);%每一步总的循环次数
numstep = ceil(totalmove/stepmove);%总步数

disp(['当前时间是: ', datestr(now, 'yyyy-mm-dd HH:MM:SS')]);   % 打印开始时间
d.mo.setGPU('auto');            % 启用 GPU 加速
d.getModel();                   % 再次同步坐标
for i=1:numstep                 % 逐级加载
    for j=1:stepmovetotalcycle  % 逐时间步旋转
        d.rotateGroup('jidi','XY',-stepdangle,20e3,0,0);   % 绕 (20e3,0,0) 顺时针旋转基底
        d.tri{1}.rotateGroup('frowall2','XY',-stepdangle,20.56e3,0,0);   % 同步旋转前墙 2
        d.tri{1}.rotateGroup('frowall3','XY',-stepdangle,20.56e3,0,0);   % 同步旋转前墙薄隔条
        d.tri{1}.rotateGroup('rigwall1','XY',-stepdangle,20.56e3,0,0);   % 同步旋转右墙 1
        d.balance()             % 平衡一个时间步
    end
    % save(['data/step/' 'CurvedStrikeSlip-' num2str(i*stepmove) 'm' '.mat'],'-v7.3');
    figureNumber=d.show('Displacement');    % 输出总位移云图
    d.figureNumber=figureNumber;% 复用同一图窗，便于观察累积变形
end
disp(['当前时间是: ', datestr(now, 'yyyy-mm-dd HH:MM:SS')]);   % 打印结束时间

%---------save the data
d.mo.setGPU('off');             % 关 GPU 后再保存
d.clearData(1);                 % 清理派生数据，减小文件体积
d.recordCalHour('BoxModel3Finish');   % 记录本步计算耗时
save(['TempModel/' B.name '3.mat'],'B','d');   % 保存第三步结果
save(['TempModel/' B.name '3R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 重算绘图所需数据
d.show('Displacement');         % 输出最终位移云图
d.showTri();                    % 显示板子