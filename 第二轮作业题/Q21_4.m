file="排课课程数据.xlsx";
data=cell(1,6);
for k=1:6
    data{k}=readtable(file,"Sheet",k,"TextType","string");
end
[subject,cl,teach,locs,times,offer]=data{:};

lookup=@(a,b)arrayfun(@(x)find(b==x),a);
cno=lookup(offer.class_nos,cl.class_no);
sno=lookup(offer.course_code,subject.course_code);
tno=lookup(offer.teacher_no,teach.teacher_no);
dur=offer.weekly_hours;
block=1+(offer.consecutive_length==2);
assert(all(splitapply(@sum,dur,tno)<=teach.max_hours_per_week))

candidates=[];
for i=1:height(offer)
    t=tno(i);
    for j=find(locs.room_type==offer.required_room_type(i)&locs.capacity>=cl.student_count(cno(i)))'
        for s=1:31-block(i)
            v=s:s+block(i)-1;
            if times.weekday(s)~=times.weekday(v(end))||times.segment(s)~=times.segment(v(end)),continue,end
            if ~any(ismember(times.slot_id(v),split(teach.unavailable_slots(t),',')))
                candidates(end+1,:)=[i s j];
            end
        end
    end
end
need=dur./block;
schedule=zeros(0,3);
while any(need)
    a=candidates(:,1);
    b=candidates(:,2);
    num=accumarray(a,1,size(need))./need;
    num(~need)=inf;
    [~,i]=min(num);
    row=find(a==i);
    [~,best]=min(sum(b(row)==schedule(:,2)',2)+times.period(b(row))/10);
    pick=candidates(row(best),:);
    schedule=[schedule;pick];
    need(i)=need(i)-1;
    clash=tno(a)==tno(i)|cno(a)==cno(i)|candidates(:,3)==pick(3);
    cut=b<pick(2)+block(i)&b+block(a)>pick(2);
    candidates(clash&cut|~need(a),:)=[];
end

out="排课结果.xlsx";
schedule=sortrows(schedule,[3 2]);
detail={"offering_id","course_code","course_name","teacher_no","teacher_name","class_nos","slot_id","weekday_cn","period","room_no","room_name","hours"};
for row=schedule'
    i=row(1); s=row(2); j=row(3);
    u=s:s+block(i)-1;
    slot=join(times.slot_id(u),",");
    period=join(string(times.period(u)),"-");
    detail(end+1,:)={offer.offering_id(i),offer.course_code(i),subject.name(sno(i)),offer.teacher_no(i),...
        teach.name(tno(i)),offer.class_nos(i),slot,times.weekday_cn(s),...
        period,locs.room_no(j),locs.name(j),block(i)};
end
writecell(detail,out,'Sheet','排课明细','WriteMode','replacefile');
for k=1:4
    week=strings(7,6);
    week(:,1)=["period";string((1:6)')];
    week(1,2:end)=times.weekday_cn(1:6:end)';
    for row=schedule'
        p=row(1);
        if cno(p)~=k,continue,end
        for t=row(2):row(2)+block(p)-1
            week(times.period(t)+1,times.weekday(t)+1)=offer.course_code(p);
        end
    end
    writematrix(week,out,"Sheet",cl.name(k));
end
