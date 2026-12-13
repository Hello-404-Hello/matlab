x=sscanf(input('步长上限、临界值、路程（用空格分开） ','s'),'%d');
n=x(3);
k=min(n,x(1));
m=min(x(2)-1,k);
a=sym(zeros(n+1,1));
a(1)=1;
b=a;
for i=1:n
    b(i+1)=sum(a(max(1,i-k+1):i));
    q=max(1,i-m+1):i;
    a(i+1)=sum(b(q));
    b(i+1)=b(i+1)+sum(b(q)-a(q));
end
disp(b(n+1))
