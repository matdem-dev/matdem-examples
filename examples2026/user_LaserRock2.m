%set the material of the model
% 为模型设置新的材料属性（岩石），并完成粘接、预压平衡等初始准备工作
clear                               % 清空工作区变量，避免旧变量干扰
load('TempModel/LaserRock1.mat');   % 载入上一步（Step1）保存的模型数据（包含 B 等结构体）

%------------initialize model-------------------
B.setUIoutput();                    % 设置用户界面输出（显示进度/信息）
d=B.d;                              % 从模型 B 中获取数据对象 d（包含 mo 等）
d.calculateData();                  % 计算模型相关派生数据（如体积、坐标等）
d.mo.setGPU('off');                 % 关闭 GPU 计算，改用 CPU
d.getModel();                       % 从 d.mo 中获取模型的 xyz 等几何信息
d.resetStatus();                    % 重置模型历史状态记录
%------------end initialize model-------------------

%-------------set new material----------------
matTxt=load('Mats\StrongRock.txt');             % 从文本文件读取材料参数（强力岩石材料）
Mats{1,1}=material('Rock',matTxt,B.ballR);      % 用读入的参数创建名为 Rock 的材料对象，尺寸参照小球半径
Mats{1,1}.Id=1;                                 % 设置该材料的 Id 为 1（作为模型中的材料编号）
d.Mats=Mats;                                    % 把材料赋值给数据对象 d（供模型使用）
d.groupMat2Model({'sample'},1);                 % 将材料 Id 为 1 的材料应用到名为 'sample' 的组上
d.delElement('topPlaten');                      % 删除顶部加载板（本例不需要该边界，后续直接对试样加载）
%-------------end set new material----------------

d.balanceBondedModel0();            % 对带粘接的模型进行初始平衡（建立粘接接触并初步松弛）

d.mo.dT=d.mo.dT*4;                  % 将时间步放大 4 倍（加快计算，后续会修正）
d.mo.setGPU('auto');                % 开启 GPU 加速（auto 自动选择）
d.breakGroup();                     % 断开组内原有连接（清除旧连接，便于重新建立）
d.connectGroup('sample');           % 为 'sample' 组建立连接（粘接/接触）
d.removePrestress(0.1);             % 消除预应力（超过单元间最大抗拉力的0.1倍则断开）
d.balance('Standard',2);            % 按 Standard 模式平衡 2 次（松弛到力学平衡态）
d.connectGroup('sample');           % 再次为 'sample' 组建立连接
d.removePrestress(0.1);             % 再次消除预应力
d.balance('Standard',2);            % 再次平衡 2 次（迭代保证稳定）

d.setStandarddT();                  % 将时间步恢复为标准的稳定值（撤销前面的放大）
d.show();                           % 显示当前模型状态（可视化检查）

%--------------------save data-----------------------
d.mo.setGPU('off');                 % 关闭 GPU 计算，便于保存
d.clearData(1);                     % 清理依赖数据（中间缓存），减小保存体积
d.recordCalHour('Step3Finish');     % 记录本阶段（Step3）耗时
save(['TempModel/' B.name '2.mat'],'B','d');   % 保存完整模型数据 B 和 d
save(['TempModel/' B.name '2R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);  % 保存带参数的模型结果（半径、分布率、颗粒数）
%--------------------end save data-----------------------