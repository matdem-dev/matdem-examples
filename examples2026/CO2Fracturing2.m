clear;
load('TempModel/CO2Fracturing1.mat');
B.setUIoutput();%set output of message
d=B.d;
d.calculateData();
d.mo.setGPU('off'); 

%--------------parameters------------
holeR        = 0.015;   % open-hole radius (m); fracturing injection point, the hole is cut in this step
nLoop        = 200;      % cementation / balance loops per stage (CO2Fracturing2 original value: 200)
nStage       = 3;       % number of stages (original: 3 x 200 = 600 loops; the demo uses 4x50 = 200)
balanceRate  = 0.01;   % convergence threshold of d.balance('Standard',rate) (original: 0.005 / 0.015 / 0.015)
borderRate   = 0.075;   % block thickness as a fraction of the sample (CO2Fracturing3: 0.075 for Cu, 0.25 for Tu)
%--------------end parameters------------

%--------------restore the top platen position------------
topPlatenX=d.aX(d.GROUP.topPlaten);
topPlatenY=d.aY(d.GROUP.topPlaten);
topPlatenZ=d.aZ(d.GROUP.topPlaten);
d.getModel();
d.mo.aX(d.GROUP.topPlaten)=topPlatenX;
d.mo.aY(d.GROUP.topPlaten)=topPlatenY;
d.mo.aZ(d.GROUP.topPlaten)=topPlatenZ;
%--------------end restore the top platen position------------

%--------------reshape the sample------------
sId=d.GROUP.sample;%take global particle ids explicitly: find(topFilter) worked in CO2F2 only because its sample ids were contiguous
topFilter=(d.mo.aZ(sId)+d.mo.aR(sId))>B.SET.sampleH0;
d.delElement(sId(topFilter));

delFilter=d.mo.aX<B.SET.border|d.mo.aX>B.SET.border+B.SET.sampleW0;
sFilter=false(d.aNum,1);
sFilter(d.GROUP.sample)=true;
d.delElement(find(delFilter&sFilter));
lrPlatenId=[d.GROUP.lefPlaten;d.GROUP.rigPlaten];
d.addFixId('X',lrPlatenId);
d.addFixId('Y',lrPlatenId);
d.addFixId('Z',lrPlatenId);
zSample=d.mo.aZ(d.GROUP.sample);
centerPX=B.sampleW/2;
centerPZ=(min(zSample)+max(zSample))/2;
holeFilter=((d.mo.aX(d.GROUP.sample)-centerPX).^2+(d.mo.aZ(d.GROUP.sample)-centerPZ).^2)<holeR^2;
d.addGroup('hole',find(holeFilter));
d.delElement(d.GROUP.hole);
d.resetStatus();%reset status after deleting particles so stale statistics do not leak into the next step
d.mo.zeroBalance();%clear internal forces once after deleting particles
d.mo.setShear('off');%delElement resets isShear to 1, so switch it off again manually
%--------------end reshape the sample------------

%--------------set material of model------------
matTxt=load('Mats/L_StrongRock.txt');
Mats{1,1}=material('StrongRock',matTxt,B.ballR);
Mats{1,1}.Id=1;
Mats{1,1}.rate=[4.2,0.7,13,13,1,1.19];
Mats{1,1}.calMicro();
d.Mats=Mats;
d.groupMat2Model();
%--------------end set material of model------------

%--------------cement and balance------------
d.mo.setGPU('on');
d.mo.setShear('off');
d.breakGroup();%break all bonds
for iStage=1:5
    for iLoop=1:200
        d.connectGroup('sample');
        d.removePrestress(1/iStage);
        d.balance('Standard',0.005);
    end
end
for iStage=1:5
    for iLoop=1:200
        d.connectGroup('sample');
        d.removePrestress(0.5/iStage);
        d.balance('Standard',0.005);
    end
end
d.mo.zeroBalance();
d.mo.setGPU('off');
%--------------end cement and balance------------

d.clearData(1);
d.recordCalHour('Step2Finish');
save(['TempModel/' B.name '2.mat'],'B','d');
save(['TempModel/' B.name '2R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
d.calculateData();
