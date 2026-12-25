%make a box model, which will be put on a slope
% 构建一个长方体试样模型（后续将被放置在斜面上进行研究）
clear;                              % 清空工作区变量，避免旧变量干扰
fs.randSeed(1);                     % 设置随机种子为 1，保证模型可复现（相同的随机结果）
B=obj_Box;                          % 创建一个长方体盒子对象 B
B.name='LaserRock';                 % 设置模型名称（用于文件命名与保存）
B.GPUstatus='auto';                 % GPU 计算状态设为 auto（自动选择是否使用 GPU）
B.ballR=1e-3;                       % 小球半径设为 1e-3 m（基础颗粒尺寸）
B.isClump=0;                        % 不生成簇（clump）颗粒，即采用单体小球
B.distriRate=0.2;                   % 颗粒半径分布率（尺寸离散程度）设为 0.2
B.sampleW=0.03;                     % 试样宽度设为 0.03 m
B.sampleL=0.03;                     % 试样长度设为 0.03 m
B.sampleH=0.02;                     % 试样高度设为 0.02 m
B.setType('topPlaten');             % 设置模型类型为 topPlaten（带顶部加载板）
B.buildInitialModel();              % 构建初始模型（生成小球、边界等；默认不显示，B.show() 可显示）
B.setUIoutput();                    % 设置用户界面输出（显示进度/信息）

d=B.d;                              % 从模型 B 中获取数据对象 d（包含 mo 等）
d.mo.GPULevel=5;
%--------------end initial model------------
tic                                 % 开始计时（用于统计重力沉积耗时）
B.gravitySediment();                % 在重力作用下让颗粒沉积、堆积到稳定状态
toc                                 % 结束计时并输出耗时

%------------return and save result--------------
d.status.dispEnergy();              % 显示模型当前的能量状态（检查模型是否稳定/合理）

d.mo.setGPU('off');                 % 关闭 GPU 计算，改用 CPU
d.clearData(1);                     % 清理依赖数据（中间缓存），减小保存体积
d.recordCalHour('Step1Finish');     % 记录本阶段（Step1）耗时
save(['TempModel/' B.name '1.mat'],'B','d');   % 保存完整模型数据 B 和 d
save(['TempModel/' B.name '1R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);  % 保存带参数的模型结果（半径、分布率、颗粒数）
d.calculateData();                  % 由于数据已被清除，这里重新计算派生数据