% 功能（第一步）：堆积初始试样——建立二维模型箱、随机生成颗粒并重力沉积成密实试样。
% 流程：设几何与颗粒参数 → 生成颗粒 → 重力沉积平衡 → 输出能量 → 保存 TempModel/NappeStructure1.mat。

clear;                          % 清空工作区，避免残留变量干扰
fs.randSeed(2);                 % 设定随机种子，保证颗粒分布可重复
B=obj_Box;                      % 构建模型箱对象（内部含 data 对象 B.d）
B.name='NappeStructure';        % 工程名，用于文件与图件命名
B.GPUstatus='auto';             
B.ballR=400;                    % 设置平均半径，实际半径按正态分布波动
B.isClump=0;                    % 不生成 clump
B.distriRate=0.3;               % 不均匀系数，控制粒径范围
B.sampleW=120e3;                % 长（X 向尺寸）
B.sampleL=0;                    % 宽设为 0，表示二维模型
B.sampleH=15e3;                 % 高（Z 向尺寸）
B.BexpandRate=4;                % 边界墙向端部增补 4 层颗粒，避免颗粒从墙端漏出
B.PexpandRate=4;                % 加载板同样增补 4 层，比试样更宽
B.type='topPlaten';             % 只生成顶部加载板，左/右/底为固定墙体
B.setType();                    % 按 type 生成墙体与加载板（lefB、rigB、botB、topPlaten 等组）
B.buildInitialModel();          % 在模型箱内随机布置颗粒并建立初始接触
B.show();                       % 显示生成的颗粒，检查粒径与填充情况
B.setUIoutput();                % 把运行信息输出到界面/命令行
d=B.d;                          % 取出 data 对象，后续操作都在 d 上进行

%--------------end initial model------------
B.gravitySediment();            % 重力沉积：颗粒自由下落堆积至基本平衡
%------------return and save result--------------
d.status.dispEnergy();          % 输出各项能量

d.clearData(1);                 % 清理派生数据并释放显存，减小文件体积
d.recordCalHour('BoxModel1Finish');   % 记录本步计算耗时（小时）
save(['TempModel/' B.name '1.mat'],'B','d');   % 保存为 NappeStructure1.mat，供第二步载入
save(['TempModel/' B.name '1R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
                                % 另存一份带半径、粒径系数、颗粒数的备份文件
d.calculateData();              % 由颗粒位置与接触重算刚度、接触力等派生数据
d.show('aR');                   % 显示颗粒半径分布，检查粒径是否合理