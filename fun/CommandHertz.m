%hertz contact model
nFN0=obj.nKNe.*nIJXn;
nR1=obj.aR(1:m_Num)*nRow;
nR2=obj.aR(obj.nBall);
nR_eq=nR1.*nR2./(nR1+nR2);

nEg1=obj.SET.aEg(1:m_Num)*nRow;
nEg2=obj.SET.aEg(obj.nBall);
nv1=obj.SET.av(1:m_Num)*nRow;
nv2=obj.SET.av(obj.nBall);

nEg_eq=1./((1-nv1.*nv1)./nEg1+(1-nv2.*nv2)./nEg2);
nFN1=-4/3*nEg_eq.*sqrt(nR_eq).*abs(nIJXn).^(3/2);

f=nIJXn<0;%compressive filter
nFN0=nFN0.*(~f)+nFN1.*f;

%set auto step time for hertz model
isHertzT=false;
if isHertzT==true
    nM=obj.mM(1:m_Num)*nRow;
    nT=pi*sqrt(2*nM./(nEg_eq.*sqrt(nR_eq.*abs(nIJXn))));
    %step time for all bonds, set great value for virtual bonds
    nonForceFilter=(obj.nBall==obj.aNum|(~f.*~obj.bFilter));
    hertz_dTrate=0.02;
    ndT=nT.*f*hertz_dTrate+(~f.*obj.bFilter)*obj.SET.dT+nonForceFilter*1e100;
    if min(nonForceFilter(:))==0
        obj.dT=min(ndT(:));
    end
end
if isfield(obj.SET,'dTs')
    obj.SET.dTs=[obj.SET.dTs;obj.dT];
    fs.disp(['dT:' num2str(obj.dT)]);
end