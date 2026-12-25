function setHertzMindlin(d,isdT)
if nargin==1
    isdT=0;
end
Mats_E=zeros(length(d.Mats),1);
Mats_v=Mats_E;
for i=length(Mats_E)
    Mats_E(i)=d.Mats{i}.E;
    Mats_v(i)=d.Mats{i}.v;
end
d.mo.SET.aEg=Mats_E(d.aMatId);
d.mo.SET.av=Mats_v(d.aMatId);
d.mo.SET.dT=d.mo.dT;%save the default dT, and use the auto dT
if isdT==1
    d.mo.SET.dTs=[];
end

d.mo.FnCommand=fileread('fun/CommandHertz.m');
d.mo.FsCommand=fileread('fun/CommandMindlin.m');
end