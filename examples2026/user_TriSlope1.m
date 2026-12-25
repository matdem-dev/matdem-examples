%build the geometrical model;
clear;
load('data/triSlopeSurface2.mat', 'S', 'r');
ballR = r;

minX=min(S.X(S.sFilter));minY=min(S.Y(S.sFilter));
maxX=max(S.X(S.sFilter));maxY=max(S.Y(S.sFilter));
minZ=min(S.Zmin(S.sFilter));maxZ=max(S.Z1(S.sFilter))*1.2;

fs.randSeed(1);%build random model
B=obj_Box;%build a box object
B.name='TriSlope';
B.ballR = ballR;

B.setFrame([minX,minY,minZ,maxX,maxY,maxZ]);
B.buildInitialModel();
B.gravitySediment();

d=B.d;
d.mo.setGPU('off');

fs.saveData(B, 1);
