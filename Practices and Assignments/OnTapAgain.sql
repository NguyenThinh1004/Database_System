--11
select MaSV, HoTen, year(getdate()) - year(NgaySinh) as Tuoi from SinhVien;

--12
declare @LopMoi int, @LopCu int, @SoLuong int;

select @LopCu = MaLop from Lop where TenLop = N'CNTT01';
select @LopMoi = MaLop from Lop where TenLop = N'CNTT02';

update SinhVien set MaLop = @LopMoi where MaLop = @LopCu and HoTen like N'%An';

set @SoLuong = @@ROWCOUNT;

print cast(@SoLuong as nvarchar(50));

--13
create procedure P1
@MaLop int
as
begin
	select * from SinhVien where MaLop = @Malop;
end;

declare @MaLop int;
select @MaLop = MaLop from Lop where TenLop = 'CNTT01';
execute P1 @MaLop;


create procedure P12
@TenLop nvarchar(10)
as
begin
	select * from SinhVien
	join Lop on SinhVien.MaLop = Lop.MaLop
	where TenLop = @TenLop;
end;

execute P12 'CNTT01';

--14
alter procedure P2
@TenKhoa nvarchar(50), @SoSV int output
as
begin
	select @SoSV = count(SinhVien.MaSV) from SinhVien
	join Lop on SinhVien.MaLop = Lop.MaLop
	join Khoa on Lop.MaKhoa = Khoa.MaKhoa
	where Khoa.TenKhoa = @TenKhoa;
end;

declare @SoSV int;
execute P2 N'Công nghệ thông tin', @SoSV output;
print N'Có ' + cast(@SoSV as nvarchar(50)) + N' sinh viên';

--15
create function F1(@MaSV int)
returns float
as
begin
	declare @DTB float;
	select @DTB = sum(DiemThi * SoTinChi)/sum(SoTinChi) from KetQua
	join MonHoc on KetQua.MaMH = MonHoc.MaMH
	where KetQua.MaSV = @MaSV;
	return @DTB
end;

select dbo.F1(1);

--16
create procedure P5
@X cursor varying output
as
begin
	set @X = cursor
	for
		select SinhVien.MaSV, SinhVien.HoTen, SinhVien.Tinh, sum(DiemThi * SoTinChi)/sum(SoTinChi) as DTB from SinhVien
		join KetQua on SinhVien.MaSV = KetQua.MaSV
		join MonHoc on KetQua.MaMH = KetQua.MaMH
		group by SinhVien.MaSV, SinhVien.HoTen, SinhVien.Tinh;
	open @X;
end;

declare @ThongTin cursor;
declare @MaSV int, @HoTen nvarchar(50), @Tinh nvarchar(50), @DTB float;

execute P5 @X = @ThongTin output;
fetch next from @ThongTin into @MaSV, @HoTen, @Tinh, @DTB
while @@FETCH_STATUS = 0
begin
	print cast(@MaSV as nvarchar(10)) + @HoTen + @Tinh + cast(@DTB as nvarchar(10));
	fetch next from @ThongTin into @MaSV, @HoTen, @Tinh, @DTB
end;

declare @Y cursor;
execute P5 @X = @Y output;
declare @Tinh2 nvarchar(50), @DTB2 float;
fetch next into

select * from SinhVien;
select * from Lop;
select * from Khoa;
select * from KetQua;
select * from MonHoc;