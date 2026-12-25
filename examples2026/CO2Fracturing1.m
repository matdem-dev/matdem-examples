clear;
%--------------parameters------------
ballR        = 0.005;  % particle radius (m)
distriRate   = 0.2;     % particle size dispersion (0~0.5)
sampleW0     = 0.5;     % sample width (m)
sampleH0     = 0.5;     % sample height (m)
border       = 0.02;    % boundary band (m)
randSeed     = 6;       % random seed
%--------------end parameters------------
fs.randSeed(randSeed);
%--------------initial model------------
B=obj_Box;
B.name='CO2Fracturing';%stage files of this demo are CO2Fdemo1~4.mat; existing CO2F1~4.mat are not overwritten
B.ballR=ballR;
B.isShear=0;
B.isClump=0;
B.distriRate=distriRate;
B.SET.border=border;
B.SET.sampleW0=sampleW0;
B.SET.sampleH0=sampleH0;
B.sampleW=B.SET.sampleW0+B.SET.border*2;
B.sampleL=0;%L=0 => 2D model
B.sampleH=B.SET.sampleH0*1.1;%same as CO2Fracturing1: 10% headroom; sedimentation + compaction densify the particles
B.boundaryRrate=0.99999;
B.BexpandRate=2;
B.PexpandRate=1;
B.isSample=1;
B.type='TriaxialCompression';
B.setType();
B.buildInitialModel();
d=B.d;
d.mo.GPULevel = 5;
d.showB=0;
%--------------end initial model------------

%--------------remove overlapped platen elements------------
%   two particles at each platen end overlap the sample;
delId=[d.GROUP.topPlaten(end-1:end);d.GROUP.botPlaten(end-1:end)];
d.delElement(delId);
%--------------end remove overlapped platen elements------------

%--------------fix the side platens------------
%   the side platens must be fixed during packing so that particles cannot push them away;
lrPlatenId=[d.GROUP.lefPlaten;d.GROUP.rigPlaten];
d.addFixId('X',lrPlatenId);%same as CO2Fracturing1: fix the three directions separately
d.addFixId('Y',lrPlatenId);
d.addFixId('Z',lrPlatenId);
%--------------end fix the side platens------------

PlatenIds=[d.GROUP.rigPlaten;d.GROUP.lefPlaten];
d.mo.aKN(PlatenIds)=d.mo.aKN(PlatenIds)*0.1;
d.mo.aKS(PlatenIds)=d.mo.aKS(PlatenIds)*0.1;
d.mo.setKNKS();
d.mo.setGPU('on');
d.mo.zeroBalance();
d.mo.setShear('off');%delElement resets isShear to 1, so switch it off again manually
%--------------gravity sedimentation------------
B.gravitySediment(2);
B.compactSample(1);
mfs.reduceGravity(d,10);
%--------------end gravity sedimentation------------

%--------------return and save result--------------
d.status.dispEnergy();%print energy to confirm that packing has converged
d.Rrate=1;
d.mo.setGPU('off');
d.clearData(1);
d.recordCalHour('Step1Finish');
save(['TempModel/' B.name '1.mat'],'B','d');
save(['TempModel/' B.name '1R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
d.calculateData();%restore derived data after save so it can be inspected now