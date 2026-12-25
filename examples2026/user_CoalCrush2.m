%% step2: import roller STL, build chute and shell, bond BPM
clear;
[B,d]=fs.loadData('CoalCrush1.mat');
ballR=B.ballR;
%----------import STL roller----------
zTip=0.12;%roller bottom Z (gap tip), roller Z range: [zTip, zTip+0.396]
stlR=stlread('Slope/Roller.stl');
stlPts=stlR.Points;
stlDT=stlR.ConnectivityList;
nPts=size(stlPts,1);
stlPts(end+1,:)=[-210,600,200];%add rotation centers
stlPts(end+1,:)=[ 210,600,200];
dx2center=-0.01;%two rollers move apart to widen the gap: 0.02->0.04 m (2 ball diameters), verified pass rate 98.9%
rollerObj.X=stlPts(:,1)/1000+0.55;%mm to m, X center=0.55 (frame center)
rollerObj.X(rollerObj.X<0.55)=rollerObj.X(rollerObj.X<0.55)+dx2center;
rollerObj.X(rollerObj.X>=0.55)=rollerObj.X(rollerObj.X>=0.55)-dx2center;
rollerObj.Y=stlPts(:,3)/1000;
rollerObj.Z=stlPts(:,2)/1000+(zTip-0.402);
rollerObj.DT=stlDT;
%----------triangle material (E,G,Tu,C,Phi, same as triangle.setTriangle)----------
rTri=mean(d.mo.aR(1:end-1))*4;
triE=mean(d.mo.aKN(1:end-1))/rTri;
triG=mean(d.mo.aKS(1:end-1))/rTri;
triTu=mean(d.mo.aBF(1:end-1))/rTri;
triC=mean(d.mo.aFS0(1:end-1))/rTri;
triPhi=mean(d.mo.aMUp(1:end-1));
%----------make roller triangle----------
triRoller=triangle();
triRoller.name='rollerTri';
allTriId=triRoller.addTriangle(rollerObj);
triVerts=triRoller.aTriP3(allTriId,:);
faceCx=(triRoller.aPointX(triVerts(:,1))+   triRoller.aPointX(triVerts(:,2))+ triRoller.aPointX(triVerts(:,3)))/3;
triRoller.addGroup('roller1',allTriId(faceCx<0.55));
triRoller.addGroup('roller2',allTriId(faceCx>=0.55));
triRoller.GROUP.roller1Point=[triRoller.GROUP.roller1Point;nPts+1];
triRoller.GROUP.roller2Point=[triRoller.GROUP.roller2Point;nPts+2];
d.addNewTriangle(triRoller);%d.tri{1}=roller
triRoller.setMaterial(triE,triG,0,0,0.4);%steel roller: no bond, mu=0.4 (drag doubled, verified 98.9% pass)
triRoller.setShear('on');%enable shear force, friction and slipping on roller
%----------make plane chute (initially horizontal at Z=0)----------
chuteW=0.5;%chute length
chuteY1=0;%front wall Y
chuteY2=0.4;%back wall Y (match shell boxL)
chuteWall=0.15;%wall height
chuteAngle=-25;%dip angle (degree)
%8 vertices: 1-4 bottom (Z=0), 5-8 top (Z=chuteWall)
chuteObj.X=[0,chuteW,chuteW,0, 0,chuteW,chuteW,0]';
chuteObj.Y=[chuteY1,chuteY1,chuteY2,chuteY2, chuteY1,chuteY1,chuteY2,chuteY2]';
chuteObj.Z=[0,0,0,0, chuteWall,chuteWall,chuteWall,chuteWall]';
%6 triangles (normal toward particles)
chuteObj.DT=[1,2,3;1,3,4; 1,5,6;1,6,2; 4,3,7;4,7,8];
%----------make boundary triangle (chute + shell)----------
triBoundary=triangle();
triBoundary.name='boundaryTri';
chuteId=triBoundary.addTriangle(chuteObj);
triBoundary.addGroup('chute',chuteId);
%----------rotate chute around bottom center----------
cx=0.3; cy=0.2; cz=0;%rotation center
triBoundary.rotateGroup('chute','XZ',chuteAngle,cx,cy,cz);
%----------rotate particles (same rotation)----------
sampleIds=d.GROUP.sample;
particleShiftX=0;%start from high end of chute
d.mo.aX(sampleIds)=d.mo.aX(sampleIds)+particleShiftX;
gapReduce=0;%no gap, particles sit on chute surface
d.mo.aZ(sampleIds)=d.mo.aZ(sampleIds)-gapReduce;
a=chuteAngle*pi/180;
oldX=d.mo.aX(sampleIds);
oldZ=d.mo.aZ(sampleIds);
d.mo.aX(sampleIds)=cx+(oldX-cx)*cos(a)-(oldZ-cz)*sin(a);
d.mo.aZ(sampleIds)=cz+(oldX-cx)*sin(a)+(oldZ-cz)*cos(a);
%----------move chute and particles to target position----------
rightX=cx+(chuteW-cx)*cos(a)-(0-cz)*sin(a);
rightZ=cz+(chuteW-cx)*sin(a)+(0-cz)*cos(a);
targetX=0.5;%chute end X (above gap center)
targetZ=0.5;%chute end Z (above roller top 0.516, chute clears roller body)
moveX=targetX-rightX;
moveZ=targetZ-rightZ;
moveYChute=0.2-(chuteY1+chuteY2)/2;
moveYSample=0.2-(min(d.mo.aY(sampleIds))+max(d.mo.aY(sampleIds)))/2;
triBoundary.moveGroup('chute',moveX,moveYChute,moveZ);
d.moveGroup('sample',moveX,moveYSample,moveZ);
%----------delete botPlaten----------
d.delElement('botPlaten');
%----------add shell to triBoundary----------
boxW=1.1;%shell width (match frame maxX=1.1)
boxL=0.4;%shell length (Y)
boxH=1.0;%shell height (Z, contain particles above rollers)
boxX0=0;%shell left boundary X
shellObj.X=boxX0+[0,boxW,boxW,0, 0,boxW,boxW,0]';
shellObj.Y=[0,0,boxL,boxL, 0,0,boxL,boxL]';
shellObj.Z=[0,0,0,0, boxH,boxH,boxH,boxH]';
shellObj.DT=[1,2,3;1,3,4; 1,4,8;1,8,5; 2,3,7;2,7,6; 1,2,6;1,6,5; 4,3,7;4,7,8];
shellId=triBoundary.addTriangle(shellObj);
triBoundary.addGroup('shell',shellId);
d.addNewTriangle(triBoundary);%d.tri{2}=chute+shell
triBoundary.setMaterial(triE,triG,0,0,0.2);%method 2: smooth chute lining for fast sliding (mu 0.4->0.2); roller keeps mu=0.4
triBoundary.setShear('on');%enable shear force, friction and slipping on chute
%set the frame to include all elements
frame.minX=0; frame.minY=0; frame.minZ=0;
frame.maxX=1.1; frame.maxY=0.4; frame.maxZ=1.1;
d.setFrame(frame);
%----------set coal material----------
matRate=200;%reduce E/Tu/Cu by matRate, keep critical strain
Mats{1,1}=material('Coal');
Mats{1,1}.setMaterial([5e8/matRate,0.25,1e6/matRate,5e6/matRate,0.3,1300],ballR*2);
Mats{1,1}.Id=1;
d.Mats=Mats;
d.groupMat2Model();
%-----method: move the feed point closer to the crusher gap (done here in step2 so the saved model is already in place)-----
sampleId=d.GROUP.sample;
dxFeed=0.08;%X shift: material right edge ~0.42 -> ~0.50, just upstream of the gap (adjustable)
d.mo.aX(sampleId)=d.mo.aX(sampleId)+dxFeed;
d.mo.aZ(sampleId)=d.mo.aZ(sampleId)-dxFeed*tand(25);%follow chute slope (face Z=-0.4663X+0.7332, dip 25.00 deg) so balls start exactly on the face, no settling time
d.mo.setNearbyBall();
d.tri{1}.setNearbyTri();d.tri{2}.setNearbyTri();
%----------BPM: bond all sample----------
d.mo.isClump=2;
d.balanceBondedModel0();
d.connectGroup('sample','sample');
%strengthen inner bonds, remove outer bonds
bondStrengthRate=3;%strong enough to survive impact, but fracture by nipping
d.mo.nBondRate(:)=bondStrengthRate;
d.setGroupOuterBondRate('sample',0);%outer nBondRate=0
%----------save data----------
d.show('aR');
d.showTri(0.6);
fs.saveData(B,2);