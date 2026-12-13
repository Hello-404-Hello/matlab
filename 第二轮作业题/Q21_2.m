file='排课课程数据.xlsx';
courses=readtable(file,'Sheet',1,'TextType','string');
classes=readtable(file,'Sheet',2,'TextType','string');
tinfo=readtable(file,'Sheet',3,'TextType','string');
rooms=readtable(file,'Sheet',4,'TextType','string');
slots=readtable(file,'Sheet',5,'TextType','string');
o=readtable(file,'Sheet',6,'TextType','string');

ti=zeros(height(o),1);
ci=ti;
si=ti;
for i=1:height(o)
    ti(i)=find(tinfo.teacher_no==o.teacher_no(i));
    ci(i)=find(classes.class_no==o.class_nos(i));
    si(i)=find(courses.course_code==o.course_code(i));
end
need=o.weekly_hours;
len=o.consecutive_length;
len(len==0)=1;
for j=1:height(tinfo)
    assert(sum(need(ti==j))<=tinfo.max_hours_per_week(j))
end

tasks=repelem((1:height(o))',need./len);
rng(32)
done=false;
while ~done
    tasks=tasks(randperm(length(tasks)));
    [~,p]=sort(len(tasks),'descend');
    taken=false(26,30);
    for t=1:14
        taken(t,:)=ismember(slots.slot_id,split(tinfo.unavailable_slots(t),','));
    end
    res=[];
    for i=tasks(p)'
        available=find(rooms.room_type==o.required_room_type(i)&rooms.capacity>=classes.student_count(ci(i)));
        ok=false;
        for s=randperm(30)
            k=s:s+len(i)-1;
            if k(end)>30||numel(unique(slots.segment(k)))>1||numel(unique(slots.weekday(k)))>1,continue,end
            for j=available(randperm(numel(available)))'
                a=[ti(i) 14+ci(i) 18+j];
                if ~any(taken(a,k),'all')
                    taken(a,k)=true;
                    res=[res;i s j];
                    ok=true;
                    break
                end
            end
            if ok,break,end
        end
        if ~ok,break,end
    end
    done=size(res,1)==numel(tasks);
end

out="排课结果.xlsx";
res=sortrows(res,2);
i=res(:,1);
s=res(:,2);
j=res(:,3);
slot=slots.slot_id(s);
period=string(slots.period(s));
doubleclass=len(i)>1;
slot(doubleclass)=slot(doubleclass)+","+slots.slot_id(s(doubleclass)+1);
period(doubleclass)=period(doubleclass)+"-"+string(slots.period(s(doubleclass)+1));
record=table;
record.offering_id=o.offering_id(i);
record.course_code=o.course_code(i);
record.course_name=courses.name(si(i));
record.teacher_no=o.teacher_no(i);
record.teacher_name=tinfo.name(ti(i));
record.class_nos=o.class_nos(i);
record.slot_id=slot;
record.weekday_cn=slots.weekday_cn(s);
record.period=period;
record.room_no=rooms.room_no(j);
record.room_name=rooms.name(j);
record.hours=len(i);
writetable(record,out,"Sheet","排课明细","WriteMode","replacefile");
codes=strings(30,4);
for row=res'
    n=row(1);
    codes(row(2):row(2)+len(n)-1,ci(n))=o.course_code(n);
end
for k=1:4
    page=["period" "周一" "周二" "周三" "周四" "周五";string((1:6)') reshape(codes(:,k),6,5)];
    writematrix(page,out,'Sheet',classes.name(k));
end
