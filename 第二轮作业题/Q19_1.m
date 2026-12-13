load pt0.mat
a=double(pt0)*1000;
x=a(:,1);
y=a(:,2);
z=a(:,3);
A=[x z x.^2 x.*z ones(size(x))];
ok=true(size(x));
for i=1:5
    b=A(ok,:)\y(ok);
    h=y-A*b;
    ok=abs(h)<2;
end
t=delaunay(x,z);
u=t(:,1);
w=t(:,2);
q=t(:,3);
area=abs((x(w)-x(u)).*(z(q)-z(u))-(z(w)-z(u)).*(x(q)-x(u)))/2;
h(h<1.5)=0;
xx=mean(x(t),2);
cut=[-inf -110 -38 15 65 130 184 inf];
for m=1:7
    j=xx>cut(m)&xx<=cut(m+1);
    vol(m)=area(j)'*mean(h(t(j,:)),2)/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,vol(m)/1e6)
end
