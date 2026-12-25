%step1: packing the elements
clear;
fs.randSeed(1);%random model seed, 1,2,3...
B=obj_Box('BoxCrash');%declare a box object
%--------------initial model------------
B.GPUstatus='auto';%program will test the CPU and GPU speed, and choose the quicker one
B.ballR=0.3;
%B.PexpandRate=0;
%B.boundaryRrate=1;
B.distriRate=0.25;%define distribution of ball radius, 
B.sampleW=500;%width, length, height, average radius
B.sampleL=0;%when L is zero, it is a 2-dimensional model
B.sampleH=300;
B.buildInitialModel();

d=B.d;%d.breakGroup('sample');d.breakGroup('lefPlaten');

%you may change the size distribution of elements here, e.g. d.mo.aR=d.aR*0.95;
%d.showData('-aR');

d.mo.GPULevel=5;
d.mo.setGPU('on');
d.tic(10);
for i=1:10
    d.mo.balance();
    d.mo.setNearbyBall();
d.toc();
end
a=d.toc()
return
%---------- gravity sedimentation
tic
%B.GPUstatus='on';
B.gravitySediment();%you may use B.gravitySediment(10); to increase sedimentation time (10)
toc
%d.show('mV');return;
%B.compactSample(1);%input is compaction time
%------------return and save result--------------
d.status.dispEnergy();%display the energy of the model

d.show('aR');
d.mo.setGPU('off');
save(['TempModel/' B.name '1.mat'],'B','d');
save(['TempModel/' B.name '1R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);