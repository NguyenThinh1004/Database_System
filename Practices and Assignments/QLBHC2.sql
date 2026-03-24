-- C1: Thu tuc cap nhat ThanhTien = SoLuong * DonGia 
alter proc sp_ThanhTien
as
begin
	update SP_DonHang
	set ThanhTien = DonGia * SoLuong
	from SP_DonHang
	join SanPham on SP_DonHang.IDSanPham = SanPham.IdSanPham
end

execute sp_ThanhTien;

-- C2: Thu tuc cap nhat TongTien = Tong ThanhTien cua cac don hang
alter proc sp_TongTien
as
begin
	update DonHang
	set TongTien = (
		select sum(ThanhTien)
		from SP_DonHang
		where DonHang.IDDonHang = SP_DonHang.IDDonHang
		);
end

execute sp_TongTien;

-- C3: Thu tuc tinh thu nhap trong khoang tgian
create proc sp_ThuNhap
@NgayBatDau Date, @NgayKetThuc Date
as
begin
	select sum(TongTien) as ThuNhap
	from DonHang
	where NgayDatHang >= @NgayBatDau and NgayDatHang <= @NgayKetThuc
end

execute sp_ThuNhap '2025-01-1', '2025-02-1';

-- C4: Ham tra ve so luong da ban cua 1 sp, ten sp la tso vao
create function func_SLSP (@TenSP nvarchar(50))
returns int
as
begin
	declare @SoLuong int;

	select @SoLuong = sum(SP_DonHang.SoLuong)
	from SP_DonHang
	join SanPham on SP_DonHang.IDSanPham = SanPham.IDSanPham
	where SanPham.TenSP = @TenSP;

	return @SoLuong;
end;

select dbo.func_SLSP(N'Điện thoại A1');

select TenSP
from SanPham
where dbo.func_SLSP(TenSP) = (
	select min(dbo.func_SLSP(TenSP))
	from SanPham
);

update SanPham
set DonGia = DonGia * 0.9
where dbo.func_SLSP(TenSP) < 10;

-- C5: Ham tra ve tong tien cua 1 hoa don
create function func_TongTien (@IDDonHang int)
returns int
as
begin
	declare @TongTien decimal;

	select @TongTien = TongTien
	from DonHang
	where IDDonHang = @IDDonHang;

	return @TongTien;
end;

select IDDonHang, dbo.func_TongTien(IDDonHang)
from DonHang
where IDKhachHang = 1;

select IDKhachHang, sum(dbo.func_TongTien(IDDonhang))
from DonHang
where IDKhachHang = 1
group by IDKhachHang;

select * from DonHang;
select * from KhachHang;
select * from SanPham;
select * from SP_DonHang;