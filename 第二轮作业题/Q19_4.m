a=load("pt0.mat").pt0;
a=double(a)*1000;
[x,y,z]=deal(a(:,1),a(:,2),a(:,3));
g=[x z x.^2 x.*z x.^3 ones(size(x))];
i=z<10|z>115;
h=y-g*(g(i,:)\y(i));
k=h>1.6;
id=dbscan([x(k) z(k)],3.5,15);
n=accumarray(id(id>0),1);
id(ismember(id,find(n<100)))=-1;
u=x(k); w=z(k); v=h(k);
ids=unique(id(id>0));
[~,o]=sort(arrayfun(@(j)mean(u(id==j)),ids));
order=ids(o);
for m=1:7
    j=id==order(m);
    T=delaunayTriangulation(u(j),w(j));
    c=v(j);
    tri=T.ConnectivityList;
    a1=reshape(u(j),[],1);
    a2=w(j);
    dx=diff(a1(tri),1,2);
    dz=diff(a2(tri),1,2);
    S=abs(dx(:,1).*dz(:,2)-dx(:,2).*dz(:,1))/2;
    S(max(hypot(dx,dz),[],2)>4)=0;
    result(m)=sum(S.*mean(c(tri),2))/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,result(m)/1e6)
end
