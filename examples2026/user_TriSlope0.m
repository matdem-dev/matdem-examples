clear
r = 10;
load('slope/slopeSurface.mat');%you may use user_L3lpsXYZ2Surf.m to generate similar data
%Digital Elevation Model of model is saved in S, see Matlab commands
%"scatteredInterpolant" "meshgrid" "surf"
gSide=S.Y(2)-S.Y(1);
%--------------cut slope data;
cutX1=floor(250/gSide);cutX2=floor(150/gSide);%cut the digital elevation  data
cutY1=floor(400/gSide);cutY2=floor(300/gSide);
S.X=S.X(1+cutY1:end-cutY2,1+cutX1:end-cutX2);
S.Y=S.Y(1+cutY1:end-cutY2,1+cutX1:end-cutX2);
S.Z1=S.Z1(1+cutY1:end-cutY2,1+cutX1:end-cutX2);%Z1 is original height
S.Z2=S.Z2(1+cutY1:end-cutY2,1+cutX1:end-cutX2);%Z2 is the height after landslide
S.X=S.X-min(S.X(:));
S.Y=S.Y-min(S.Y(:));
S.dZ=S.Z2-S.Z1;
%--------------end cut slope data;

S.Zmin = min(S.Z1, S.Z2);
[imH,imW]=size(S.X);
S.sFilter=mfs.image2RegionFilter('slope/slopesource.png',imH,imW);

save('data/triSlopeSurface2.mat','S','r');
