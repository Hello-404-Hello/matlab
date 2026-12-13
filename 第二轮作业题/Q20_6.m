q=input('输入向量 [最大步长,危险距离,总长] ');
n=q(3);
w=min(q(1),max(1,n));
M=zeros(2*w);
M(3:end,1:end-2)=eye(2*w-2);
for i=1:w
    if i<q(2)
        M(1,2*i-1:2*i)=1;
    else
        M(2,2*i-1)=1;
    end
end
T=sym(M)^n;
ans1=T(1,1)+T(2,1);
fprintf('%s\n',string(ans1))
