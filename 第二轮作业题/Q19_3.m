load('pt0.mat')
p=double(pt0);
x=p(:,1); z=p(:,3);
b=robustfit([x z x.^2 x.*z],p(:,2));
h=p(:,2)-[ones(size(x)) x z x.^2 x.*z]*b;
f=scatteredInterpolant(x,z,h,'natural','none');
[X,Z]=meshgrid(-.17:.001:.232,0:.001:.15);
H=f(X,Z);
H(~isfinite(H)|H<.0015)=0;
cc=bwconncomp(bwareaopen(H>0,80));
for m=1:7
    V(m)=sum(H(cc.PixelIdxList{m}));
    fprintf('第%d个物体体积为%.3f立方米\n',m,V(m)/1e6)
end
