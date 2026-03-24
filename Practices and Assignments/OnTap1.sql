create database QuanLySinhVien;

create table Khoa (
    MaKhoa int primary key identity,
    TenKhoa nvarchar(50),
    SoCanBo int
);

create table Lop (
    MaLop int primary key identity,
    TenLop nvarchar(50),
    MaKhoa int,
    foreign key (MaKhoa) references Khoa(MaKhoa)
);

create table SinhVien (
    MaSV int primary key identity,
    Hoten nvarchar(100),
    GioiTinh nvarchar(10) CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    NgaySinh date,
    MaLop int,
    HocBong float,
    Tinh nvarchar(50),
    foreign key (MaLop) references Lop(MaLop)
);

create table MonHoc (
    MaMH int primary key identity,
    TenMH nvarchar(50),
    SoTinChi int
);

create table KetQua (
    MaSV int,
    MaMH int,
    DiemThi float,
    primary key (MaSV, MaMH),
    foreign key (MaSV) references SinhVien(MaSV),
    foreign key (MaMH) references MonHoc(MaMH)
);

INSERT INTO Khoa (TenKhoa, SoCanBo)
VALUES
(N'Công nghệ thông tin', 25),
(N'Kinh tế', 18),
(N'Cơ khí', 20);

INSERT INTO Lop (TenLop, MaKhoa)
VALUES
(N'CNTT01', 1),
(N'CNTT02', 1),
(N'KT01', 2),
(N'CK01', 3);

INSERT INTO SinhVien (HoTen, GioiTinh, NgaySinh, MaLop, HocBong, Tinh)
VALUES
(N'Nguyễn Văn An', N'Nam', '2003-05-12', 1, 1500000, N'Hà Nội'),
(N'Trần Thị Bình', N'Nữ', '2003-08-20', 1, 2000000, N'Hải Phòng'),
(N'Lê Văn Cường', N'Nam', '2002-11-02', 2, 1000000, N'Nam Định'),
(N'Phạm Thị Dung', N'Nữ', '2003-03-15', 3, NULL, N'Hà Nam');

INSERT INTO MonHoc (TenMH, SoTinChi)
VALUES
(N'Cơ sở dữ liệu', 3),
(N'Lập trình C#', 4),
(N'Mạng máy tính', 3);

INSERT INTO KetQua (MaSV, MaMH, DiemThi)
VALUES
(1, 1, 8.5),
(1, 2, 7.8),
(2, 1, 9.0),
(2, 3, 8.2),
(3, 2, 6.9),
(4, 1, 7.5);

select * from Khoa;
select * from Lop;
select * from SinhVien;
select * from MonHoc;
select * from KetQua;

/*
--Biến cục bộ
declare @TenBien [as] KieuDuLieu;
declare @HoTen nvarchar(50);

--Gán giá trị
set @HoTen = GiaTri;
select @HoTen = GiaTri;

print @Hoten;
print cast(@Tuoi as nvarchar(50));

--Ký tự đại diện
_ : Một ký tự đơn
% : Một chuỗi
[] : Một ký tự đơn trong phạm vi VD: '[LN]' : chữ là L hoặc N
[^] : Một ký tự đơn không trong phạm vi

Tìm sv có chứa chữ cái đầu là L hoặc N, và chữ cái thứ 3 không phải là u.
select * from SinhVien where HoTen = '[LN]_[^u]%'

--Hàm
sum(), min(), max(), avg(), count(), square(), sqrt()
upper(), lower(), len(), round()
getdate(), day(), month(), year()
cast(), convert()

--if else
if DieuKien
    Lenh / KhoiLenh
else
    Lenh / KhoiLenh

KhoiLenh: begin
              ...
          end;

--while
while DienKien
    Lenh / KhoiLenh
    [break/continue]

--cursor
declare X cursor
dynamic scroll
for
    select * from SinhVien

open X;
declare @SoSV = int;
set @SoSV = 0;
fetch first from X
while (@@FETCH_STATUS = 0)
begin
    set @SoSV = @SoSV + 1
    fetch next from X
end;
print N'So sinh vien ' + cast(@SoSV as nvarchar(10));

close X;
deallocate X;
*/

-- 11 Viết câu lệnh truy vấn trả về MaSV, HoTen, Tuoi của các sinh viên trong bảng sinh viên
select MaSV, HoTen, (year(getdate()) - year(NgaySinh)) as Tuoi from SinhVien;

-- 12 Cập nhật bảng SinhVien để chuyển tất cả các bạn sinh viên có tên là 'Anh' từ lớp ‘57TH03’ sang lớp ‘57TH04’
declare @LopCu nvarchar(50), @LopMoi nvarchar(50), @SoLuongChuyen int;

select @LopCu = MaLop from Lop where TenLop = 'CNTT01';
select @LopMoi = MaLop from Lop where TenLop = 'CNTT02';

update SinhVien set MaLop = @LopMoi where MaLop = @LopCu;

set @SoLuongChuyen = @@ROWCOUNT;

print N'Có ' + CAST(@SoLuongChuyen as nvarchar(50)) + N' bạn chuyển lớp';

update SinhVien set MaLop = 1 where MaSV = 1;
update SinhVien set MaLop = 1 where MaSV = 2;

-- 
declare X cursor
dynamic scroll
for
    select MaSV, HoTen, GioiTinh from SinhVien;

open X;
declare @MaSV int, @HoTen nvarchar(50), @GioiTinh nvarchar(50)
fetch first from X into @MaSV, @Hoten, @GioiTinh
while (@@FETCH_STATUS = 0)
begin
    print cast(@MaSV as nvarchar(10)) + @HoTen + @GioiTinh;
    fetch next from X into @MaSV, @Hoten, @GioiTinh
end;

close X;
deallocate X;

-- 13 Viết thủ tục lưu trữ hiển thị danh sách sinh viên của một lớp nào đó
create procedure P1
@MaLop int
as
begin
    select * from SinhVien where MaLop = @MaLop;
end;

execute P1 1;

-- 14 Viết thủ tục lưu trữ trả về tổng số sinh viên của một khoa nào đó.
create procedure P2
@TenLop nvarchar(10)
as
begin
    select * from SinhVien
    join Lop on SinhVien.MaLop = Lop.MaLop
    where Lop.TenLop = @TenLop;
end;

execute P2 'CNTT01';

-- 15 Viết hàm trả về điểm trung bình của một sinh viên nào đấy với MSSV là tham số đầu vào của hàm
create procedure P3
@TenKhoa nvarchar(50), @SoSV int output
as
begin
    select @SoSV = count(MaSV) from SinhVien
    join Lop on SinhVien.MaLop = Lop.MaLop
    join Khoa on Lop.MaKhoa = Khoa.MaKhoa
    where TenKhoa = @TenKhoa;
end;

declare @SoSVCNTT int;
execute P3 N'Công nghệ thông tin', @SoSVCNTT output;
print N'Số sv khoa CNTT: ' + cast(@SoSVCNTT as char(4));

--
create function F1(@TenMon nvarchar(50))
returns int
as
begin
    declare @SL int;
    select @SL = count(MaSV) from MonHoc
    join KetQua on MonHoc.MaMH = KetQua.MaMH
    where MonHoc.TenMH = @TenMon;
    return @SL
end;

print dbo.F1(N'Cơ sở dữ liệu')

--
create function F2(@MaSV int)
returns float
as
begin
    declare @DTB float;
    select @DTB = sum(DiemThi * SoTinChi)/sum(SoTinChi) from KetQua
    join MonHoc on KetQua.MaMH = MonHoc.MaMH
    where KetQua.MaSV = @MaSV;
    return @DTB;
end;

print dbo.F2(1)

-- 16 Viết một thủ tục đưa ra danh sách sinh viên với các thông tin. Danh sách đưa ra dưới dạng con trỏ OUTPUT
alter procedure P4
@ThongTin cursor varying output
as
begin
    set @ThongTin = cursor
    for
        select SinhVien.MaSV, HoTen, Tinh, sum(DiemThi * SoTinChi)/sum(SoTinChi) as DTB from SinhVien
        join KetQua on KetQua.MaSV = SinhVien.MaSV
        join MonHoc on KetQua.MaMH = MonHoc.MaMH
        group by SinhVien.MaSV, HoTen, Tinh;
    open @ThongTin;
end;

declare @X cursor;
declare @MaSV int, @HoTen nvarchar(50), @Tinh nvarchar(50), @DTB float;

execute P4 @ThongTin = @X output;

fetch next from @X into @MaSV, @HoTen, @Tinh, @DTB;
while (@@FETCH_STATUS = 0)
begin
    print cast(@MaSV as nvarchar(10)) + @HoTen + @Tinh + cast(@DTB as nvarchar(50));
    fetch next from @X into @MaSV, @HoTen, @Tinh, @DTB;
end;
close @X;
deallocate @X;

-- 17 Gọi thủ tục đã tạo ở câu trên, sau đó, đọc con trỏ và xử lý
declare @Y cursor
declare @MaSV2 int, @HoTen2 nvarchar(50), @Tinh2 nvarchar(50), @DTB2 float;

execute P4 @ThongTin = @Y output;

fetch next from @Y into @MaSV2, @HoTen2, @Tinh2, @DTB2;
while(@@FETCH_STATUS =0)
begin
    if @DTB2 >= 8 and @Tinh2 = N'Hà Nội'
        update SinhVien set HocBong = 200000 where MaSV = @MaSV2;
    else if @DTB2 >= 8 and @Tinh2 != N'Hà Nội'
        update SinhVien set HocBong = 300000 where MaSV = @MaSV2;
    else
        update SinhVien set HocBong = 0 where MaSV = @MaSV2;
    fetch next from @Y into @MaSV2, @HoTen2, @Tinh2, @DTB2;
end;

close @Y;
deallocate @Y;

--  Viết hàm trả về danh sách dưới dạng bảng các sinh viên của một khoa nào đấy
create function F5(@MaKhoa int)
returns @Bang table(MaSV int, HoTen nvarchar(50), MaKhoa int)
as
begin
    insert into @Bang
    select SinhVien.MaSV, SinhVien.Hoten, Lop.MaKhoa from SinhVien
    join Lop on SinhVien.MaLop = Lop.MaLop
    join khoa on Lop.MaKhoa = Khoa.MaKhoa
    where Lop.MaKhoa = @MaKhoa;
    return
end;

select * from dbo.F5(1);

-- Tạo view chứa MaKhoa, TenKhoa, SoCanBo, MaLop, TenLop, MaSV, TenSV, DiemTB
alter view V1
as
select Khoa.MaKhoa, Khoa.TenKhoa, Khoa.SoCanBo, Lop.MaLop, Lop.TenLop, SinhVien.MaSV, SinhVien.Hoten, sum(DiemThi * SoTinChi)/sum(SoTinChi) as DTB
from SinhVien
join Lop on SinhVien.MaLop = Lop.MaLop
join khoa on Lop.MaKhoa = Khoa.MaKhoa
join KetQua on KetQua.MaSV = SinhVien.MaSV
join MonHoc on KetQua.MaMH = MonHoc.MaMH
group by Khoa.MaKhoa, Khoa.TenKhoa, Khoa.SoCanBo, Lop.MaLop, Lop.TenLop, SinhVien.MaSV, SinhVien.Hoten

select * from V1;

-- Tính điểm trung bình của tất cả các sinh viên thuộc khoa Công nghệ thông tin
select SinhVien.MaSV, SinhVien.HoTen, sum(KetQua.DiemThi * MonHoc.SoTinChi)/sum(MonHoc.SoTinChi) as DTB from SinhVien
join Lop on SinhVien.MaLop = Lop.MaLop
join khoa on Lop.MaKhoa = Khoa.MaKhoa
join KetQua on KetQua.MaSV = SinhVien.MaSV
join MonHoc on KetQua.MaMH = MonHoc.MaMH
where Khoa.TenKhoa = N'Công nghệ thông tin'
group by SinhVien.MaSV, SinhVien.Hoten

select * from Khoa;
select * from Lop;
select * from SinhVien;
select * from MonHoc;
select * from KetQua;