select * from SINHVIEN;
select * from DIEMSV;
select * from KHOA;
select * from LOP;

create view v1
as
select hosv, tensv, tenmh
from SINHVIEN s
join DIEMSV d on s.Masv = d.Masv
join MONHOC m on d.Mamh = m.Mamh;

select * from V1;

--Câu 1: Tạo view chứa danh sách các sv thi qua tất cả các môn ở ngay lần 1.Sử dụng view trên để lấy ra ds sv thi qua tất cả các môn ở ngay lần 1 của lớp 'TH1'
create view B1
as
select s.Masv, s.Hosv, s.Tensv
from SINHVIEN s
join DIEMSV d on s.Masv = d.Masv
where d.Diem >= 7.5 and d.Lan = 1
group by s.Masv, s.Hosv, s.Tensv;

select s.Masv, s.Hosv, s.Tensv from B1 b
join SINHVIEN s on s.Masv = b.Masv
where s.Malop = 'TH1';

select * from B1;

insert into B1 (Masv, Hosv, Tensv) values ('SV15', N'Nguyễn', N'Tùng');

--Câu 2: Viết 1 view để lấy ra danh sách sv được thi tốt nghiệp( tuổi <=25, điểm tb của các lần thi cao nhất >=6.5).View gồm msv, họ tên, tuổi, điểm tb 
--.sử dụng view trên để lấy ra ds sv được làm tốt nghiệp của lớp th1
alter view B2
as
select s.Masv, s.Hosv, s.Tensv, year(getdate()) - year(Nssv) as Tuoi, avg(t.DiemCaoNhat) as DiemTB
from SINHVIEN s
join (
	select Masv, max(Diem) as DiemCaoNhat
    from DIEMSV
    group by Masv
    ) t on s.Masv = t.Masv
group by s.Masv, s.Hosv, s.Tensv, s.Nssv
having year(getdate()) - year(Nssv) <= 25 and avg(t.DiemCaoNhat) >= 6.5;

select b.Masv, b.Hosv, b.Tensv, b.Tuoi, b.DiemTB from B2 b
join SINHVIEN s on s.Masv = b.Masv
where s.Malop = 'TH1';

--Câu 3: viết 1 view để lấy ra ds sv nhận hobo LVK của mỗi khoa. Mỗi khoa 2 sv đạt dtb thi lần 1 cao nhất
create view B3
as
select k.Makh, s.Masv, AVG(d.Diem) as DiemTB
from SINHVIEN s
join LOP l on s.Malop = l.Malop
join KHOA k on l.Makh = k.Makh
join DIEMSV d on s.Masv = d.Masv
where d.Lan = 1
group by k.Makh, s.Masv
ORDER BY AVG(d.Diem) DESC;