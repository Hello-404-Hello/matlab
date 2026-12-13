s=str2num(input('k,p,L：','s'));
k=s(1);
p=s(2);
n=s(3);
a=sym(1);
b=sym(0);
i=0;
while i<n
    i=i+1;
    w=min(k,i);
    h=min(p-1,w);
    b(i+1)=sum(a(i-w+1:i-h));
    a(i+1)=sum(a(i-h+1:i))+sum(b(i-h+1:i));
    if i>k
        a(1)=[];
        b(1)=[];
        n=n-1;
        i=i-1;
    end
end
disp(string(a(end)+b(end)))
