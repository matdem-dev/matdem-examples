%-------------------user_mxSlope3.m;
% 本脚本用于模拟激光照射岩石过程中，沿激光路径对岩石小球进行逐步弱化（半径按一定比例递减）
% 大致流程：加载模型 -> 初始化 -> 找到激光区域内的小球 -> 按激光路径/距离计算每个被照射小球的弱化比例 -> 更新小球半径并可视化
clear;                          % 清空工作区变量
load('TempModel/LaserRock2.mat');   % 载入已保存的岩石模型数据（包含 B 等结构体）

%------------initialize model-------------------
B.setUIoutput();                % 设置用户界面输出（显示进度/信息）
d=B.d;                          % 从模型 B 中获取数据对象 d（包含 mo 等）
d.calculateData();              % 计算模型相关数据（如体积、坐标等）
d.mo.setGPU('off');             % 关闭 GPU 计算，改用 CPU
d.getModel();                   % 从 d.mo 中获取模型的 xyz 等几何信息
d.resetStatus();
%------------end initialize model-------------------
d.mo.isCrack=1;

laserZLimit = 0.005;            % 激光作用的最大深度（z 方向下限，只考虑 z > 该值的小球）
ballNumLimit = 200;             % 激光区域内最多参与计算的小球数量上限
laser_x = B.sampleW/2;          % 激光中心 x 坐标：置于试样宽度方向中心
laser_y = B.sampleL/2;          % 激光中心 y 坐标：置于试样长度方向中心
laser_r = 0.005;                % 激光区域半径
laserPower=100e3;               %激光的总功率，后续要分配到各激光线上
ballLineNum=4;                  %单元一个维度上的激光线数（取4~8，不能太大），单元小时总激光线数会自动增加
num = round(laser_r/(B.ballR/ballLineNum));% 沿激光中心线采样的点数，激光垂直向下发射

specificHeat=800;               %石英颗粒默认值800
expandRate=6e-4;                %石英颗粒默认值6e-7
d.mo.SET.mSH=specificHeat*ones(d.mNum,1);%颗粒初始比热容 
d.mo.SET.mExpandRate=expandRate*ones(d.mNum,1);%颗粒膨胀系数
d.mo.SET.mT=ones(d.mNum,1)*20;  % 颗粒初始20度
d.mo.SET.mT0=d.mo.SET.mT;       % 记录颗粒原始温度
d.mo.SET.mR0=d.mo.aR(1:d.mNum); %记录颗粒原始半径

mX=d.mo.aX(1:d.mNum);
mY=d.mo.aY(1:d.mNum);
mZ=d.mo.aZ(1:d.mNum);
mR=d.mo.aR(1:d.mNum);
mRate = ones(d.mNum, 1) * 0.8;  % 初始化所有小球的激光能量吸收率（此处统一为 0.8），取1的话则完全吸收激光能量

%--------------------start calculation-----------------------
totalCircle=1;
stepNum=50;
d.tic(totalCircle);%record the initial time of loop
fName=['data/step/' B.name  num2str(B.ballR) '-' num2str(B.distriRate) 'loopNum'];
save([fName '0.mat']);%return;
gpuStatus=d.mo.setGPU('auto');
for i=1:totalCircle
    for j=1:stepNum
        % 生成激光中心线上的采样点坐标 [LX, LY]
        % num 为采样点数，激光沿中心线垂直向下发射，用于后续按路径计算各小球吸收的激光能量
        [LX, LY] = casefs.getLaserLine(laser_x, laser_y, laser_r, num);  % 生成激光中心线上的采样点坐标（用于后续按路径弱化）

        % 获取位于激光区域内、且满足 z 限制的小球 ID
        % 规则：小球需与激光区域在 xy 平面重叠，且 z > laserZLimit；
        %       结果按 z 从大到小排序，最多取前 ballNumLimit 个（即靠上的单元优先）
        laserId = casefs.getLaserBallId(mX,mY,mZ,mR, laser_x, laser_y, laser_r, laserZLimit, ballNumLimit);  % 获取激光区域内的小球 ID

        % 计算每个小球对每个激光采样点的吸收率，得到吸收率矩阵
        % ballLineRate 的行对应小球（laserId），列对应激光采样点（[LX, LY]）
        ballLineRate=casefs.getBallLaserRate(LX,LY,mX,mY,mR,laserId,mRate);

        % 将总激光功率平均分配到每个采样点上，得到每个采样点的功率
        linePower=laserPower/length(LX)*ones(size(LX));  % laser line power

        % 每个采样点的能量 = 采样点功率 × 一个时间步 dT
        lineWork=linePower*d.mo.dT;

        % 把每个采样点的能量扩展成 (小球数 × 采样点数) 的矩阵
        % 每行对应一个小球，每列对应一个激光采样点，方便与吸收率矩阵逐元素相乘
        ballLineWork=ones(length(laserId),1)*lineWork';

        % 各小球从各采样点实际吸收的热量 = 吸收率 × 该采样点能量
        ballLineHeat=ballLineRate.*ballLineWork;

        % 沿采样点方向（列方向）求和，得到每个小球的总吸收热量（列向量，长度 = 小球数）
        ballHeat=sum(ballLineHeat,2);

        % 初始化全体小球的吸热向量（长度 = 模型小球总数），初值全为 0
        mBallHeat=zeros(d.mNum,1);
        % 只把激光区域内小球的吸热值写入对应位置，区域外小球吸热保持为 0
        mBallHeat(laserId)=ballHeat;

        % 计算每个小球的温升：温升 = 吸热 / 质量 / 比热容
        m_dTemp=mBallHeat./d.mo.mM./d.mo.SET.mSH;

        % 计算每个小球的半径增量（热膨胀）：半径增量 = 初始半径 × 热膨胀系数 × 温升
        m_dR=d.mo.SET.mR0.*d.mo.SET.mExpandRate.*m_dTemp;

        % 每 10 个时间步更新一次激光作用，以减少计算量（也可取 10 或 20）
        for k=1:10   % 每10时间步更新一次激光作用，以减少计算量，取10或20
            d.mo.SET.mT=d.mo.SET.mT+m_dTemp;                 % 累加温度：把本次温升加到当前温度上
            d.mo.aR(1:d.mNum)=d.mo.aR(1:d.mNum)+m_dR;        % 累加半径：把本次膨胀增量加到当前半径上
            d.mo.balance();                                  % 重新平衡小球位置（松弛到力学平衡态）
        end

        d.recordStatus();        % 记录当前状态（供后续保存、回放或统计分析使用）
        d.mo.setNearbyBall();    % 因颗粒膨胀，手动更新邻居矩阵
    end

    % 在可视化窗口中高亮显示激光区域内的小球
    figure;
    d.mo.zeroBalance();
    subplot(1,2,1);
    d.showFilter('BallId', laserId);
    d.data.mdR=d.mo.aR(1:d.mNum)-d.mo.SET.mR0;
    d.Rrate=1;
    d.figureNumber=d.show('-mdR');
    hold on;
    casefs.plotLine(LX,LY,0,B.sampleH);
    subplot(1,2,2);
    d.Rrate=0.2;
    d.show('-mV');

    %保存数据
    d.clearData(1);
    d.mo.setGPU('off');
    save([fName num2str(i) '.mat']);
    d.calculateData();
    d.mo.setGPU(gpuStatus);
    d.toc();%show the note of time;
end
d.recordCalHour('Step3Finish');
d.mo.setGPU('off');
save(['TempModel/' B.name '3.mat'],'B','d');
save(['TempModel/' B.name '3R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);