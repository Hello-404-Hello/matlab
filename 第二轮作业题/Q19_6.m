s=load('pt0');
p=double(s.pt0);
x=p(:,1)*1000;
z=p(:,3)*1000;
y=p(:,2)*1000;
g=z<11|z>110;
b=fit([x(g),z(g)],y(g),'poly31');
height=y-b(x,z);
[xx,zz]=ndgrid(-170:.5:231,0:.5:150);
h=griddata(x,z,height,xx,zz,'linear');
h(~(h>1.6))=0;
j=find(diff([0;sum(h,2)>35;0]));
for m=1:7
    block=h(j(2*m-1):j(2*m)-1,:);
    ans1(m)=sum(block,'all')*.25/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,ans1(m)/1e6)
end
