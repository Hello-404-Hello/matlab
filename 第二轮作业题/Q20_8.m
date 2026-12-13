k=input('k: ');
p=input('p: ');
l=input('l: ');
v=sym(zeros(1,l+1));
v(1)=1;
for r=1:l
    for j=1:min([k,p-1,r])
        v(r+1)=v(r+1)+v(r-j+1);
    end
    for j=p:min(k,r)
        if j==r
            v(r+1)=v(r+1)+1;
        else
            t=r-j;
            v(r+1)=v(r+1)+sum(v(t-min([p-1 k t])+1:t));
        end
    end
end
fprintf('方案数 %s\n',char(v(end)))
