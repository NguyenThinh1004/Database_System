create database QLTK;

create table taikhoan (
	idtk int primary key,
	sodu money
);

begin tran ChuyenTien
update taikhoan set sodu = sodu - @tien where idtk = @idgui;
update taikhoan set sodu = sodu + @tien where idtk = @idnhan;
commit tran
end;

-- ATOMICITY (Tính nguyên tố)
-- CONSISTENCY (Tính nhất quán)
-- ISOLATION (Tính cô lập)
-- DURABILITY (Tính bền vững)

begin tran ChuyenTien
update taikhoan set sodu = sodu - @tien where idtk = @idgui;
update taikhoan set sodu = sodu + @tien where idtk = @idnhan;
if (select sodu from taikhoan where idtk = @idgui) < 0 
	begin
		rollback tran ChuyenTien
		print N'Khong du tien chuyen'
	end
else
	begin
		commit tran ChuyenTien
		print N'Giao dich thanh cong'
	end

-- VD viết 1 thủ tục đóng gói trong gdich để khi thêm SV vào 1 lớp thì đảm bảo số lượng sv của lớp <= 70
create procedure ThemSV @MaSV int, @HoTen nvarchar(50), @MaLop int
as
begin
	begin tran them
		declare @SoSV int
		select @SoSV = count(*) from SINHVIEN where MaLop = @MaLop;
		if @SoSV >= 70
			begin
				print N'Qua 70 sv'
				rollback tran
				return
			end
		insert into SINHVIEN values (@MaSV, @HoTen, @MaLop)
	end
end;