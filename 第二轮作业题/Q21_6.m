file='排课课程数据.xlsx';
P=readtable(file,'Sheet',6,'TextType','string');
F=readtable(file,'Sheet',3,'TextType','string');
G=readtable(file,'Sheet',2,'TextType','string');
A=readtable(file,'Sheet',1,'TextType','string');
S=readtable(file,'Sheet',5,'TextType','string');
R=readtable(file,'Sheet',4,'TextType','string');

tno=zeros(height(P),1);
gno=tno;
cno=tno;
for i=1:height(P)
    tno(i)=find(F.teacher_no==P.teacher_no(i));
    gno(i)=find(G.class_no==P.class_nos(i));
    cno(i)=find(A.course_code==P.course_code(i));
end
num=P.weekly_hours;
width=P.consecutive_length;
width(width==0)=1;
for j=1:height(F)
    assert(sum(num(tno==j))<=F.max_hours_per_week(j))
end

options=[];
for s=1:30
    for i=1:numel(num)
        u=s:s+width(i)-1;
        if u(end)>30||numel(unique(S.weekday(u)))>1||numel(unique(S.segment(u)))>1,continue,end
        if any(ismember(S.slot_id(u),split(F.unavailable_slots(tno(i)),','))),continue,end
        for j=1:8
            if R.room_type(j)==P.required_room_type(i)&&R.capacity(j)>=G.student_count(gno(i))
                options(end+1,:)=[i s j];
            end
        end
    end
end
todo=repelem(1:length(width),num./width);
[~,q]=sortrows([-width(todo(:)),P.priority(todo(:)),tno(todo(:))]);
todo=todo(q);
free=true(30,26);
result=zeros(numel(todo),3);
choices=cell(size(todo));
pos=1;
while pos<=numel(todo)
    i=todo(pos);
    if isempty(choices{pos})
        choices{pos}=find(options(:,1)==i);
    end
    found=false;
    for v=choices{pos}'
        if v<0,break,end
        s=options(v,2);
        rows=s:s+width(i)-1;
        cols=[tno(i),14+gno(i),18+options(v,3)];
        if all(free(rows,cols),'all')
            result(pos,:)=options(v,:);
            choices{pos}=choices{pos}(choices{pos}>v);
            if isempty(choices{pos}),choices{pos}=-1;end
            free(rows,cols)=false;
            pos=pos+1;
            found=true;
            break
        end
    end
    if ~found
        choices{pos}=[];
        pos=pos-1;
        p=result(pos,:);
        free(p(2):p(2)+width(p(1))-1,[tno(p(1)) 14+gno(p(1)) 18+p(3)])=true;
    end
end

out="排课结果.xlsx";
result=sortrows(result,2);
i=result(:,1);
s=result(:,2);
j=result(:,3);
slot=S.slot_id(s);
period=string(S.period(s));
doubleclass=width(i)>1;
slot(doubleclass)=slot(doubleclass)+","+S.slot_id(s(doubleclass)+1);
period(doubleclass)=period(doubleclass)+"-"+string(S.period(s(doubleclass)+1));
record=table;
record.offering_id=P.offering_id(i);
record.course_code=P.course_code(i);
record.course_name=A.name(cno(i));
record.teacher_no=P.teacher_no(i);
record.teacher_name=F.name(tno(i));
record.class_nos=P.class_nos(i);
record.slot_id=slot;
record.weekday_cn=S.weekday_cn(s);
record.period=period;
record.room_no=R.room_no(j);
record.room_name=R.name(j);
record.hours=width(i);
writetable(record,out,"Sheet","排课明细","WriteMode","replacefile");
codes=strings(30,4);
for row=result'
    n=row(1);
    codes(row(2):row(2)+width(n)-1,gno(n))=P.course_code(n);
end
for k=1:4
    page=["period" "周一" "周二" "周三" "周四" "周五";string((1:6)') reshape(codes(:,k),6,5)];
    writematrix(page,out,'Sheet',G.name(k));
end
