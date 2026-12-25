%Mindlin contact model
nGg_eq=0.5./((1+nv1).*(2-nv1)./nEg1+(1+nv2).*(2-nv2)./nEg2);
nFsXnew=obj.nFsX+8*nGg_eq.*sqrt(nR_eq.*abs(nIJXn)).*nIJdSX;
nFsYnew=obj.nFsY+8*nGg_eq.*sqrt(nR_eq.*abs(nIJXn)).*nIJdSY;
nFsZnew=obj.nFsZ+8*nGg_eq.*sqrt(nR_eq.*abs(nIJXn)).*nIJdSZ;