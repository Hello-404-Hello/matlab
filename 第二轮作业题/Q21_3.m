file="排课课程数据.xlsx";
read=@(i)readtable(file,"Sheet",i,"TextType","string");
C=read("课程");
B=read("班级");
T=read("教师");
R=read("教室");
S=read("时间片");
K=read("开课计划");

hrs=K.weekly_hours;
len=max(K.consecutive_length,1);
tea=double(categorical(K.teacher_no,T.teacher_no));
ke=double(categorical(K.course_code,C.course_code));
ban=double(categorical(K.class_nos,B.class_no));
if any(accumarray(tea,hrs)>T.max_hours_per_week)
    error('教师课时超限')
end

left=hrs;
arr=zeros(0,3);
for s=[1:2:29 2:2:30]
    for g=1:4
        if any(ban(arr(:,1))==g&arr(:,2)<=s&arr(:,2)+len(arr(:,1))>s),continue,end
        ids=find(ban==g&left>0);
        [~,o]=sort(10*len(ids)+left(ids),'descend');
        for i=ids(o)'
            stop=s+len(i)-1;
            if stop>30||S.segment(s)~=S.segment(stop)||S.weekday(s)~=S.weekday(stop),continue,end
            if any(ismember(S.slot_id(s:stop),split(T.unavailable_slots(tea(i)),','))),continue,end
            ids2=arr(arr(:,2)<=stop&arr(:,2)+len(arr(:,1))>s,:);
            if any(ban(ids2(:,1))==g|tea(ids2(:,1))==tea(i)),continue,end
            j=find(R.room_type==K.required_room_type(i)&R.capacity>=B.student_count(g)&~ismember((1:8)',ids2(:,3)),1,'last');
            if isempty(j),continue,end
            arr(end+1,:)=[i s j];
            left(i)=left(i)-len(i);
            break
        end
    end
end
assert(~any(left))

out="排课结果.xlsx";
arr=sortrows(arr,[2 3]);
detail={"offering_id","course_code","course_name","teacher_no","teacher_name","class_nos","slot_id","weekday_cn","period","room_no","room_name","hours"};
for row=arr'
    i=row(1); s=row(2); j=row(3);
    u=s:s+len(i)-1;
    slot=join(S.slot_id(u),",");
    period=join(string(S.period(u)),"-");
    detail(end+1,:)={K.offering_id(i),K.course_code(i),C.name(ke(i)),K.teacher_no(i),...
        T.name(tea(i)),K.class_nos(i),slot,S.weekday_cn(s),...
        period,R.room_no(j),R.name(j),len(i)};
end
writecell(detail,out,'Sheet','排课明细','WriteMode','replacefile');
pages=repmat([{'period','周一','周二','周三','周四','周五'};num2cell((1:6)') cell(6,5)],1,1,4);
for k=1:size(arr,1)
    n=arr(k,1);
    for u=arr(k,2)+(0:len(n)-1)
        pages{1+S.period(u),1+S.weekday(u),ban(n)}=K.course_code(n);
    end
end
for g=1:4
    writecell(pages(:,:,g),out,"Sheet",B.name(g));
end
