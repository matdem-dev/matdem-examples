% 功能（第一步）：堆积弧形走滑模型的初始试样——15×15×3 km 三维模型箱，只开顶板、用框架边界约束。
% 流程：设几何与颗粒参数 → 生成颗粒 → 设定框架边界 → 重力沉积 → 保存 TempModel/CurvedStrikeSlip1.mat。

clear;                          % 清空工作区
fs.randSeed(1);                 % 设定随机种子，可以复现结果
B=obj_Box;                      % 构建模型箱对象（内部含 data 对象 B.d）
B.name='CurvedStrikeSlip';      % 工程名，后续文件与图件都用它命名
B.GPUstatus='auto';             % 颗粒数超过阈值时自动启用 GPU
%--------------initial model------------
B.ballR=300;                    % 平均半径，实际半径按正态分布波动
B.isClump=0;                    % 不产生 clump
B.distriRate=0.2;               % 粒径不均匀系数，控制粒径范围
B.sampleW=15e3;                 % 试样 X 向尺寸
B.sampleL=15e3;                 % 试样 Y 向尺寸
B.sampleH=3e3;                  % 试样 Z 向尺寸
B.BexpandRate=0;                % 不生成边界墙，故不做墙体延长
B.PexpandRate=0;                % 加载板同样不延长
B.platenStatus=[0,0,0,0,0,1];   % 加载板开关（左、右、前、后、底、顶），只开顶部
B.boundaryStatus=[0,0,0,0,0,0]; % 六面边界墙全不开，改用后面的框架边界约束
B.buildInitialModel();          % 在箱内随机布置颗粒并建立初始接触
B.show();                       % 显示颗粒分布，检查填充情况

d=B.d;                          % 取出 data 对象
%set the frame for showing the results
frame.minX=0;                   % 框架左边界
frame.minY=0;                   % 框架前边界
frame.minZ=0;                   % 框架底面
frame.maxX=B.sampleW;           % 框架右边界
frame.maxY=B.sampleL;           % 框架后边界
frame.maxZ=B.sampleH*1.5;       % 框架顶面放宽到 1.5 倍高度，留出变形空间
d.mo.frame=frame;               % 把框架写入计算模型 mo
d.setFrame(frame);              % 设置框架边界（同时登记到 d 与 mo）
d.mo.isFrame=1;                 % 启用框架边界
d.mo.frame.knRate=1;            % 框架刚度比取 1 为刚性边界（默认 0.5 为弹性）

%--------------end initial model------------
B.gravitySediment(3);           % 重力沉积
%------------return and save result--------------
d.status.dispEnergy();          % 输出各项能量，动能接近 0 说明已平衡
d.clearData(1);                 % 清理派生数据并释放显存，减小文件体积
d.recordCalHour('BoxModel1Finish');   % 记录本步计算耗时（小时）
save(['TempModel/' B.name '1.mat']);   % 保存工作区全部变量（B、d、frame），供第二步载入
save(['TempModel/' B.name '1R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 由颗粒位置与接触重算刚度、接触力等派生数据
d.show('aR');                   % 显示颗粒半径分布，检查粒径是否合理