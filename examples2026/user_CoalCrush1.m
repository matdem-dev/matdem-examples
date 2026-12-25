clear;
fs.randSeed(1);
%---------------------define parameters----------------------
ballR=0.005;
sampleW=0.4;%sample width (X)
sampleL=0.2;%sample length (Y, thickness)
sampleH=0.2;%sample height (Z)
%---------------------end define parameters----------------------
%----------make a Box, and pack balls----------
B=obj_Box;
B.name='CoalCrush';
B.GPUstatus='auto';
B.ballR=ballR;
B.isClump=1; 
B.distriRate=0.6;
B.sampleW=sampleW;
B.sampleL=sampleL;
B.sampleH=sampleH;
B.isSample=1;

B.setType('botPlaten');
B.buildInitialModel();
d=B.d;
%----------set the frame------------------
frame.minX=0; frame.minY=0; frame.minZ=0;
frame.maxX=sampleW; frame.maxY=sampleL; frame.maxZ=sampleH;
B.setFrame(frame);

%----------gravity sedimentation----------
B.gravitySediment();
%----------trim top----------
topCut=0.05;
sampleIds=d.GROUP.sample;
topCutZ=max(d.mo.aZ(sampleIds))-topCut;
topIds=sampleIds(d.mo.aZ(sampleIds)>topCutZ);
d.delElement(topIds);
%----------save data----------
d.show('aR');
fs.saveData(B,1);