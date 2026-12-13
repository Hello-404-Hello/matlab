v=input('三个数放在方括号里，顺序为 K、P、L：');
L=v(3);
K=min(L,v(1));
P=v(2);
a=sym(zeros(1,L+1));
a(1)=1;
b=a*0;
total=sym(L==0);
for count=1:L
    c=0*a;
    d=c;
    for h=1:K
        if h<P
            c(h+1:end)=c(h+1:end)+a(1:end-h)+b(1:end-h);
        else
            d(h+1:end)=d(h+1:end)+a(1:end-h);
        end
    end
    total=total+c(end)+d(end);
    a=c;
    b=d;
end
disp(total)
