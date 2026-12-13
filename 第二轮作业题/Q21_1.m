file="排课课程数据.xlsx";
sub=readtable(file,"Sheet","课程","TextType","string");
cls=readtable(file,"Sheet","班级","TextType","string");
staff=readtable(file,"Sheet","教师","TextType","string");
room=readtable(file,"Sheet","教室","TextType","string");
time=readtable(file,"Sheet","时间片","TextType","string");
plan=readtable(file,"Sheet","开课计划","TextType","string");

[~,teacher]=ismember(plan.teacher_no,staff.teacher_no);
[~,group]=ismember(plan.class_nos,cls.class_no);
[~,course]=ismember(plan.course_code,sub.course_code);
hours=plan.weekly_hours;
span=max(1,plan.consecutive_length);
assert(all(accumarray(teacher,hours)<=staff.max_hours_per_week))

[~,order]=sortrows([plan.priority,-span,-hours]);
busy=false(height(staff),30);
for j=1:height(staff)
    busy(j,:)=ismember(time.slot_id,split(string(staff.unavailable_slots(j)),','));
end
used=false(8,30);
week=zeros(4,30);
list=[];
for i=order'
    g=group(i);
    t=teacher(i);
    rooms=find(room.capacity>=cls.student_count(g)&room.room_type==plan.required_room_type(i));
    for h=1:span(i):hours(i)
        low=inf;
        for s=1:31-span(i)
            u=s:s+span(i)-1;
            if time.weekday(s)~=time.weekday(u(end))||time.segment(s)~=time.segment(u(end)),continue,end
            if any(busy(t,u)|week(g,u)>0),continue,end
            a=rooms(~any(used(rooms,u),2));
            if isempty(a),continue,end
            day=week(g,time.weekday==time.weekday(s));
            value=20*any(day==i)+nnz(day)+s/100;
            if value<low
                low=value;
                where=a(1);
                when=u;
            end
        end
        assert(isfinite(low))
        busy(t,when)=true;
        week(g,when)=i;
        used(where,when)=true;
        list(end+1,:)=[i when(1) where];
    end
end

out="排课结果.xlsx";
list=sortrows(list,[1 2]);
i=list(:,1);
s=list(:,2);
j=list(:,3);
slot=time.slot_id(s);
period=string(time.period(s));
doubleclass=span(i)>1;
slot(doubleclass)=slot(doubleclass)+","+time.slot_id(s(doubleclass)+1);
period(doubleclass)=period(doubleclass)+"-"+string(time.period(s(doubleclass)+1));
record=table(plan.offering_id(i),plan.course_code(i),sub.name(course(i)),plan.teacher_no(i),...
    staff.name(teacher(i)),plan.class_nos(i),slot,time.weekday_cn(s),...
    period,room.room_no(j),room.name(j),span(i),...
    'VariableNames',split("offering_id course_code course_name teacher_no teacher_name class_nos slot_id weekday_cn period room_no room_name hours"));
writetable(record,out,"Sheet","排课明细","WriteMode","replacefile");
for g=1:height(cls)
    grid=strings(6,5);
    for k=find(group(list(:,1))==g)'
        p=list(k,1);
        q=list(k,2);
        grid(time.period(q)+(0:span(p)-1),time.weekday(q))=plan.course_code(p);
    end
    tab=array2table(grid,'VariableNames',unique(time.weekday_cn,'stable'));
    tab=addvars(tab,(1:6)','Before',1,'NewVariableNames','period');
    writetable(tab,out,'Sheet',cls.name(g));
end
