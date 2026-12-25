clear;

load('TempModel/PkSlope1.mat');
B.setUIoutput();
d = B.d;
d.calculateData();
d.mo.setGPU('off');
d.getModel();
d.resetStatus();

d.mo.isHeat = 1;
visRate = 0.01;
d.mo.mVis = d.mo.mVis * visRate;    % 减小阻尼以进行动力学模拟
d.mo.dT = d.mo.dT * 2;
gpuStatus = d.mo.setGPU('auto');

% 进行滑坡模拟
totalCircle = 30;
d.tic(totalCircle);
fName = ['data/step/' B.name num2str(B.ballR) 'loopNum'];
save([fName '0.mat']);

for i = 1:totalCircle
    d.mo.setGPU(gpuStatus);
    d.balance('Standard', 0.2);
    d.clearData(1);
    save([fName num2str(i) '.mat']);
    d.calculateData();
    d.toc();
end