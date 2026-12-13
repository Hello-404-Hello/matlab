v=input('[K P L] = ');
n=v(3);
s=sym(zeros(1,n+2));
t=s;
s(2)=1;
t(2)=1;
m=min(v(1),v(2)-1);
for i=1:n
    b=max(1,i+1-m);
    x=t(i+1)-t(b);
    y=s(b)-s(max(1,i+1-v(1)));
    s(i+2)=s(i+1)+x;
    t(i+2)=t(i+1)+x+y;
end
fprintf('%s\n',char(t(end)-t(end-1)))
