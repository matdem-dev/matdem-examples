clear
load('data/triSlopeSurface2.mat', 'S');
fvc=reducepatch(surf2patch(S.X,S.Y,S.Zmin,'triangles'),40000);
tri1=struct('X',fvc.vertices(:,1),'Y',fvc.vertices(:,2),'Z',fvc.vertices(:,3),'DT',fvc.faces); 
fvc=reducepatch(surf2patch(S.X,S.Y,S.Z1,'triangles'),40000);
tri2=struct('X',fvc.vertices(:,1),'Y',fvc.vertices(:,2),'Z',fvc.vertices(:,3),'DT',fvc.faces);

[B, d]=fs.loadData('TriSlope1.mat');

F1 = scatteredInterpolant(tri1.X, tri1.Y, tri1.Z);
botFilter = F1(d.mo.aX(d.GROUP.sample),d.mo.aY(d.GROUP.sample)) > (d.mo.aZ(d.GROUP.sample)-d.mo.aR(d.GROUP.sample));

F2 = scatteredInterpolant(tri2.X, tri2.Y, tri2.Z);
topFilter = F2(d.mo.aX(d.GROUP.sample),d.mo.aY(d.GROUP.sample)) < (d.mo.aZ(d.GROUP.sample)+d.mo.aR(d.GROUP.sample));

delFilter = botFilter|topFilter;
d.delElement([d.GROUP.sample(delFilter);d.GROUP.topPlaten]);
d.show('aR');

t1 = triangle();
t1.name = 'slopeBed';
t1.addTriangle(tri1);
d.addNewTriangle(t1);

d.setFrame([min([tri1.X,tri1.Y,tri1.Z]),max([tri1.X,tri1.Y,tri1.Z])]);
d.figureNumber=1;
d.show('aR')
d.showTri(0.5)
set(findobj(d.figureNumber,'type','patch'),'EdgeColor','none')

%------------set the material of the model;
load('Mats\Mat_mxRock2.mat');%load a trained material
%you may use user_BoxMatTraining to train a material
Mats{1,1}=Mat_mxRock2;
Mats{1,1}.Id=1;
matTxt2=load('Mats\mxSoil.txt');%load a un-trained material file
Mats{2,1}=material('mxSoil',matTxt2,B.ballR);
Mats{2,1}.Id=2;
d.Mats=Mats;

d.setGroupMat('sample','mxSoil');
d.groupMat2Model({'sample'},1);

t1.setMaterial(d.Mats{1});

d.balanceBondedModel0(0.5);
d.mo.mVis=d.mo.mVis*5;
d.balanceBondedModel(0.5);%bond all elements and balance the model
d.mo.setGPU('off');

fs.saveData(B, 2);