%% step3: roller rotation and BPM fracture
clear;
[B,d]=fs.loadData('CoalCrush2.mat');
ballR=B.ballR;
d.resetStatus();%initialize model status
%----------parameters----------
rollSpeed=360;%roller speed (degree/s), fast nipping
totalTime=1.5;
totalCircle=50;
%----------roller motion----------
mRoll1=Tool_Motion(d.tri{1},'roller1');
mRoll1.Ts=[0,1]*totalTime;
mRoll1.RXZs=[0,1]*(-rollSpeed)*totalTime;
mRoll2=Tool_Motion(d.tri{1},'roller2');
mRoll2.Ts=[0,1]*totalTime;
mRoll2.RXZs=[0,1]*rollSpeed*totalTime;
%----------init model status----------
d.mo.isHeat=0;
d.mo.mM(:)=d.mo.mM(:)*4;
visRate=0.1;
d.mo.mVis=d.mo.mVis*visRate;
d.setStandarddT();
d.mo.dT=d.mo.dT*4;

d.mo.mGZ(:)=d.mo.mM(:)*(-30);%gravity g=10 m/s^2
%----------init BPM cracking mode----------
d.mo.isClump=2;
d.mo.isCrack=0;
d.mo.zeroBalance();
d.mo.isCrack=1;
%----------run crushing process----------
standardBalanceTime=d.balance('Time');
balanceRate=totalTime/totalCircle/standardBalanceTime;
gpuStatus=d.mo.setGPU('auto');
fName=['data/step/' B.name num2str(B.ballR) '-loopNum'];
save([fName '0.mat']);
initiallyBonded = find(sum(d.mo.bFilter,2)>0);
d.mo.aMUp(:) = 0.4;
d.tic(totalCircle);
for i=1:totalCircle
    d.mo.setGPU(gpuStatus);
    d.balance('Standard',balanceRate);
    % bFilter 检测断裂碎片：从有胶结变为无胶结的球
    noBond  = find(sum(d.mo.bFilter,2)==0);
    newFrag = noBond(ismember(noBond, initiallyBonded));
    d.GROUP.groupId(newFrag) = 0;      % 断裂碎片→单颗粒标识
    d.figureNumber=2;
    d.figureNumber=d.show('groupId');
    d.tri{1}.faceAlpha = 0.85;
    pRoller = d.tri{1}.showTri();

    set(pRoller,'FaceColor',[0.65,0.72,0.85],'EdgeColor',[0.4,0.45,0.6],'EdgeAlpha',0.5);
    d.tri{2}.faceAlpha = 0.3;
    pBoundary = d.tri{2}.showTri();

    set(pBoundary,'FaceColor',[0.7,0.6,0.5],'EdgeColor',[0.5,0.4,0.3],'EdgeAlpha',0.3);
    view(25,25);
    frames(i)=getframe(d.figureNumber);
    d.mo.setGPU('off');
    save([fName num2str(i) '.mat']);
    d.clearData(1);
    d.calculateData();
    d.toc();
end
%----------save gif----------
fs.movie2gif([B.name '.gif'],frames,0.2);
%----------save data----------
fs.saveData(B,3);