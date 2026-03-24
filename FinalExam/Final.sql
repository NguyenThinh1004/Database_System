create database BenhVien

-- 1. Bảng Khoa
CREATE TABLE Khoa (
    MaKhoa VARCHAR(10) PRIMARY KEY,
    TenKhoa NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15)
);

-- 2. Bảng Bác sĩ (Thuộc Khoa)
CREATE TABLE BacSi (
    MaBS VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    ChuyenMon NVARCHAR(100),
    MaKhoa VARCHAR(10) FOREIGN KEY REFERENCES Khoa(MaKhoa)
);

-- 3. Bảng Bệnh nhân
CREATE TABLE BenhNhan (
    MaBN VARCHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    GioiTinh NVARCHAR(5),
    DiaChi NVARCHAR(200),
    SoDienThoai VARCHAR(15),
    CONSTRAINT CHK_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác'))
);

-- 4. Bảng Phòng bệnh (Thuộc Khoa)
CREATE TABLE PhongBenh (
    MaPhong VARCHAR(10) PRIMARY KEY,
    TenPhong NVARCHAR(50),
    LoaiPhong NVARCHAR(50),
    GiaPhong DECIMAL(18, 2),
    SucChua int,
    MaKhoa VARCHAR(10) FOREIGN KEY REFERENCES Khoa(MaKhoa),
    CONSTRAINT CHK_LoaiPhong CHECK (LoaiPhong IN (N'VIP', N'Thường', N'Dịch vụ'))
);

-- 5. Bảng Thuốc
CREATE TABLE Thuoc (
    MaThuoc VARCHAR(10) PRIMARY KEY,
    TenThuoc NVARCHAR(100) NOT NULL,
    DonViTinh NVARCHAR(20),
    GiaThuoc DECIMAL(18, 2),
    SoLuongTon INT,
    CONSTRAINT CHK_GiaThuoc CHECK (GiaThuoc >= 0),
    CONSTRAINT CHK_SoLuongTon CHECK (SoLuongTon >= 0)
);

-- 6. Bảng Phiếu Khám (Kết nối BN và BS)
CREATE TABLE PhieuKham (
    MaPK VARCHAR(10) PRIMARY KEY,
    MaBN VARCHAR(10) FOREIGN KEY REFERENCES BenhNhan(MaBN),
    MaBS VARCHAR(10) FOREIGN KEY REFERENCES BacSi(MaBS),
    NgayKham DATETIME DEFAULT GETDATE(),
    ChuanDoan NVARCHAR(250),
    PhiKham DECIMAL(18, 2)
);

-- 7. Bảng Chi tiết đơn thuốc (Dựa trên Phiếu khám)
CREATE TABLE ChiTietDonThuoc (
    MaPK VARCHAR(10) FOREIGN KEY REFERENCES PhieuKham(MaPK),
    MaThuoc VARCHAR(10) FOREIGN KEY REFERENCES Thuoc(MaThuoc),
    SoLuong INT,
    LieuDung NVARCHAR(200),
    PRIMARY KEY (MaPK, MaThuoc)
);

-- 8. Bảng Nhập viện (Theo dõi BN ở phòng nào)
CREATE TABLE NhapVien (
    MaNVien VARCHAR(10) PRIMARY KEY,
    MaBN VARCHAR(10) FOREIGN KEY REFERENCES BenhNhan(MaBN),
    MaPhong VARCHAR(10) FOREIGN KEY REFERENCES PhongBenh(MaPhong),
    NgayNhap DATETIME,
    NgayRa DATETIME NULL,
    CONSTRAINT CHK_NgayRaNgayNhap CHECK (NgayRa >= NgayNhap)
);

-- 9. Bảng Hóa đơn
CREATE TABLE HoaDon (
    MaHD VARCHAR(10) PRIMARY KEY,
    MaPK VARCHAR(10) FOREIGN KEY REFERENCES PhieuKham(MaPK),
    NgayLap DATETIME,
    TongTien DECIMAL(18, 2),
    TrangThai NVARCHAR(50), -- Đã thanh toán / Chưa thanh toán
    CONSTRAINT CHK_TrangThai CHECK (TrangThai IN (N'Đã thanh toán', N'Chưa thanh toán'))
);

-- 10. Bảng Nhật ký hệ thống (Để làm Trigger ghi log)
CREATE TABLE HeThong_Log (
    LogID INT IDENTITY PRIMARY KEY,
    TenBang NVARCHAR(50),
    HanhDong NVARCHAR(50), -- INSERT, UPDATE, DELETE
    NoiDung NVARCHAR(MAX),
    NgayTao DATETIME DEFAULT GETDATE(),
    NguoiThucHien NVARCHAR(100)
);

DELETE FROM HeThong_Log;
DELETE FROM HoaDon;
DELETE FROM ChiTietDonThuoc;
DELETE FROM NhapVien;
DELETE FROM PhieuKham;
DELETE FROM PhongBenh;
DELETE FROM Thuoc;
DELETE FROM BenhNhan;
DELETE FROM BacSi;
DELETE FROM Khoa;

INSERT INTO Khoa (MaKhoa, TenKhoa, SoDienThoai) VALUES 
('K01', N'Khoa Nội', '0281234567'),
('K02', N'Khoa Ngoại', '0281234568'),
('K03', N'Khoa Nhi', '0281234569');

INSERT INTO BacSi (MaBS, HoTen, ChuyenMon, MaKhoa) VALUES 
('BS01', N'Nguyễn Văn An', N'Nội tổng quát', 'K01'),
('BS02', N'Trần Thị Bình', N'Tim mạch', 'K01'),
('BS03', N'Lê Văn Cường', N'Ngoại tổng quát', 'K02'),
('BS04', N'Phạm Thị Dung', N'Nhi khoa', 'K03');

INSERT INTO BenhNhan (MaBN, HoTen, NgaySinh, GioiTinh, DiaChi, SoDienThoai) VALUES 
('BN01', N'Phạm Văn Dũng', '1990-05-15', N'Nam', N'123 Nguyễn Huệ, Q1, TP.HCM', '0901234567'),
('BN02', N'Ngô Thị Em', '1985-08-20', N'Nữ', N'456 Lê Lợi, Q3, TP.HCM', '0901234568'),
('BN03', N'Hoàng Văn Phúc', '2000-12-01', N'Nam', N'789 Hai Bà Trưng, Q1, TP.HCM', '0901234569'),
('BN04', N'Trần Thị Giang', '1978-03-10', N'Nữ', N'321 Võ Văn Tần, Q3, TP.HCM', '0901234570'),
('BN05', N'Lý Văn Hùng', '1995-11-25', N'Nam', N'654 Điện Biên Phủ, Q. Bình Thạnh', '0901234571');

INSERT INTO PhongBenh (MaPhong, TenPhong, LoaiPhong, GiaPhong, SucChua, MaKhoa) VALUES 
('P101', N'Phòng 101', N'Thường', 200000, 4, 'K01'),
('P102', N'Phòng 102', N'Thường', 200000, 4, 'K01'),
('P201', N'Phòng 201', N'Dịch vụ', 500000, 2, 'K01'),
('P301', N'Phòng VIP 01', N'VIP', 1000000, 1, 'K02'),
('P302', N'Phòng 302', N'Thường', 250000, 4, 'K02'),
('P401', N'Phòng Nhi 01', N'Dịch vụ', 400000, 2, 'K03');

INSERT INTO Thuoc (MaThuoc, TenThuoc, DonViTinh, GiaThuoc, SoLuongTon) VALUES 
('T01', N'Paracetamol 500mg', N'Viên', 2000, 1000),
('T02', N'Amoxicillin 500mg', N'Viên', 5000, 500),
('T03', N'Vitamin C 1000mg', N'Viên', 1500, 800),
('T04', N'Omeprazol 20mg', N'Viên', 3000, 600),
('T05', N'Cetirizine 10mg', N'Viên', 2500, 400),
('T06', N'Ibuprofen 400mg', N'Viên', 3500, 350),
('T07', N'Metformin 500mg', N'Viên', 1800, 700),
('T08', N'Amlodipine 5mg', N'Viên', 4000, 300),
('T09', N'Azithromycin 250mg', N'Viên', 8000, 200),
('T10', N'Dextromethorphan 15mg', N'Viên', 2200, 450);

INSERT INTO PhieuKham (MaPK, MaBN, MaBS, NgayKham, ChuanDoan, PhiKham) VALUES 
('PK001', 'BN01', 'BS01', '2026-01-10 08:00:00', N'Cảm cúm thông thường', 150000),
('PK002', 'BN01', 'BS02', '2026-01-11 09:30:00', N'Kiểm tra tim mạch định kỳ', 200000),
('PK003', 'BN01', 'BS01', '2026-01-12 10:00:00', N'Tái khám cảm cúm, hồi phục tốt', 100000),
('PK004', 'BN02', 'BS01', '2026-01-10 14:00:00', N'Viêm họng cấp tính', 150000),
('PK005', 'BN02', 'BS03', '2026-01-11 15:30:00', N'Đau bụng vùng thượng vị', 180000),
('PK006', 'BN03', 'BS02', '2026-01-12 08:30:00', N'Khó thở, nghi ngờ hen suyễn', 200000),
('PK007', 'BN04', 'BS04', '2026-01-12 09:00:00', N'Khám tổng quát định kỳ', 120000),
('PK008', 'BN05', 'BS01', '2026-01-12 11:00:00', N'Đau đầu kéo dài, stress', 130000);

INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK001', 'T01', 20, N'Ngày 2 lần, mỗi lần 1 viên sau ăn'),
('PK001', 'T03', 10, N'Ngày 1 lần, 1 viên buổi sáng'),
('PK001', 'T10', 15, N'Ngày 3 lần, mỗi lần 1 viên khi ho');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK002', 'T08', 30, N'Ngày 1 lần, 1 viên buổi sáng');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK003', 'T03', 10, N'Ngày 1 lần, 1 viên buổi sáng');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK004', 'T02', 21, N'Ngày 3 lần, mỗi lần 1 viên sau ăn'),
('PK004', 'T01', 10, N'Ngày 2 lần khi sốt');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK005', 'T04', 14, N'Ngày 2 lần, mỗi lần 1 viên trước ăn 30 phút');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK006', 'T05', 10, N'Ngày 1 lần, 1 viên buổi tối');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK007', 'T03', 30, N'Ngày 1 lần, 1 viên buổi sáng');
INSERT INTO ChiTietDonThuoc (MaPK, MaThuoc, SoLuong, LieuDung) VALUES 
('PK008', 'T01', 10, N'Ngày 2 lần khi đau'),
('PK008', 'T06', 10, N'Ngày 2 lần, mỗi lần 1 viên sau ăn');

INSERT INTO NhapVien (MaNVien, MaBN, MaPhong, NgayNhap, NgayRa) VALUES 
('NV001', 'BN01', 'P201', '2026-01-11 10:00:00', '2026-01-13 09:00:00');
INSERT INTO NhapVien (MaNVien, MaBN, MaPhong, NgayNhap, NgayRa) VALUES 
('NV002', 'BN02', 'P101', '2026-01-10 15:00:00', '2026-01-12 10:00:00');
INSERT INTO NhapVien (MaNVien, MaBN, MaPhong, NgayNhap, NgayRa) VALUES 
('NV003', 'BN03', 'P301', '2026-01-12 09:00:00', NULL);
INSERT INTO NhapVien (MaNVien, MaBN, MaPhong, NgayNhap, NgayRa) VALUES 
('NV004', 'BN05', 'P102', '2026-01-12 12:00:00', '2026-01-13 08:00:00');

INSERT INTO HoaDon (MaHD, MaPK, NgayLap, TongTien, TrangThai) VALUES 
('HD001', 'PK001', '2026-01-10 11:00:00', 223000, N'Đã thanh toán'),   -- 150000 + 20*2000 + 10*1500 + 15*2200
('HD002', 'PK002', '2026-01-11 12:00:00', 320000, N'Đã thanh toán'),   -- 200000 + 30*4000
('HD003', 'PK003', '2026-01-12 11:30:00', 115000, N'Đã thanh toán'),   -- 100000 + 10*1500
('HD004', 'PK004', '2026-01-10 16:00:00', 275000, N'Đã thanh toán'),   -- 150000 + 21*5000 + 10*2000
('HD005', 'PK005', '2026-01-11 17:00:00', 222000, N'Chưa thanh toán'), -- 180000 + 14*3000
('HD006', 'PK006', '2026-01-12 10:00:00', 225000, N'Chưa thanh toán'); -- 200000 + 10*2500

INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NgayTao, NguoiThucHien) VALUES 
('PhieuKham', 'INSERT', N'Thêm phiếu khám PK001 - BN:  Phạm Văn Dũng', '2026-01-10 08:05:00', 'admin'),
('PhieuKham', 'INSERT', N'Thêm phiếu khám PK002 - BN:  Phạm Văn Dũng', '2026-01-11 09:35:00', 'admin'),
('PhieuKham', 'INSERT', N'Thêm phiếu khám PK003 - BN:  Phạm Văn Dũng', '2026-01-12 10:05:00', 'admin'),
('HoaDon', 'INSERT', N'Tạo hóa đơn HD001 - Tổng tiền: 223000 VNĐ', '2026-01-10 11:00:00', 'admin'),
('NhapVien', 'INSERT', N'Nhập viện BN01 vào phòng P201', '2026-01-11 10:00:00', 'admin'),
('NhapVien', 'UPDATE', N'Xuất viện BN01 khỏi phòng P201', '2026-01-13 09:00:00', 'admin');

-- Hàm fn_TinhTongPhiKham
CREATE OR ALTER FUNCTION fn_TinhTongPhiKham(@MaBN VARCHAR(10))
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @TongPhi DECIMAL(18,2);
    
    SELECT @TongPhi = ISNULL(SUM(PhiKham), 0)
    FROM PhieuKham
    WHERE MaBN = @MaBN;
    
    RETURN @TongPhi;
END

SELECT 'BN01' AS MaBN, dbo.fn_TinhTongPhiKham('BN01') AS TongPhiKham;
SELECT * from PhieuKham;

-- Hàm fn_LayLichSuKhamBenh
CREATE OR ALTER FUNCTION fn_LayLichSuKhamBenh(@MaBN VARCHAR(10))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        pk.MaPK,
        pk.NgayKham,
        bs.HoTen AS TenBacSi,
        bs.ChuyenMon,
        k.TenKhoa,
        pk.ChuanDoan,
        pk.PhiKham,
        dbo.fn_TinhTongPhiKham(@MaBN) AS TongPhiTatCaLanKham
    FROM PhieuKham pk
    INNER JOIN BacSi bs ON pk. MaBS = bs.MaBS
    LEFT JOIN Khoa k ON bs.MaKhoa = k.MaKhoa
    WHERE pk.MaBN = @MaBN
);

SELECT * FROM dbo.fn_LayLichSuKhamBenh('BN01');

-- View vw_DanhSachPhieuKham
CREATE OR ALTER VIEW vw_DanhSachPhieuKham
AS
SELECT 
    pk.MaPK,
    pk.NgayKham,
    bn.MaBN,
    bn.HoTen AS TenBenhNhan,
    bn.GioiTinh,
    bs.MaBS,
    bs.HoTen AS TenBacSi,
    bs.ChuyenMon,
    pk.ChuanDoan,
    pk.PhiKham
FROM PhieuKham pk
INNER JOIN BenhNhan bn ON pk.MaBN = bn.MaBN
INNER JOIN BacSi bs ON pk. MaBS = bs.MaBS;

SELECT * FROM PhieuKham;
SELECT * FROM vw_DanhSachPhieuKham ORDER BY NgayKham;

-- View vw_TongQuanBenhAn
CREATE OR ALTER VIEW vw_TongQuanBenhAn
AS
SELECT 
    bn.MaBN,
    bn.HoTen AS TenBenhNhan,
    bn.GioiTinh,
    DATEDIFF(YEAR, bn.NgaySinh, GETDATE()) AS Tuoi,
    bn.SoDienThoai,
    bn.DiaChi,
    (SELECT COUNT(*) FROM PhieuKham pk WHERE pk.MaBN = bn. MaBN) AS SoLanKham,
    (SELECT MAX(NgayKham) FROM PhieuKham pk WHERE pk. MaBN = bn.MaBN) AS LanKhamCuoi,
    (SELECT TOP 1 bs.HoTen 
     FROM PhieuKham pk 
     INNER JOIN BacSi bs ON pk.MaBS = bs.MaBS
     WHERE pk.MaBN = bn.MaBN 
     ORDER BY pk.NgayKham DESC) AS BacSiKhamGanNhat,
    dbo.fn_TinhTongPhiKham(bn.MaBN) AS TongChiPhi
FROM BenhNhan bn;

SELECT * FROM vw_TongQuanBenhAn ORDER BY SoLanKham DESC;

-- Thủ tục sp_ThemPhieuKham
CREATE OR ALTER PROCEDURE sp_ThemPhieuKham
    @MaPK VARCHAR(10), @MaBN VARCHAR(10), @MaBS VARCHAR(10),
    @ChuanDoan NVARCHAR(250), @PhiKham DECIMAL(18,2)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM PhieuKham WHERE MaPK = @MaPK)
    BEGIN
        RAISERROR(N'Mã phiếu khám đã tồn tại!', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM BenhNhan WHERE MaBN = @MaBN)
    BEGIN
        RAISERROR(N'Mã bệnh nhân không tồn tại!', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM BacSi WHERE MaBS = @MaBS)
    BEGIN
        RAISERROR(N'Mã bác sĩ không tồn tại!', 16, 1);
        RETURN;
    END

    INSERT INTO PhieuKham (MaPK, MaBN, MaBS, NgayKham, ChuanDoan, PhiKham)
    VALUES (@MaPK, @MaBN, @MaBS, GETDATE(), @ChuanDoan, @PhiKham);
    
    PRINT N'Thêm phiếu khám thành công!';
END

EXEC sp_ThemPhieuKham 'PK009', 'BN03', 'BS01', N'Khám mới', 160000;
SELECT * FROM PhieuKham WHERE MaPK = 'PK009';
EXEC sp_ThemPhieuKham 'PK009', 'BN04', 'BS02', N'Test trùng', 100000;
EXEC sp_ThemPhieuKham 'PK010', 'BN99', 'BS01', N'Test BN sai', 100000;

-- Thủ tục sp_CapNhatChuanDoan
CREATE OR ALTER PROCEDURE sp_CapNhatChuanDoan
    @MaPK VARCHAR(10), @ChuanDoanMoi NVARCHAR(250)
AS
BEGIN
    DECLARE @MaBN VARCHAR(10), @ChuanDoanCu NVARCHAR(250), @TongChiPhi DECIMAL(18,2);

    IF NOT EXISTS (SELECT 1 FROM PhieuKham WHERE MaPK = @MaPK)
    BEGIN
        RAISERROR(N'Mã phiếu khám không tồn tại!', 16, 1);
        RETURN;
    END
    
    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @MaBN = MaBN, @ChuanDoanCu = ChuanDoan FROM PhieuKham WHERE MaPK = @MaPK;

        UPDATE PhieuKham SET ChuanDoan = @ChuanDoanMoi WHERE MaPK = @MaPK;

        SET @TongChiPhi = dbo.fn_TinhTongPhiKham(@MaBN);

        INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
        VALUES ('PhieuKham', 'UPDATE', 
                N'Cập nhật PK: ' + @MaPK + 
                N'Cũ: ' + ISNULL(@ChuanDoanCu, N'NULL') + 
                N'Mới: ' + @ChuanDoanMoi +
                N'Tổng CP BN: ' + CAST(@TongChiPhi AS NVARCHAR(20)),
                SYSTEM_USER);
        
        COMMIT TRANSACTION;
        PRINT N'Cập nhật chẩn đoán thành công!';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        
        INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
        VALUES ('PhieuKham', 'UPDATE - ERROR', ERROR_MESSAGE(), SYSTEM_USER);
        
        PRINT N'Lỗi:  ' + ERROR_MESSAGE();
    END CATCH
END



-- Con trỏ Cursor_DuyetPhieuKhamTrongNgay
DECLARE @NgayKham DATE = CAST(GETDATE() AS DATE);

DECLARE @MaPK VARCHAR(10), @MaBN VARCHAR(10), @HoTenBN NVARCHAR(100),
@HoTenBS NVARCHAR(100), @ChuanDoan NVARCHAR(250), @PhiKham DECIMAL(18,2),
@TongPhiKham DECIMAL(18,2) = 0, @SoLuongPK INT = 0;

DECLARE Cursor_DuyetPhieuKhamTrongNgay CURSOR FOR
    SELECT pk.MaPK, pk.MaBN, bn.HoTen, bs.HoTen, pk.ChuanDoan, pk.PhiKham
    FROM PhieuKham pk
    INNER JOIN BenhNhan bn ON pk.MaBN = bn.MaBN
    INNER JOIN BacSi bs ON pk.MaBS = bs.MaBS
    WHERE CAST(pk.NgayKham AS DATE) = @NgayKham;

OPEN Cursor_DuyetPhieuKhamTrongNgay;
FETCH NEXT FROM Cursor_DuyetPhieuKhamTrongNgay 
INTO @MaPK, @MaBN, @HoTenBN, @HoTenBS, @ChuanDoan, @PhiKham;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Ghi log cho từng phiếu khám
    INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
    VALUES ('PhieuKham', 'CURSOR-DUYET', 
            N'PK: ' + @MaPK + N'BN: ' + @HoTenBN + N'BS: ' + @HoTenBS + 
            N'CĐ: ' + ISNULL(@ChuanDoan, N'Chưa có'),
            SYSTEM_USER);
    
    SET @TongPhiKham = @TongPhiKham + ISNULL(@PhiKham, 0);
    SET @SoLuongPK = @SoLuongPK + 1;
    
    FETCH NEXT FROM Cursor_DuyetPhieuKhamTrongNgay 
    INTO @MaPK, @MaBN, @HoTenBN, @HoTenBS, @ChuanDoan, @PhiKham;
END

CLOSE Cursor_DuyetPhieuKhamTrongNgay;
DEALLOCATE Cursor_DuyetPhieuKhamTrongNgay;

PRINT N'Ngày: ' + CONVERT(NVARCHAR(10), @NgayKham, 103);
PRINT N'Tổng số phiếu khám: ' + CAST(@SoLuongPK AS NVARCHAR(10));
PRINT N'Tổng phí khám: ' + CAST(@TongPhiKham AS NVARCHAR(20)) + N' VNĐ';

-- Con trỏ Cursor_ThongKeBacSi
DECLARE @MaBS VARCHAR(10), @HoTenBS NVARCHAR(100), @ChuyenMon NVARCHAR(100),
@SoLuotKham INT, @TongTienKham DECIMAL(18,2), @TongChiPhiBN DECIMAL(18,2);

CREATE TABLE #ThongKeBacSi (
    MaBS VARCHAR(10),
    HoTenBS NVARCHAR(100),
    ChuyenMon NVARCHAR(100),
    SoLuotKham INT,
    TongTienKham DECIMAL(18,2),
    TongChiPhiCacBN DECIMAL(18,2)
);

DECLARE Cursor_ThongKeBacSi CURSOR FOR
    SELECT MaBS, HoTen, ChuyenMon FROM BacSi;

OPEN Cursor_ThongKeBacSi;
FETCH NEXT FROM Cursor_ThongKeBacSi INTO @MaBS, @HoTenBS, @ChuyenMon;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @SoLuotKham = COUNT(*), @TongTienKham = ISNULL(SUM(PhiKham), 0)
    FROM PhieuKham WHERE MaBS = @MaBS;

    SELECT @TongChiPhiBN = ISNULL(SUM(dbo.fn_TinhTongPhiKham(MaBN)), 0)
    FROM (SELECT DISTINCT MaBN FROM PhieuKham WHERE MaBS = @MaBS) AS DSBenhNhan;
    
    INSERT INTO #ThongKeBacSi VALUES 
    (@MaBS, @HoTenBS, @ChuyenMon, @SoLuotKham, @TongTienKham, @TongChiPhiBN);
    
    FETCH NEXT FROM Cursor_ThongKeBacSi INTO @MaBS, @HoTenBS, @ChuyenMon;
END

CLOSE Cursor_ThongKeBacSi;
DEALLOCATE Cursor_ThongKeBacSi;

SELECT * FROM #ThongKeBacSi ORDER BY SoLuotKham DESC;
DROP TABLE #ThongKeBacSi;

-- Trigger trg_PhieuKham_AuditLog
CREATE OR ALTER TRIGGER trg_PhieuKham_AuditLog
ON PhieuKham
AFTER INSERT
AS
BEGIN
    DECLARE @MaPK VARCHAR(10), @MaBN VARCHAR(10), @HoTenBN NVARCHAR(100),
    @MaBS VARCHAR(10), @HoTenBS NVARCHAR(100), @ChuanDoan NVARCHAR(250),
    @PhiKham DECIMAL(18,2), @SoLuong INT = 0;

    DECLARE cur_AuditLog CURSOR FOR
        SELECT i.MaPK, i.MaBN, bn.HoTen, i.MaBS, bs.HoTen, i. ChuanDoan, i. PhiKham
        FROM inserted i
        INNER JOIN BenhNhan bn ON i.MaBN = bn.MaBN
        INNER JOIN BacSi bs ON i.MaBS = bs.MaBS;
    
    OPEN cur_AuditLog;
    FETCH NEXT FROM cur_AuditLog 
    INTO @MaPK, @MaBN, @HoTenBN, @MaBS, @HoTenBS, @ChuanDoan, @PhiKham;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
        VALUES ('PhieuKham', 'INSERT',
                N'Thêm PK: ' + @MaPK + 
                N'BN:  ' + @HoTenBN + 
                N'BS: ' + @HoTenBS +
                N'Phí: ' + CAST(ISNULL(@PhiKham, 0) AS NVARCHAR(20)),
                SYSTEM_USER);
        
        SET @SoLuong = @SoLuong + 1;
        
        FETCH NEXT FROM cur_AuditLog 
        INTO @MaPK, @MaBN, @HoTenBN, @MaBS, @HoTenBS, @ChuanDoan, @PhiKham;
    END
    
    CLOSE cur_AuditLog;
    DEALLOCATE cur_AuditLog;

    IF @SoLuong > 1
    BEGIN
        INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
        VALUES ('PhieuKham', 'BATCH INSERT SUMMARY',
                N'Tổng cộng đã thêm ' + CAST(@SoLuong AS NVARCHAR(10)) + N' phiếu khám',
                SYSTEM_USER);
    END
END

DELETE FROM HeThong_Log WHERE TenBang = 'PhieuKham';
INSERT INTO PhieuKham (MaPK, MaBN, MaBS, NgayKham, ChuanDoan, PhiKham) VALUES
('PKTR1', 'BN03', 'BS01', GETDATE(), N'Test trigger 1', 150000);
SELECT * FROM HeThong_Log WHERE TenBang = 'PhieuKham' ORDER BY NgayTao DESC;
INSERT INTO PhieuKham (MaPK, MaBN, MaBS, NgayKham, ChuanDoan, PhiKham) VALUES
('PKTR2', 'BN04', 'BS02', GETDATE(), N'Test trigger batch 1', 120000),
('PKTR3', 'BN05', 'BS03', GETDATE(), N'Test trigger batch 2', 180000);
SELECT * FROM HeThong_Log WHERE TenBang = 'PhieuKham' ORDER BY NgayTao DESC;
DELETE FROM PhieuKham WHERE MaPK IN ('PKTR1', 'PKTR2', 'PKTR3');

-- Trigger trg_PhieuKham_Validate
CREATE OR ALTER TRIGGER trg_PhieuKham_Validate
ON PhieuKham
AFTER INSERT
AS
BEGIN
    DECLARE @MaBN VARCHAR(10), @TongChiPhi DECIMAL(18,2), @SoBanGhi INT,
    @MaBSViPham VARCHAR(10), @TenBSViPham NVARCHAR(100);
    
    SELECT @SoBanGhi = COUNT(*) FROM inserted;

    IF EXISTS (
        SELECT pk.MaBS, CAST(pk.NgayKham AS DATE), COUNT(*)
        FROM PhieuKham pk
        WHERE pk.MaBS IN (SELECT MaBS FROM inserted)
          AND CAST(pk.NgayKham AS DATE) IN (SELECT CAST(NgayKham AS DATE) FROM inserted)
        GROUP BY pk.MaBS, CAST(pk. NgayKham AS DATE)
        HAVING COUNT(*) > 15
    )
    BEGIN
        SELECT TOP 1 @MaBSViPham = pk.MaBS, @TenBSViPham = bs.HoTen
        FROM PhieuKham pk
        INNER JOIN BacSi bs ON pk.MaBS = bs.MaBS
        WHERE pk.MaBS IN (SELECT MaBS FROM inserted)
        GROUP BY pk.MaBS, bs.HoTen, CAST(pk.NgayKham AS DATE)
        HAVING COUNT(*) > 15;

        INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
        VALUES ('PhieuKham', 'INSERT-REJECTED', 
                N'Từ chối:  BS ' + ISNULL(@TenBSViPham, @MaBSViPham) + N' đã khám quá 15 BN/ngày',
                SYSTEM_USER);
        
        RAISERROR(N'Bác sĩ %s đã khám quá 15 bệnh nhân trong ngày!', 16, 1, @TenBSViPham);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    SELECT TOP 1 @MaBN = MaBN FROM inserted;
    SET @TongChiPhi = dbo.fn_TinhTongPhiKham(@MaBN);
    
    INSERT INTO HeThong_Log (TenBang, HanhDong, NoiDung, NguoiThucHien)
    VALUES ('PhieuKham', 'INSERT-VALIDATED', 
            N'Đã xác nhận ' + CAST(@SoBanGhi AS NVARCHAR(10)) + N' phiếu khám' +
            N'Tổng CP BN ' + @MaBN + N':  ' + CAST(@TongChiPhi AS NVARCHAR(20)) + N' VNĐ',
            SYSTEM_USER);
END

DELETE FROM HeThong_Log WHERE TenBang = 'PhieuKham';
INSERT INTO PhieuKham (MaPK, MaBN, MaBS, NgayKham, ChuanDoan, PhiKham) VALUES
('PKVL1', 'BN01', 'BS04', GETDATE(), N'Test validate hợp lệ', 150000);
SELECT * FROM HeThong_Log WHERE HanhDong LIKE 'INSERT%' ORDER BY NgayTao DESC;
DELETE FROM PhieuKham WHERE MaPK = 'PKVL1';

SELECT * FROM HeThong_Log;