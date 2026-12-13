s=load('pt0.mat');
p=double(s.pt0)*1e3;
X=reshape(p(:,1),311,[]);
Y=reshape(p(:,2),311,[]);
Z=unique(p(:,3));
base=interp1([mean(Z(1:11)) mean(Z(end-32:end))],[mean(Y(:,1:11),2) mean(Y(:,end-32:end),2)]',Z,'linear','extrap')';
H=Y-base;
H=H-median(H,1);
H(H<1.4)=0;
edge=[-175 -115 -36 10 67 129 185 235];
a=zeros(size(Z));
ml=zeros(1,7);
for m=1:7
    for j=1:length(Z)
        k=X(:,j)>edge(m)&X(:,j)<edge(m+1);
        a(j)=-trapz(X(k,j),H(k,j));
    end
    ml(m)=trapz(Z,a)/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,ml(m)/1e6)
end
