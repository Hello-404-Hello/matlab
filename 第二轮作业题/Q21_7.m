file="排课课程数据.xlsx";
read=@(i)readtable(file,"Sheet",i,"TextType","string");
offer=read("开课计划");
people=read("教师");
classes=read("班级");
subjects=read("课程");
slots=read("时间片");
rooms=read("教室");

hrs=offer.weekly_hours;
len=max(offer.consecutive_length,1);
it=double(categorical(offer.teacher_no,people.teacher_no));
isub=double(categorical(offer.course_code,subjects.course_code));
ic=double(categorical(offer.class_nos,classes.class_no));
if any(accumarray(it,hrs)>people.max_hours_per_week)
    error('教师课时超限')
end

[a,b,c]=ndgrid(1:height(offer),1:30,1:8);
a=a(:); b=b(:); c=c(:);
last=min(30,b+len(a)-1);
good=rooms.capacity(c)>=classes.student_count(ic(a))&rooms.room_type(c)==offer.required_room_type(a);
good=good&slots.weekday(b)==slots.weekday(last)&slots.segment(b)==slots.segment(last)&b+len(a)<=31;
for j=1:height(people)
    bad=split(people.unavailable_slots(j),',');
    good(it(a)==j&(ismember(slots.slot_id(b),bad)|ismember(slots.slot_id(last),bad)))=false;
end
options=[a(good) b(good) c(good)];
a=options(:,1);
b=options(:,2);
n=numel(a);
M=sparse(1:n,a,1,n,numel(hrs));
res=[it(a),ic(a)+14,options(:,3)+18];
ii=repmat((1:n)',1,3);
long=len(a)==2;
D=sparse([ii(:);reshape(ii(long,:),[],1)],[reshape(res+26*(b-1),[],1);reshape(res(long,:)+26*b(long),[],1)],1,n,780);
x=optimvar('x',n,'Type','integer','LowerBound',0,'UpperBound',1);
model=optimproblem;
model.Constraints.load=M'*x==hrs./len;
model.Constraints.conflict=D'*x<=1;
model.Objective=double(slots.period(b)==6)'*x;
sol=solve(model,'Options',optimoptions('intlinprog','Display','off'));
ans1=options(sol.x>.5,:);

out="排课结果.xlsx";
ans1=sortrows(ans1,[2 3]);
detail={"offering_id","course_code","course_name","teacher_no","teacher_name","class_nos","slot_id","weekday_cn","period","room_no","room_name","hours"};
for row=ans1'
    i=row(1); s=row(2); j=row(3);
    u=s:s+len(i)-1;
    slot=join(slots.slot_id(u),",");
    period=join(string(slots.period(u)),"-");
    detail(end+1,:)={offer.offering_id(i),offer.course_code(i),subjects.name(isub(i)),offer.teacher_no(i),...
        people.name(it(i)),offer.class_nos(i),slot,slots.weekday_cn(s),...
        period,rooms.room_no(j),rooms.name(j),len(i)};
end
writecell(detail,out,'Sheet','排课明细','WriteMode','replacefile');
pages=repmat([{'period','周一','周二','周三','周四','周五'};num2cell((1:6)') cell(6,5)],1,1,4);
for k=1:size(ans1,1)
    n=ans1(k,1);
    for u=ans1(k,2)+(0:len(n)-1)
        pages{1+slots.period(u),1+slots.weekday(u),ic(n)}=offer.course_code(n);
    end
end
for g=1:4
    writecell(pages(:,:,g),out,"Sheet",classes.name(g));
end
