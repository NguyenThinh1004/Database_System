-- 1. Tạo Database
CREATE DATABASE QLSV3;

USE QLSV3;

-- 2. Tạo bảng SINHVIEN
CREATE TABLE SINHVIEN (
    MaSV CHAR(10) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
);

-- 3. Tạo bảng MONHOC
CREATE TABLE MONHOC (
    MaMH CHAR(10) PRIMARY KEY,
    TenMH NVARCHAR(100) NOT NULL
);

-- 4. Tạo bảng DIEMTHI (Lưu chi tiết điểm thi của SV cho từng môn)
CREATE TABLE DIEMTHI (
    MaSV CHAR(10) FOREIGN KEY REFERENCES SINHVIEN(MaSV),
    MaMH CHAR(10) FOREIGN KEY REFERENCES MONHOC(MaMH),
    LanThi INT NOT NULL,
    Diem FLOAT NOT NULL,
    PRIMARY KEY (MaSV, MaMH, LanThi)
);

-- 5. Chèn dữ liệu mẫu
INSERT INTO SINHVIEN (MaSV, HoTen) VALUES
('SV001', N'Nguyễn Văn A'),
('SV002', N'Trần Thị B'),
('SV003', N'Lê Văn C'),
('SV004', N'Phạm Thị D'),
('SV005', N'Hoàng Văn E');

INSERT INTO MONHOC (MaMH, TenMH) VALUES
('CSDL', N'Cơ Sở Dữ Liệu'),
('TRR', N'Toán Rời Rạc'),
('LTW', N'Lập Trình Web');

INSERT INTO DIEMTHI (MaSV, MaMH, LanThi, Diem) VALUES
-- SV001
('SV001', 'CSDL', 1, 8.0),
('SV001', 'TRR', 1, 7.5),
('SV001', 'LTW', 1, 9.0),
-- SV002
('SV002', 'CSDL', 1, 9.5),
('SV002', 'TRR', 1, 8.8),
('SV002', 'TRR', 2, 9.0),
('SV002', 'LTW', 1, 9.8),
-- SV004
('SV004', 'CSDL', 1, 9.0),
('SV004', 'CSDL', 2, 9.5),
('SV004', 'TRR', 1, 9.5),
('SV004', 'LTW', 1, 9.2);

-- Tất cả SV có DiemTB > 8
DECLARE SV_DiemCao_Cursor CURSOR FOR
SELECT HoTen
FROM SINHVIEN
WHERE DiemTB > 8.0;

OPEN SV_DiemCao_Cursor;

PRINT '--- DANH SÁCH SINH VIÊN CÓ ĐIỂM TRUNG BÌNH > 8 ---';

FETCH NEXT FROM SV_DiemCao_Cursor INTO @HoTen;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT @HoTen;
    FETCH NEXT FROM SV_DiemCao_Cursor INTO @HoTen;
END

CLOSE SV_DiemCao_Cursor;
DEALLOCATE SV_DiemCao_Cursor;

DECLARE @HoTenSVMax NVARCHAR(100);

-- Con trỏ chỉ cần lấy HoTen của SV có DiemTB = MAX(DiemTB)
DECLARE SV_MaxDiem_Cursor CURSOR FOR
SELECT TOP 1 HoTen
FROM SINHVIEN
ORDER BY DiemTB DESC; -- Sắp xếp giảm dần và lấy 1 người đầu tiên

OPEN SV_MaxDiem_Cursor;

PRINT '';
PRINT N'SINH VIÊN CÓ ĐIỂM TRUNG BÌNH CAO NHẤT';


FETCH NEXT FROM SV_MaxDiem_Cursor INTO @HoTenSVMax;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT @HoTenSVMax;
    FETCH NEXT FROM SV_MaxDiem_Cursor INTO @HoTenSVMax;
END

CLOSE SV_MaxDiem_Cursor;
DEALLOCATE SV_MaxDiem_Cursor;

-- Sử dụng con trỏ in ra ds sinh viên đạt học bổng, nếu điểm tb thi lần 1 >=8.5, <= 9 in ra sv ... đạt học bổng đạt 1tr, nếu > 9 in ra ra sv ... đạt hb 2tr
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT s.Masv, s.HoTen ,AVG(d.Diem) AS DiemTB
    FROM SINHVIEN s
    JOIN DIEMTHI d ON s.Masv = d.Masv
    WHERE d.LanThi = 1
    GROUP BY s.Masv, s.HoTen
    HAVING AVG(d.Diem) >= 8.5;

OPEN X;

DECLARE @Masv char(10), @Hotensv nvarchar(50), @DiemTB float;
FETCH NEXT FROM X INTO @Masv, @Hotensv, @DiemTB;
PRINT N'Danh sách sinh viên đạt học bổng:';

WHILE @@FETCH_STATUS = 0
BEGIN
	if(@DiemTB>=8.5 AND @DiemTB<=9)
		print N'Sinh viên ' + @Hotensv + N' đạt học bổng 1 triệu';
	else if (@DiemTB > 9)
		print N'Sinh viên ' + @Hotensv + N' đạt học bổng 2 triệu';

	FETCH NEXT FROM X INTO @Masv, @Hotensv, @DiemTB;
END
CLOSE X;
DEALLOCATE X;

-- Them 1 truong diem tong ket vao bang sv, sd con tro cap nhat du lieu cho truong diem tong ket
-- Diem AVG = diem cao nhat trong cac lan thi chia TB
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT s.Masv, AVG(t.MaxDiem) AS DiemTB
    FROM SINHVIEN s
    JOIN (
        SELECT Masv, Mamh, MAX(Diem) AS MaxDiem
        FROM DIEMTHI
        GROUP BY Masv, Mamh
    ) t ON s.Masv = t.Masv
    GROUP BY s.Masv

OPEN X;

DECLARE @Masvtk char(10), @DiemTK float;
FETCH NEXT FROM X INTO @Masvtk, @DiemTK;
WHILE (@@FETCH_STATUS=0)
BEGIN
    UPDATE SINHVIEN SET DienTK = @DiemTK WHERE MaSV = @Masvtk;
    FETCH NEXT FROM X INTO @Masvtk, @DiemTK;
END
CLOSE X;
DEALLOCATE X;

ALTER TABLE SINHVIEN ADD DienTK float;
SELECT * FROM SINHVIEN;

-- In ra sinh vien thi lai mon hoc nao (Thi lai khi diem tat ca lan thi <4)
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT s.Masv, t.Mamh
    FROM SINHVIEN s
    JOIN (
        SELECT Masv, Mamh
        FROM DIEMTHI
        WHERE Diem >=4
        GROUP BY Masv, Mamh
    ) t ON s.Masv = t.Masv
    GROUP BY s.Masv

OPEN X;