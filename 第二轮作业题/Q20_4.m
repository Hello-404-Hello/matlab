a=sscanf(input('依次填 k p L（空格隔开）','s'),'%d');
k=min(a(1),a(3));
x=min(k,a(2)-1);
b=[0 ones(1,x)];
c=[zeros(1,x+1) ones(1,k-x)];
h=conv(b,[1 c(2:end)]);
f=sym(zeros(1,a(3)+1));
f(1)=1;
for m=1:a(3)
    j=1:min(m,length(h)-1);
    f(m+1)=double(m>x&&m<=k)+f(m+1-j)*h(j+1)';
end
fprintf('共%s种\n',string(f(end)))
