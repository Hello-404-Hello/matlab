load pt0.mat
p=double(pt0)*1e3;
xx=p(:,1); zz=p(:,3);
G=[ones(size(xx)) xx zz xx.^2 xx.*zz];
a=G\p(:,2);
for k=1:8
    err=p(:,2)-G*a;
    w=1./(1+(err/1.2).^4);
    a=(G'*(w.*G))\(G'*(w.*p(:,2)));
end
high=p(:,2)-G*a;
[X,Z]=meshgrid(-170:.4:230,0:.4:150);
s=scatteredInterpolant(xx,zz,high,'linear','none');
Y=s(X,Z);
Y(isnan(Y))=0;
label=bwlabel(imopen(Y>1.5,strel('disk',3,0)));
info=regionprops(label,'Area','Centroid','PixelIdxList');
info=info([info.Area]>300);
loc=vertcat(info.Centroid);
[~,index]=sort(loc(:,1));
for m=1:numel(index)
    pixels=info(index(m)).PixelIdxList;
    result(m)=.16*sum(Y(pixels))/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,result(m)/1e6)
end
