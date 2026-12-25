function objCells=obj2cell(allObj)
objCells={};
fnames=fieldnames(allObj);
cellI=0;
for i=1:length(fnames)
    V=allObj.(fnames{i});
    if isfield(V,'R')
        cellI=cellI+1;
        objCells{cellI}=V;
    end
end
end