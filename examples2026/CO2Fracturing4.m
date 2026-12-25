clear;
fs.randSeed(2);
load('TempModel/CO2Fracturing3.mat');
B.setUIoutput();
d=B.d;
d.calculateData();
d.mo.setGPU('off');

%--------------build the pore network------------
d.resetStatus();
d.mo.isCrack=1;%allow fracturing (bonds may break in mechanical steps)
p = pore(d);
p.initCO2();   %CO2 model initial
p.isCouple=1;%fluid-solid coupling
p.CO2OPT.isTwoPhase=0;%1 = two-phase (liquid + gas, see pSaturation); 0 = single-phase (demo default: stable and fast)
p.CO2OPT.energyMode='enthalpy';%the single-phase path also uses the enthalpy equation (pU is built below)
p.pathLimitRate=0.3;%neighbouring particles are pore-connected only if the gap < 0.3*ballR
p.setInitialPores();%build the pore network from the particle packing (pores, throats, connectivity)
p.setPlaten('fix');%freeze platen coordinates so that platens take no part in mechanical balance
%--------------end build the pore network------------

%-------------------find pore Id-----------------
zSample=d.mo.aZ(d.GROUP.sample);%actual sample extent after compaction (the demo1 box is taller by the packRate headroom)
injX=B.sampleW/2;                          injZ=(min(zSample)+max(zSample))/2;
outX=B.sampleW-B.SET.border-B.ballR;       outZ=max(zSample)-B.ballR;
InjPId=pfs.getPointPoreId(p,injX,0,injZ);%centre of the open hole
OutPId=pfs.getPointPoreId(p,outX,0,outZ);%upper right corner
%-------------------find pore Id-----------------

%--------------flow and heat conduction parameters------------
kMat=1e-14;%matrix permeability (m^2)
kTRate=1;%throat conduction geometry factor (area = diameter x pThickness)
hFSFactor=4000;%fluid-solid interface heat transfer multiplier (1 = baseline, 4000 = calibrated value of the main script)
%--------------end flow and heat conduction parameters------------

%--------------temperature and injection state------------
Tfix=60+273.15;%fixed outlet-pore temperature (K)
Tinj=35+273.15;%injected fluid temperature (K)
rhoInj=800;%density of the injection pore (kg/m3)
rhoOut=20;%fixed outlet-pore density (kg/m3)
% p.pPressure(:) = 2e6; 
% p.pPressure(end) = 1e6;
% p.pressure2Density(); another way to set the density based on pressure and temperature.
[hInjG,uInjG0]=p.EOS.rhoT_hu(rhoInj,Tinj);
hInj=double(gather(hInjG));%injected specific enthalpy (J/kg)
uInj=double(gather(uInjG0));%injected specific internal energy (J/kg)
p.SET.pT(:)=Tfix;
p.SET.pT(InjPId)=Tinj;
%--------------end temperature and injection state------------

%--------------fluid initial values------------
p.CO2OPT.useEnergyAccounting=true;%track internal energy u; the boundary mixing below relies on it
p.pDensity(:)=20;%initial CO2 density (kg/m3)
p.pDensity(InjPId)=rhoInj;%density of the injection pore
p.CO2InitFluid();
%--------------end fluid initial values------------

%--------------solid temperature and thermal parameters------------
d.setStandarddT();%DEM determines the mechanical time step d.mo.dT
p.dT=d.mo.dT;
d.mo.SET.aT=ones(d.aNum,1)*Tfix;%particle temperature = 60 degC
d.mo.SET.aT(d.mNum+1:d.aNum)=-1000;%boundary particles are adiabatic
ThermalC_SS=1600;%particle-particle thermal conductivity
A_SS=3e-4;%particle-particle contact area (m2)
dGrain=2*mean(d.mo.aR(1:d.mNum));%particle diameter (m), used as the shape factor of fluid-solid heat transfer
Cs=800;%solid specific heat (J/(kg*K))
p.CO2OPT.hFSFactor=hFSFactor;
%--------------end solid temperature and thermal parameters------------

%--------------set parameters of test------------
totalCircle=200;%number of circles (each circle: GPU off, save to disk, print progress)
stepNum=4000;%mechanical steps per circle.
flowRate=2;%injection rate.  
nSub=1;%fluid sub-steps per mechanical step (= repetitions of the three conduction calls)
gpuStatus='on';%the main loop needs the GPU (pure CPU: 6.5 s/step, two orders slower); 'off' runs without a GPU
p.GPULevel = 5;
saveEvery=1;%save every N circles; raise to 5~10 for long runs to save disk space
fName=['data/step/' B.name '4loop'];%prefix of the intermediate snapshots (without extension)
%--------------end set parameters of test------------

%--------------record arrays------------
totalSteps=totalCircle*stepNum;
hist.time=zeros(1,totalSteps+1);
hist.PCenter=zeros(1,totalSteps+1);
hist.TCenter=zeros(1,totalSteps+1);
histIdx=1;%the first curve point is the first loop step (the extra preallocated slot is trimmed at the end)
botId=d.mo.aZ<B.ballR*2;%particles near the bottom platen (used for conductance reduction)
lastPNum=p.pNum;%normally the biggest pore
%--------------end record arrays------------

%--------------initial snapshot------------
%   nothing is on the device yet, so this snapshot is pure CPU data; resume from it in a fresh session if needed
d.tic(totalCircle);%timing start; d.toc() prints the elapsed time per circle
tWall=tic;%for step-cost statistics
save([fName '0.mat'],'B','d','p');%manual restart point
%--------------end initial snapshot------------

%--------------main loop------------
for i=1:totalCircle
    d.mo.setGPU(gpuStatus);
    p.setGPU(gpuStatus);
    p.CO2PushGPU();%SET / EOS / d.mo.SET.aT -> device; no push when the GPU is off
    for j=1:stepNum
        %-----0. topology may be rebuilt: relocate the two named pores
        if p.pNum~=lastPNum
            InjPId=pfs.getPointPoreId(p,injX,0,injZ);
            OutPId=pfs.getPointPoreId(p,outX,0,outZ);
            lastPNum=p.pNum;
        end

        %-----1. flow conductance of this mechanical step
        cDiameterFlow=max(p.cDiameter+p.cDiameterAdd,0);%matrix aperture / conduction aperture
        cBond=d.mo.bFilter(p.cnIndex)~=0;%true = bond intact
        cKmat=kMat.*cDiameterFlow./p.cPathLength;%matrix: linear Darcy
        cKfrc=cKmat.*1000;%fracture branch (as in the main script)
        p.cKFlow=cKmat.*cBond+cKfrc.*~cBond;

        %-----2. outlet pore: pin the density
        p.pDensity(OutPId)=rhoOut;
        p.density2Mass();

        %-----3. fluid sub-steps: conduction trio + boundaries + flow
        p.dT=d.mo.dT;
        massAddSub=flowRate*d.mo.dT*1.98/nSub;%baseline units: kg/m (see the conversion note in the main script)
        for iSub=1:nSub
            p.solidHeatConduction(ThermalC_SS,A_SS,Cs);%particle-particle conduction
            p.fluidSolidHeatConduction(Cs,dGrain);%fluid-solid interface heat transfer
            p.fluidHeatConduction(kTRate,cDiameterFlow);%pore and throat conduction
            %outlet pore: bring internal energy to the fixed temperature first, then pin T
            OutP=OutPId;
            dTfix=Tfix-p.SET.pT(OutP);
            p.SET.pU(OutP)=p.SET.pU(OutP)+dTfix.*p.pCv(OutP);
            p.SET.pT(OutP)=Tfix;
            %injection pore: mass-weighted mixing; u and T use the pre-update mass, the mass is updated last
            InjP=InjPId;
            mInj=p.pMass(InjP);
            p.SET.pU(InjP)=(mInj*p.SET.pU(InjP)+massAddSub*hInj)/(mInj+massAddSub);
            p.SET.pT(InjP)=(mInj*p.SET.pT(InjP)+massAddSub*Tinj)/(mInj+massAddSub);
            p.pMass(InjP)=mInj+massAddSub;
            p.setMass();%mass -> density
            p.balance();%fluid flow balance (phase-wise Darcy + advection)
        end

        %-----4. mechanical balance (fracturing)
        d.balance();%includes the ball2Fluid volume work and topology rebuild

        %-----5. record the curves
        %   d.balance may have just rebuilt the pore network; re-check the pore ids before recording (else out of range)
        if p.pNum~=lastPNum
            InjPId=pfs.getPointPoreId(p,injX,0,injZ);
            OutPId=pfs.getPointPoreId(p,outX,0,outZ);
            lastPNum=p.pNum;
        end
        hist.time(histIdx)=gather(p.totalT);
        hist.PCenter(histIdx)=gather(p.pPressure(InjPId));
        hist.TCenter(histIdx)=gather(p.SET.pT(InjPId));
        histIdx=histIdx+1;
    end

    %-----end of circle: GPU off -> manual gather -> save (pushed back to the device at the next circle)
    d.mo.setGPU('off');
    p.setGPU('off');
    p.CO2PullGPU();%device -> host so the snapshot below is plain CPU data
    if mod(i,saveEvery)==0
        save([fName num2str(i) '.mat'],'d','p');%full archive (pure CPU data, loadable in a new session)
    end
    d.recordStatus();
    d.toc();
    disp(['pPressure:',num2str(hist.PCenter(histIdx-1)/1e6),'MPa']);
end
%--------------end main loop------------

%--------------return and save result--------------
d.mo.setGPU('off');
p.setGPU('off');
p.CO2PullGPU();%device -> host; SET / EOS / aT all come back here
% preallocation leaves one extra slot (totalSteps+1) while the loop fills totalSteps; without trimming
%   the trailing 0 would be taken as the final state (it once printed p=0.000 MPa)
hist.time=hist.time(1:histIdx-1);
hist.PCenter=hist.PCenter(1:histIdx-1);
hist.TCenter=hist.TCenter(1:histIdx-1);
d.clearData(1);%save step three of four: keep derived fields (d.data / cFilter / nKNe...) out of the .mat
d.recordCalHour('Step4Finish');
save(['TempModel/' B.name '4.mat'],'B','d');
save(['TempModel/' B.name '4R' num2str(B.ballR) '-distri' num2str(B.distriRate)  'aNum' num2str(d.aNum) '.mat']);
d.calculateData();%save step four of four: restore after saving so figures can still be drawn in this session
%--------------end return and save result--------------

%--------------curves and fields------------
t=hist.time(2:end);%drop the first point (it coincides with the first loop step)
P=hist.PCenter(2:end);
T=hist.TCenter(2:end);

f1=figure();plot(t,P/1e6,'LineWidth',1.2);grid on;
xlabel('time (s)');ylabel('p_{center} (MPa)');title('注入孔压力');

f2=figure();plot(t,T,'LineWidth',1.2);grid on;
xlabel('time (s)');ylabel('T_{center} (K)');title('注入孔温度');

p.show('pPressure');