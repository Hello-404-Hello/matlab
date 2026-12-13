p=load('pt0.mat');
a=double(p.pt0)*1000;
x=a(:,1); z=a(:,3);
xx=reshape(x,[],numel(unique(z)));
y=reshape(a(:,2),size(xx));
z0=unique(z);
h=y;
for j=1:size(y,1)
    mask=z0<12|z0>112;
    line=polyfit(z0(mask),y(j,mask),1);
    h(j,:)=y(j,:)-polyval(line,z0)';
end
for i=1:2
    h=h-median(h(:,[1:10 end-30:end]),2);
    h=h-median(h,1);
end
dx=abs(diff(xx,1,1));
ds=[dx(1,:);(dx(1:end-1,:)+dx(2:end,:))/2;dx(end,:)]*median(diff(unique(z)));
mark=bwareaopen(h>1.7,70);
[~,n]=bwlabel(mark);
R=regionprops(mark,'PixelIdxList');
for m=1:n
    j=R(m).PixelIdxList;
    pos(m)=mean(xx(j));
    heights=h(j);
    range=0:.1:max(heights)+.1;
    for k=1:length(range)
        area(k)=sum(ds(j(heights>range(k))));
    end
    val(m)=trapz(range,area(1:length(range)));
end
[~,order]=sort(pos);
volume=val(order)/1000;
for m=1:7
    fprintf('第%d个物体体积为%.3f立方米\n',m,volume(m)/1e6)
end
