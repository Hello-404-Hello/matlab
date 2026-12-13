load("pt0.mat")
P=double(pt0)*1000;
x=P(:,1); y=P(:,2); z=P(:,3);
[~,~,col]=unique(z);
[~,~,row]=unique(round(x/3));
floor1=accumarray(row,y,[],@median);
dy=y-floor1(row);
dy=dy-accumline(col,dy);
use=z<12|z>110;
b=[ones(size(x)) x x.*z z];
dy=dy-b*(b(use,:)\dy(use));
[V,C]=voronoin([x z]);
idx=discretize(x,[-180 -110 -40 12 68 128 185 240]);
for m=1:7
    mask=idx==m&dy>1.5;
    w=find(mask);
    total=0;
    for j=w'
        q=V(C{j},:);
        s=polyarea(q(:,1),q(:,2));
        if s<6
            total=total+s*dy(j);
        end
    end
    ml(m)=total/1000;
    fprintf('第%d个物体体积为%.3f立方米\n',m,ml(m)/1e6)
end

function y=accumline(i,h)
a=accumarray(i,h,[],@median);
y=a(i);
end
