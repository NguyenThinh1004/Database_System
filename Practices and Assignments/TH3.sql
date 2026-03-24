CREATE DATABASE QuanLyBanHang;

CREATE TABLE LoaiHang (
    IDLoaiHang INT PRIMARY KEY IDENTITY(1,1),
    TenLoaiHang NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(500)
);

CREATE TABLE NhaCungCap (
    IDNhaCungCap INT PRIMARY KEY IDENTITY(1,1),
    TenCongTy NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(255),
    SoDienThoai VARCHAR(20),
    Website VARCHAR(100),
    ConGiaoDich BIT DEFAULT 0
);

CREATE TABLE SanPham (
    IDSanPham INT PRIMARY KEY IDENTITY(1,1),
    TenSP NVARCHAR(100) NOT NULL,
    IDNhaCungCap INT NOT NULL,
    IDLoaiHang INT NOT NULL,
    DonGiaNhap MONEY,
    SoLuongCon INT NOT NULL CHECK (SoLuongCon >= 0),
    SoLuongChoCungCap INT,
    MoTa NVARCHAR(500),
    NgungBan BIT DEFAULT 0,     -- Discontinued (Ngừng Bán - 0: Không, 1: Có)
    FOREIGN KEY (IDNhaCungCap) REFERENCES NhaCungCap(IDNhaCungCap),
    FOREIGN KEY (IDLoaiHang) REFERENCES LoaiHang(IDLoaiHang),
);

CREATE TABLE KhachHang (
    IDKhachHang INT PRIMARY KEY IDENTITY(1,1),
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    DiaChi NVARCHAR(255),
    Email VARCHAR(100),
    SoDienThoai VARCHAR(20)
);

CREATE TABLE NhanVien (
    IDNhanVien INT PRIMARY KEY IDENTITY(1,1),
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    GioiTinh NVARCHAR(10),
    NgayBatDauLam DATE NOT NULL,
    DiaChi NVARCHAR(255),
    Email VARCHAR(100),
    SoDienThoai VARCHAR(20)
);

CREATE TABLE CtyGiaoHang (
    IDCty INT PRIMARY KEY IDENTITY(1,1),
    TenCongTy NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(20),
    DiaChi NVARCHAR(255)
);

CREATE TABLE DonHang (
    IDDonHang INT PRIMARY KEY IDENTITY(1,1),
    IDKhachHang INT NOT NULL,
    IDNhanVien INT NOT NULL,
    NgayDatHang DATE NOT NULL,
    NgayGiaoHang DATE,
    NgayYeuCauChuyen DATE,
    IDCtyGiaoHang INT,
    DiaChiGiaoHang NVARCHAR(255),
    FOREIGN KEY (IDKhachHang) REFERENCES KhachHang(IDKhachHang),
    FOREIGN KEY (IDNhanVien) REFERENCES NhanVien(IDNhanVien),
    FOREIGN KEY (IDCtyGiaoHang) REFERENCES CtyGiaoHang(IDCty),
);

CREATE TABLE SP_DonHang (
    IDDonHang INT NOT NULL,
    IDSanPham INT NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaBan MONEY NOT NULL,
    TyLeGiamGia DECIMAL(4,2) DEFAULT 0 CHECK (TyLeGiamGia >= 0 AND TyLeGiamGia <= 1),
    PRIMARY KEY (IDDonHang, IDSanPham),
    FOREIGN KEY (IDDonHang) REFERENCES DonHang(IDDonHang),
    FOREIGN KEY (IDSanPham) REFERENCES SanPham(IDSanPham)
);

INSERT INTO LoaiHang (TenLoaiHang, MoTa) VALUES
(N'Điện Tử', N'Điện tử, gia dụng.'),
(N'Thực Phẩm Đóng Hộp', N'Đã qua chế biến, đóng hộp.'),
(N'Đồ Uống', N'Giải khát, rượu, bia.'),
(N'Thời Trang', N'Quần áo, giày dép, phụ kiện.');

INSERT INTO NhaCungCap (TenCongTy, DiaChi, SoDienThoai, Website, ConGiaoDich) VALUES
(N'Công ty Điện', N'TP.HCM', '0123456789', 'dien.com', 0),
(N'Thực Phẩm', N'Đà Nẵng', '0999999999', 'thucpham.vn', 0),
(N'Bia Hà Nội', N'Hà Nội', '0111111111', 'bia.com.vn', 0);

INSERT INTO SanPham (TenSP, IDNhaCungCap, IDLoaiHang, DonGiaNhap, SoLuongCon, SoLuongChoCungCap, MoTa, NgungBan) VALUES
(N'Tivi', 1, 1, 15000.00, 50, 10, N'Tivi thông minh', 0),
(N'Nước Khoáng', 2, 3, 400.00, 500, 50, N'Nước uống đóng chai', 0),
(N'Cá Hộp', 2, 2, 1800.00, 200, 20, N'Cá đóng hộp', 0),
(N'Áo Thun', 1, 4, 8000.00, 150, 30, N'Áo thun cotton', 0);

INSERT INTO KhachHang (HoTen, GioiTinh, DiaChi, Email, SoDienThoai) VALUES
(N'Nguyễn A', N'Nam', N'Hà Nội', 'tai@email.com', '0901111222'),
(N'Trần B', N'Nữ', N'TP.HCM', 'hoa@email.com', '0902222333'),
(N'Lê C', N'Nam', N'Đà Nẵng', 'anh@email.com', '0903333444');

INSERT INTO NhanVien (HoTen, NgaySinh, GioiTinh, NgayBatDauLam, DiaChi, Email, SoDienThoai) VALUES
(N'Văn D', '1995-05-10', N'Nam', '2020-01-15', N'Hà Nội', 'd@company.com', '0981234567'),
(N'Thị E', '1998-12-01', N'Nữ', '2021-03-20', N'TP.HCM', 'e@company.com', '0987654321');

INSERT INTO CtyGiaoHang (TenCongTy, SoDienThoai, DiaChi) VALUES
(N'Giao Hàng', '19001234', N'Hà Nội'),
(N'Viettel Post', '19005544', N'TP.HCM');

INSERT INTO DonHang (IDKhachHang, IDNhanVien, NgayDatHang, NgayYeuCauChuyen, IDCtyGiaoHang, DiaChiGiaoHang, NgayGiaoHang) VALUES
(1, 1, '2025-11-20', '2025-11-25', 1, N'TP.HCM', '2025-11-22'),
(2, 2, '2025-11-22', '2025-11-27', 2, N'Hà Nội', NULL);

INSERT INTO SP_DonHang (IDDonHang, IDSanPham, SoLuong, DonGiaBan, TyLeGiamGia) VALUES
(1, 1, 1, 18000.00, 0.05),
(1, 3, 10, 2000.00, 0.00),
(2, 2, 24, 500.00, 0.00),
(2, 4, 2, 1000.00, 0.10);

-- 1 Hàm trả về thành tiền 1 sản phẩm trong đơn hàng
CREATE FUNCTION f_ThanhTien (@IDDonHang INT, @IDSanPham INT)
RETURNS INT
AS
BEGIN
    DECLARE @ThanhTien INT;
    SELECT @ThanhTien = SoLuong * DonGiaBan * (1 - TyLeGiamGia)
    FROM SP_DonHang
    WHERE IDDonHang = @IDDonHang AND IDSanPham = @IDSanPham;
    RETURN ISNULL(@ThanhTien, 0);
END;

SELECT dbo.f_ThanhTien(1, 1) AS ThanhTienSanPham;

-- 2 Hàm trả về tổng tiền của một hóa đơn
CREATE FUNCTION f_TongTien (@IDDonHang INT)
RETURNS INT
AS
BEGIN
    DECLARE @TongTien INT;
    SELECT @TongTien = SUM(SoLuong * DonGiaBan * (1 - TyLeGiamGia))
    FROM SP_DonHang
    WHERE IDDonHang = @IDDonHang;
    RETURN ISNULL(@TongTien, 0);
END;

SELECT dbo.f_TongTien(1) AS TongTienHoaDon;

-- 3 Hàm trả về một bảng chi tiết các sản phẩm trong một đơn hàng
CREATE FUNCTION f_SP_DonHang (@IDDonHang INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        sp.IDSanPham,
        sp.TenSP AS TenSanPham,
        lh.TenLoaiHang,
        ncc.TenCongTy AS TenCongTyCungCap,
        sodh.SoLuong,
        sodh.DonGiaBan,
        sodh.TyLeGiamGia,
        (sodh.SoLuong * sodh.DonGiaBan * (1 - sodh.TyLeGiamGia)) AS ThanhTien
    FROM SP_DonHang sodh
    JOIN SanPham sp ON sodh.IDSanPham = sp.IDSanPham
    JOIN LoaiHang lh ON sp.IDLoaiHang = lh.IDLoaiHang
    JOIN NhaCungCap ncc ON sp.IDNhaCungCap = ncc.IDNhaCungCap
    WHERE sodh.IDDonHang = @IDDonHang
);

SELECT * FROM dbo.f_SP_DonHang(1);

-- 4 Tạo View hiển thị thông tin mặt hàng trong đơn hàng
CREATE VIEW v_ChiTietDonHang
AS
SELECT
    sodh.IDDonHang,
    sp.IDSanPham,
    sp.TenSP AS TenSanPham,
    lh.TenLoaiHang,
    ncc.TenCongTy AS TenCongTyCungCap,
    sodh.SoLuong AS SoLuongBan,
    sp.DonGiaNhap,
    sodh.DonGiaBan,
    sodh.TyLeGiamGia,
    (sodh.SoLuong * sodh.DonGiaBan * (1 - sodh.TyLeGiamGia)) AS ThanhTienBan,
    (
        (sodh.SoLuong * sodh.DonGiaBan * (1 - sodh.TyLeGiamGia))
        -
        (sodh.SoLuong * sp.DonGiaNhap)
    ) AS TienLai
    
FROM SP_DonHang sodh
JOIN SanPham sp ON sodh.IDSanPham = sp.IDSanPham
JOIN LoaiHang lh ON sp.IDLoaiHang = lh.IDLoaiHang
JOIN NhaCungCap ncc ON sp.IDNhaCungCap = ncc.IDNhaCungCap;

SELECT * FROM v_ChiTietDonHang;

-- 7 Trigger khi thêm loại mặt hàng thì tên loại mặt hàng chưa có trong bảng
CREATE TRIGGER trg_LoaiHang
ON LoaiHang
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM LoaiHang lh
        JOIN INSERTED i ON lh.TenLoaiHang = i.TenLoaiHang
        WHERE lh.IDLoaiHang != i.IDLoaiHang
    )
    BEGIN
        PRINT N'Tên loại mặt hàng đã tồn tại'
        ROLLBACK TRANSACTION; 
        RETURN;
    END
END;

INSERT INTO LoaiHang (TenLoaiHang, MoTa) VALUES (N'Đồ Gia Dụng', N'Vật dụng gia đình');

DELETE FROM LoaiHang WHERE IDLoaiHang = 5;

SELECT * FROM LoaiHang;