file="排课课程数据.xlsx";
op=readtable(file,"Sheet","开课计划","TextType","string");
faculty=readtable(file,"Sheet","教师","TextType","string");
students=readtable(file,"Sheet","班级","TextType","string");
catalog=readtable(file,"Sheet","课程","TextType","string");
bell=readtable(file,"Sheet","时间片","TextType","string");
halls=readtable(file,"Sheet","教室","TextType","string");

[~,tid]=ismember(op.teacher_no,faculty.teacher_no);
[~,classid]=ismember(op.class_nos,students.class_no);
[~,cid]=ismember(op.course_code,catalog.course_code);
load1=op.weekly_hours;
width=max(1,op.consecutive_length);
assert(all(accumarray(tid,load1)<=faculty.max_hours_per_week))

options=zeros(0,3);
for i=1:height(op)
    g=classid(i);
    t=tid(i);
    valid=~ismember(bell.slot_id,split(faculty.unavailable_slots(t),','));
    loc=find(halls.capacity>=students.student_count(g)&halls.room_type==op.required_room_type(i));
    for s=find(valid)'
        z=s+width(i)-1;
        if z<=height(bell)&&valid(z)&&bell.segment(z)==bell.segment(s)&&bell.weekday(z)==bell.weekday(s)
            options=[options;[repmat([i s],numel(loc),1) loc]];
        end
    end
end
n=size(options,1);
A=spalloc(780,n,6*n);
B=sparse(options(:,1),1:n,1);
for j=1:n
    i=options(j,1);
    s=options(j,2);
    rows=[tid(i) 14+classid(i) 18+options(j,3)];
    A(reshape(rows+26*((s:s+width(i)-1)'-1),[],1),j)=1;
end
cost=double(bell.segment(options(:,2))~=op.preferred_segments(options(:,1)));
x=intlinprog(cost,1:n,A,ones(780,1),B,load1./width,zeros(n,1),ones(n,1),optimoptions('intlinprog','Display','off'));
picks=options(x>.5,:);

out="排课结果.xlsx";
picks=sortrows(picks,[1 2]);
i=picks(:,1);
s=picks(:,2);
j=picks(:,3);
slot=bell.slot_id(s);
period=string(bell.period(s));
doubleclass=width(i)>1;
slot(doubleclass)=slot(doubleclass)+","+bell.slot_id(s(doubleclass)+1);
period(doubleclass)=period(doubleclass)+"-"+string(bell.period(s(doubleclass)+1));
record=table(op.offering_id(i),op.course_code(i),catalog.name(cid(i)),op.teacher_no(i),...
    faculty.name(tid(i)),op.class_nos(i),slot,bell.weekday_cn(s),...
    period,halls.room_no(j),halls.name(j),width(i),...
    'VariableNames',split("offering_id course_code course_name teacher_no teacher_name class_nos slot_id weekday_cn period room_no room_name hours"));
writetable(record,out,"Sheet","排课明细","WriteMode","replacefile");
for g=1:height(students)
    grid=strings(6,5);
    for k=find(classid(picks(:,1))==g)'
        p=picks(k,1);
        q=picks(k,2);
        grid(bell.period(q)+(0:width(p)-1),bell.weekday(q))=op.course_code(p);
    end
    tab=array2table(grid,'VariableNames',unique(bell.weekday_cn,'stable'));
    tab=addvars(tab,(1:6)','Before',1,'NewVariableNames','period');
    writetable(tab,out,'Sheet',students.name(g));
end
