k=input('K=');
p=input('P=');
n=input('L=');
u=sym(zeros(1,n+1));
u(1)=1;
big=u*0;
for x=0:n-1
    for step=1:min(k,n-x)
        j=x+step+1;
        if step>=p
            big(j)=big(j)+u(x+1);
        else
            u(j)=u(j)+u(x+1)+big(x+1);
        end
    end
end
disp(char(u(end)+big(end)))
