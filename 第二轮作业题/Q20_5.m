K=input('一次最多跳几格 ');
P=input('失衡阈值 ');
L=input('全程格数 ');
K=min(K,L);
d=sym(zeros(1,L+1));
e=d;
d(1)=1;
for i=2:L+1
    k=max(i-K,1);
    j=max(i-P+1,k);
    d(i)=sum(d(j:i-1)+e(j:i-1));
    e(i)=sum(d(k:j-1));
end
disp(d(end)+e(end))
