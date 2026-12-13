load pt0
D=double(pt0)*1000;
[rows,~,i]=unique(D(:,3));
X=reshape(D(:,1),[],length(rows));
Y=reshape(D(:,2),size(X));
g=[ones(size(rows)) rows];
k=rows<12|rows>110;
b=(g*(g(k,:)\Y(:,k)'))';
F=Y-b;
F=F-median(F,1);
A=medfilt2(F,[3 3]);
L=bwlabel(bwareaopen(A>1.4,100));
[~,ix]=sort(arrayfun(@(k)mean(X(L==k)),1:max(L(:))));
width=abs(gradient(X'))';
for m=1:7
    k=L==ix(m);
    v(m)=sum(width(k).*F(k))*mean(diff(rows))/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,v(m)/1e6)
end
