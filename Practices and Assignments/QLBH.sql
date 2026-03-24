CREATE DATABASE QLBH;

USE QLBH;

CREATE TABLE KhachHang (
    IDKhachHang INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(50),
    GioiTinh NVARCHAR(15) CHECK (GioiTinh IN (N'Nam', N'Nữ')),
    DiaChi NVARCHAR(50),
    Email VARCHAR(50) UNIQUE CHECK (Email LIKE '%@%'),
    SoDienThoai VARCHAR(15)
);

CREATE TABLE SanPham (
    IDSanPham INT PRIMARY KEY,
    TenSP NVARCHAR(50),
    MoTa NVARCHAR(50),
    DonGia DECIMAL
);

CREATE TABLE DonHang (
    IDDonHang INT PRIMARY KEY,
    IDKhachHang INT,
    NgayDatHang DATE,
    TongTien DECIMAL,

    FOREIGN KEY (IDKhachHang) REFERENCES KhachHang(IDKhachHang) ON DELETE CASCADE
);

CREATE TABLE SP_DonHang (
    IDDonHang INT,
    IDSanPham INT,
    SoLuong INT,
    ThanhTien DECIMAL,

    PRIMARY KEY (IDDonHang, IDSanPham),

    FOREIGN KEY (IDDonHang) REFERENCES DonHang(IDDonHang),
    FOREIGN KEY (IDSanPham) REFERENCES SanPham(IdSanPham)
);

INSERT INTO KhachHang(HoTen, GioiTinh, DiaChi, Email, SoDienThoai) VALUES
(N'Nguyễn Văn A', N'Nam', N'Hà Nội', 'a@gmail.com', '0987654321'),
(N'Trần Thị B', N'Nữ', N'Hồ Chí Minh', 'b@yahoo.com', '0123456789'),
(N'Lê Văn C', N'Nam', N'Đà Nẵng', 'c@hotmail.com', '0903030303'),
(N'Phạm Thị D', N'Nữ', N'Hải Phòng', 'd@gmail.com', '0104040404'),
(N'Hoàng Văn E', N'Nam', N'Cần Thơ', 'e@gmail.com', '0905050505');

INSERT INTO SanPham(IdSanPham, TenSP, MoTa, DonGia) VALUES
(1, N'Điện thoại A1', N'RAM 4GB', 300),
(2, N'Điện thoại B2', N'RAM 8GB', 500),
(3, N'Laptop C3', N'i5, 8GB', 1500),
(4, N'Laptop D4', N'i7, 16GB', 2500),
(5, N'Tai nghe E5', N'Trùm tai', 100);

INSERT INTO DonHang(IDDonHang, IDKhachHang, NgayDatHang, TongTien) VALUES
(1, 1, '2025-01-10', 0),
(2, 2, '2025-01-12', 0),
(3, 3, '2025-02-05', 0),
(4, 4, '2025-02-18', 0),
(5, 5, '2025-03-01', 0),
(6, 1, '2025-01-25', 0);

INSERT INTO SP_DonHang(IDDonHang, IDSanPham, SoLuong, ThanhTien) VALUES
(1, 1, 2, 0),
(1, 5, 1, 0),
(2, 2, 1, 0),
(2, 5, 2, 0),
(3, 3, 1, 0),
(3, 5, 3, 0),
(4, 4, 1, 0),
(4, 1, 1, 0),
(5, 2, 2, 0),
(5, 5, 4, 0),
(6, 2, 2, 0),
(6, 5, 2, 0);

SELECT * FROM KhachHang;
SELECT * FROM SanPham;
SELECT * FROM DonHang;
SELECT * FROM SP_DonHang;

DROP TABLE SP_DonHang, DonHang, SanPham, KhachHang;

-- a. Cập nhật trường ThanhTien cho bảng SP_DonHang bằng SoLuong*DonGia
UPDATE SP_DonHang
SET ThanhTien = SoLuong * DonGia
FROM SP_DonHang
JOIN SanPham ON SP_DonHang.IDSanPham = SanPham.IdSanPham;

-- b. Cập nhật trường TongTien trong bảng DonGia bằng tổng Thành tiền của tất cả các sản phẩn trong đơn hàng 
UPDATE DonHang
SET TongTien = (
    SELECT SUM(ThanhTien)
    FROM SP_DonHang
    WHERE SP_DonHang.IDDonHang = DonHang.IDDonHang
);

-- c. Viết câu lệnh trích ra phần tên khách hàng từ trường HoTen


-- d. Sử dụng con trỏ để in ra thông tin các đơn hàng (IDDonHang, NgayDatHang, Tong Tien) của khách hàng có tên là ‘Nguyễn Văn A’
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT DonHang.IDDonHang, DonHang.NgayDatHang, DonHang.TongTien
    FROM DonHang
    JOIN KhachHang ON DonHang.IDKhachHang = KhachHang.IDKhachHang
    WHERE KhachHang.HoTen = N'Nguyễn Văn A';

OPEN X;

DECLARE @IDDonHang INT;
DECLARE @NgayDatHang DATE;
DECLARE @TongTien DECIMAL;

FETCH NEXT FROM X INTO @IDDonHang, @NgayDatHang, @TongTien;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT N'Đơn hàng: ' + CAST(@IDDonHang AS NVARCHAR(10)) + ' ' + CAST(@NgayDatHang AS NVARCHAR(20)) + ' ' + CAST(@TongTien AS NVARCHAR(20));
    FETCH NEXT FROM X INTO @IDDonHang, @NgayDatHang, @TongTien;
END

CLOSE X;
DEALLOCATE X;

-- e. Sử dụng con trỏ để in ra tổng số tiền mà khách hàng ‘Nguyễn Văn A’ đã trả cho tất cả các đơn hang
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT SUM(TongTien) AS TongTienHang
    FROM DonHang
    JOIN KhachHang ON DonHang.IDKhachHang = KhachHang.IDKhachHang
    WHERE HoTen = N'Nguyễn Văn A';

OPEN X;

DECLARE @TongTienHang INT;

FETCH NEXT FROM X INTO @TongTienHang
PRINT N'Tổng tiền A đã trả: ' + CAST(@TongTienHang AS NVARCHAR(10));

CLOSE X;
DEALLOCATE X;

-- In ra IDKhachHang, Hoten, SoLuong Đơn hàng, Tổng số tiền của tất cả khách hàng, với khách hàng chưa từng đặt hàng thì in ra 'Khách ... chưa từng đặt'
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT KhachHang.IDKhachHang, KhachHang.HoTen, Count(IDDonHang) as SoDonHang, SUM(DonHang.TongTien) as TongSoTien
    FROM KhachHang
    JOIN DonHang ON DonHang.IDKhachHang = KhachHang.IDKhachHang
    GROUP BY KhachHang.IDKhachHang, KhachHang.HoTen;

    --SELECT *
    --FROM KhachHang
    --JOIN DonHang ON DonHang.IDKhachHang = KhachHang.IDKhachHang

OPEN X;

DECLARE @ID INT;
DECLARE @Ten NVARCHAR(50);
DECLARE @SLDon INT;
DECLARE @Tien DECIMAL;

FETCH NEXT FROM X INTO @ID, @Ten, @SLDon, @Tien;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT N'Khách hàng ' + CAST(@ID AS NVARCHAR(10)) + ' ' + @Ten + ' ' + CAST(@SLDon AS NVARCHAR(10)) + ' ' + CAST(@Tien AS NVARCHAR(20));
    FETCH NEXT FROM X INTO @ID, @Ten, @SLDon, @Tien;
END

CLOSE X;
DEALLOCATE X;