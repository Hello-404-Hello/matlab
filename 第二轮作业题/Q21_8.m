file="排课课程数据.xlsx";
data=cell(1,6);
for k=1:6
    data{k}=readtable(file,"Sheet",k,"TextType","string");
end
[d0,c0,b0,e0,f0,a0]=data{:};

lookup=@(a,b)arrayfun(@(x)find(b==x),a);
classno=lookup(a0.class_nos,c0.class_no);
subjectno=lookup(a0.course_code,d0.course_code);
teachno=lookup(a0.teacher_no,b0.teacher_no);
load1=a0.weekly_hours;
step=1+(a0.consecutive_length==2);
assert(all(splitapply(@sum,load1,teachno)<=b0.max_hours_per_week))

[a,b,c]=ndgrid(1:height(a0),1:30,1:8);
a=a(:); b=b(:); c=c(:);
last=min(30,b+step(a)-1);
good=e0.capacity(c)>=c0.student_count(classno(a))&e0.room_type(c)==a0.required_room_type(a);
good=good&f0.weekday(b)==f0.weekday(last)&f0.segment(b)==f0.segment(last)&b+step(a)<=31;
for j=1:height(b0)
    bad=split(b0.unavailable_slots(j),',');
    good(teachno(a)==j&(ismember(f0.slot_id(b),bad)|ismember(f0.slot_id(last),bad)))=false;
end
options=[a(good) b(good) c(good)];
rows=[];
count=load1;
day=zeros(height(a0),5);
while any(count)
    k=options(:,1);
    s=options(:,2);
    d=f0.weekday(s);
    score=100*step(k)+count(k)-day(sub2ind(size(day),k,d))*10;
    score=score+2*(a0.preferred_segments(k)==f0.segment(s))-e0.capacity(options(:,3))/500;
    [~,u]=max(score);
    item=options(u,:);
    rows(end+1,:)=item;
    i=k(u);
    count(i)=count(i)-step(i);
    day(i,d(u))=day(i,d(u))+1;
    overlap=s<=s(u)+step(i)-1&s+step(k)>s(u);
    same=teachno(k)==teachno(i)|classno(k)==classno(i)|options(:,3)==item(3);
    options((overlap&same)|count(k)==0,:)=[];
end

out="排课结果.xlsx";
rows=sortrows(rows,[3 2]);
detail={"offering_id","course_code","course_name","teacher_no","teacher_name","class_nos","slot_id","weekday_cn","period","room_no","room_name","hours"};
for row=rows'
    i=row(1); s=row(2); j=row(3);
    u=s:s+step(i)-1;
    slot=join(f0.slot_id(u),",");
    period=join(string(f0.period(u)),"-");
    detail(end+1,:)={a0.offering_id(i),a0.course_code(i),d0.name(subjectno(i)),a0.teacher_no(i),...
        b0.name(teachno(i)),a0.class_nos(i),slot,f0.weekday_cn(s),...
        period,e0.room_no(j),e0.name(j),step(i)};
end
writecell(detail,out,'Sheet','排课明细','WriteMode','replacefile');
for k=1:4
    week=strings(7,6);
    week(:,1)=["period";string((1:6)')];
    week(1,2:end)=f0.weekday_cn(1:6:end)';
    for row=rows'
        p=row(1);
        if classno(p)~=k,continue,end
        for t=row(2):row(2)+step(p)-1
            week(f0.period(t)+1,f0.weekday(t)+1)=a0.course_code(p);
        end
    end
    writematrix(week,out,"Sheet",c0.name(k));
end
