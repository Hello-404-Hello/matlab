data=input('请输入 [K P L]：');
len=data(3);
k=min(len,data(1));
p=data(2);
s=sym(zeros(1,len+1));
s(2:min(p,k+1))=1;
t=sym(zeros(1,len+1));
t(1)=1;
t(p+1:k+1)=1;
h=convpart(s,t);
out=t;
for j=1:ceil(log2(len+1))
    h=h(1:len+1);
    out=out+convpart(out,h);
    h=convpart(h,h);
end
disp(out(end))

function v=convpart(a,b)
v=sym(zeros(size(a)));
for i=1:numel(a)
    v(i:end)=v(i:end)+a(i)*b(1:end-i+1);
end
end
