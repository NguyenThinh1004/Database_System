-- Mục đích: kiểm soát dữ liệu đầu vào hoặc tự động tính toán cập nhật dữ liệu

-- VD1: Viết 1 trigger để khi thêm 1 lớp vào bảng lớp thì trigger kích hoạt, in ra thông điệp 'Bạn đã thêm lớp thành công'
create trigger VD1
on LOP
after insert
as print N'Bạn đã thêm lớp thành công';

insert into LOP values ('KT2', 'KT');

-- VD2: delete
create trigger VD2
on LOP
after delete
as print N'Bạn đã xóa lớp thành công';

delete from LOP where Malop = 'KT2';

-- VD3: update
create trigger VD3
on LOP
after update
as print N'Bạn đã cập nhật thành công';

update LOP set Makh = 'CNTT' where Malop = 'KT2';

-- VD4:
create trigger VD4
on LOP
after insert, delete, update
as print N'Thành công';

-- VD5: 'Bạn đã thêm lớp ... thành công'
alter trigger VD5
on LOP
after insert
as
declare @tmp nvarchar(50)

declare X cursor
dynamic scroll
for
	select Malop from inserted
open X;
fetch first from X into @tmp;
while (@@FETCH_STATUS=0)
begin
    print N'Bạn đã thêm lớp ' + @tmp + ' thành công';
	fetch next from X into @tmp;
end;
close X;
deallocate X;


insert into LOP values ('KT2', 'KT'), ('KT3', 'KT');

delete from LOP where Malop = 'KT2';
delete from LOP where Malop = 'KT3';

select * from LOP;

-- VD6: Viết trigger để insert, update, delete tương ứng
create trigger VD6
on LOP
after insert, delete, update
as
if ((select Malop from inserted) is not null and (select Malop from deleted) is not null)
	print N'Bạn đã cập nhật lớp thành công';
else if ((select Malop from deleted) is not null)
	print N'Bạn đã xóa lớp thành công';
else if ((select Malop from inserted) is not null)
	print N'Bạn đã thêm lớp thành công';

-- Viết trigger để đảm bảo 1 lớp chỉ có 80 sinh viên
alter trigger VD7
on SINHVIEN
after insert, update
as
declare @malop nvarchar(50), @slsv int;

declare X cursor
dynamic scroll
for
	select Malop, count(Masv) from inserted group by Malop
open X;
fetch first from X into @malop, @slsv;
while (@@FETCH_STATUS=0)
begin
	if (@slsv > 4)
	begin
		print N'Số lượng sinh viên vượt quá 4';
		rollback tran;
	end;
	fetch first from X into @malop, @slsv;
end;
close X;
deallocate X;

--
ALTER TRIGGER VD7
ON SINHVIEN
AFTER INSERT, UPDATE
AS
BEGIN
    SELECT s.Malop
    INTO #InvalidClasses
    FROM SINHVIEN s
    INNER JOIN inserted i ON s.Malop = i.Malop -- Chỉ kiểm tra các lớp có sự thay đổi
    GROUP BY s.Malop
    HAVING COUNT(s.Masv) > 4;

    -- 2. Nếu có lớp bị vi phạm, thực hiện xóa các sinh viên vừa được thêm/cập nhật 
    --    thuộc các lớp vi phạm đó khỏi bảng SINHVIEN gốc
    IF EXISTS (SELECT 1 FROM #InvalidClasses)
    BEGIN
        
        -- Tiến hành xóa các sinh viên vừa được thêm (có trong bảng 'inserted')
        -- mà lớp của họ nằm trong danh sách các lớp bị lỗi (#InvalidClasses).
        DELETE s
        FROM SINHVIEN s
        -- Chỉ xóa những sinh viên VỪA MỚI được chèn/cập nhật
        INNER JOIN inserted i ON s.Masv = i.Masv 
        -- Chỉ xóa những sinh viên thuộc các lớp đã vi phạm quy tắc
        INNER JOIN #InvalidClasses ic ON i.Malop = ic.Malop; 

        PRINT N'Cảnh báo: Một số sinh viên đã bị từ chối do vượt quá sĩ số lớp (giới hạn là 4 sinh viên).';
    END

    -- Dọn dẹp bảng tạm
    IF OBJECT_ID('tempdb..#InvalidClasses') IS NOT NULL
        DROP TABLE #InvalidClasses;
END
GO


select * from SINHVIEN;

insert into SINHVIEN values ('SV21', N'Nguyễn Văn',  N'An', 2003, N'Hà Nội', 1, 'TH2', N'Nam', '2004-01-01');

update SINHVIEN set Malop = 'TH01' where Masv = 'SV20';

/*
Câu 1: Viết Trigger thực hiện cập nhật lại ThanhTien của bảng
SP_DonHang và TongTien của bảng DonHang mỗi khi trường
DonGia trong bảng SanPham được cập nhật
*/
CREATE TRIGGER trg_CapNhatGia
ON SanPham
AFTER UPDATE
AS
BEGIN
    IF UPDATE(DonGia)
    BEGIN
        UPDATE SP_DonHang
        SET ThanhTien = SP_DonHang.SoLuong * i.DonGia
        FROM SP_DonHang
        JOIN inserted i ON SP_DonHang.IDSanPham = i.IDSanPham;

        UPDATE DonHang
        SET TongTien = (
            SELECT SUM(ThanhTien)
            FROM SP_DonHang
            WHERE SP_DonHang.IDDonHang = DonHang.IDDonHang
        )
        WHERE IDDonHang IN (
            SELECT DISTINCT IDDonHang 
            FROM SP_DonHang 
            JOIN inserted i ON SP_DonHang.IDSanPham = i.IDSanPham
        );
    END
END;

/*
Bài 2: Viết Trigger thực hiện đảm bảo khi chèn một bản ghi vào
bảng SP_DonHang thì IDKhachHang phải tồn tại trong bảng
KhachHang và IDSanPham phải tồn tại trong bảng SanPham
*/
CREATE TRIGGER trg_KiemTraRangBuoc_SP_DonHang
ON SP_DonHang
FOR INSERT
AS
BEGIN
    IF EXISTS (
        SELECT * FROM inserted i 
        LEFT JOIN SanPham s ON i.IDSanPham = s.IDSanPham 
        WHERE s.IDSanPham IS NULL
    )
    BEGIN
        PRINT N'Lỗi: Sản phẩm không tồn tại.';
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF EXISTS (
        SELECT * FROM inserted i
        LEFT JOIN DonHang dh ON i.IDDonHang = dh.IDDonHang
        LEFT JOIN KhachHang kh ON dh.IDKhachHang = kh.IDKhachHang
        WHERE kh.IDKhachHang IS NULL
    )
    BEGIN
        PRINT N'Lỗi: Đơn hàng hoặc Khách hàng không tồn tại.';
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
/*
Bài 3: Viết Trigger thực hiện xóa các bản ghi tương ứng trong 
bảng DonHang và SP_DonHang khi xóa một khách hàng khỏi
bảng KhachHang
*/
CREATE TRIGGER trg_XoaKhachHang
ON KhachHang
INSTEAD OF DELETE
AS
BEGIN
    DELETE FROM SP_DonHang
    WHERE IDDonHang IN (
        SELECT IDDonHang 
        FROM DonHang 
        WHERE IDKhachHang IN (SELECT IDKhachHang FROM deleted)
    );

    DELETE FROM DonHang
    WHERE IDKhachHang IN (SELECT IDKhachHang FROM deleted);

    DELETE FROM KhachHang
    WHERE IDKhachHang IN (SELECT IDKhachHang FROM deleted);
END;

-- Câu 7 TH3:
CREATE TRIGGER C7
ON LoaiHang
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT * FROM inserted i
        JOIN LoaiHang l ON i.TenLoaiHang = l.TenLoaiHang
        AND i.IDLoaiHang != l.IDLoaiHang
    )
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT N'Tên loại hàng đã tồn tại';
    END
END;

INSERT INTO LoaiHang (TenLoaiHang, MoTa) VALUES (N'Đồ', N'Đồ các loại');

-- Câu 8 TH3:
CREATE TRIGGER C8
ON LoaiHang
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT * FROM inserted i
        JOIN deleted d ON i.TenLoaiHang = d.TenLoaiHang
    )
    BEGIN
        ROLLBACK TRANSACTION
        PRINT N'Bạn chưa thay đổi tên loại hàng'
        RETURN;
    END
    IF EXISTS (
        SELECT * FROM inserted i
        JOIN LoaiHang l ON i.TenLoaiHang = l.TenLoaiHang
        AND i.IDLoaiHang != l.IDLoaiHang
    )
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT N'Tên loại hàng đã tồn tại';
    END
END;

CREATE TRIGGER C8_2
ON LoaiHang
AFTER UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT * FROM inserted i
        JOIN deleted d ON i.TenLoaiHang = d.TenLoaiHang
    )
    BEGIN
        ROLLBACK TRANSACTION
        PRINT N'Bạn chưa thay đổi tên loại hàng'
        RETURN;
    END

    IF (
    SELECT COUNT(*) FROM LoaiHang l
    JOIN inserted i ON l.TenLoaiHang = i.TenLoaiHang
    ) > 1
    BEGIN
        ROLLBACK TRANSACTION
        PRINT N'Tên loại hàng đã tồn tại';
        RETURN;
    END
END;

-- Câu 9 TH3:
CREATE TRIGGER C9
ON NhaCungCap
INSTEAD OF DELETE
AS
BEGIN
    UPDATE NhaCungCap SET ConGiaoDich = 0
    WHERE IDNhaCungCap IN (
        SELECT IDNhaCungCap FROM deleted
    );

    UPDATE SanPham SET NgungBan = 0
END;

SELECT * FROM NhaCungCap;