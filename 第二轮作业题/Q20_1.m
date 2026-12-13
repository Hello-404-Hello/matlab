k=input('最大跳距：');
p=input('多远算大跳？');
L=input('舞台长：');
a=sym(zeros(2,L+1));
a(1,1)=1;
for i=1:L
    for j=1:min(i,k)
        if j<p
            a(1,i+1)=a(1,i+1)+sum(a(:,i-j+1));
        else
            a(2,i+1)=a(2,i+1)+a(1,i-j+1);
        end
    end
end
disp(sum(a(:,end)))
