raw=load("pt0.mat");
cloud=double(raw.pt0)*1000;
x=cloud(:,1);
y=cloud(:,2);
z=cloud(:,3);
idx=z<12|z>106;
surface=[ones(size(z)) x x.^2 z x.*z];
h=y-surface*(surface(idx,:)\y(idx));
step=median(diff(unique(z)));
[~,~,row]=unique(z);
id=discretize(x,[-180 -110 -40 12 68 130 186 240]);
for m=1:7
    area=zeros(max(row),1);
    for k=unique(row(id==m&h>2))'
        mask=row==k&id==m;
        [xs,order]=sort(x(mask));
        a=h(mask);
        a=a(order);
        a(a<1.5)=0;
        area(k)=trapz(xs,a);
    end
    result(m)=step*sum(area)/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,result(m)/1e6)
end
