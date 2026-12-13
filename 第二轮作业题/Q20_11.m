k=input('单步上限 K ');
p=input('长跳下限 P ');
n=input('舞台长度 L ');
f=sym(zeros(n+1,2));
f(1,:)=1;
for r=1:n
    short=1:min([p-1,r,k]);
    long=p:min(k,r);
    f(r+1,2)=sum(f(r+1-short,1));
    f(r+1,1)=f(r+1,2)+sum(f(r+1-long,2));
end
fprintf('%s种走法\n',char(f(end,1)))
