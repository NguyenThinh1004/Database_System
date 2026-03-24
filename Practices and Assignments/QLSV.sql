CREATE TABLE KHOA (
    Makh NVARCHAR(10) PRIMARY KEY,
    Vpkh NVARCHAR(100)
);

CREATE TABLE LOP (
    Malop NVARCHAR(10) PRIMARY KEY,
    Makh NVARCHAR(10),
    FOREIGN KEY (Makh) REFERENCES KHOA(Makh)
);

CREATE TABLE SINHVIEN (
    Masv NVARCHAR(10) PRIMARY KEY,
    Hosv NVARCHAR(50),
    Tensv NVARCHAR(50),
    Nssv INT,
    Dcsv NVARCHAR(200),
    Loptr BIT DEFAULT 0,
    Malop NVARCHAR(10),
    FOREIGN KEY (Malop) REFERENCES LOP(Malop)
);

CREATE TABLE MONHOC (
    Mamh NVARCHAR(10) PRIMARY KEY,
    Tenmh NVARCHAR(100),
    LT INT,
    TH INT
);

CREATE TABLE CTHOC (
    Malop NVARCHAR(10),
    HK NVARCHAR(10),
    Mamh NVARCHAR(10),
    PRIMARY KEY (Malop, HK, Mamh),
    FOREIGN KEY (Malop) REFERENCES LOP(Malop),
    FOREIGN KEY (Mamh) REFERENCES MONHOC(Mamh)
);

CREATE TABLE DIEMSV (
    Masv NVARCHAR(10),
    Mamh NVARCHAR(10),
    Lan INT,
    Diem FLOAT,
    PRIMARY KEY (Masv, Mamh, Lan),
    FOREIGN KEY (Masv) REFERENCES SINHVIEN(Masv),
    FOREIGN KEY (Mamh) REFERENCES MONHOC(Mamh)
);

CREATE TABLE KETQUA (
    Masv NVARCHAR(10),
    Diem FLOAT,
    PRIMARY KEY (Masv, Diem),
    FOREIGN KEY (Masv) REFERENCES SINHVIEN(Masv),
);

INSERT INTO KHOA (Makh, Vpkh) VALUES ('CNTT', N'Tòa nhà A1'), ('KT',   N'Tòa nhà B2'), ('QTKD', N'Tòa nhà C3');

INSERT INTO LOP (Malop, Makh) VALUES('TH1', 'CNTT'), ('TH2', 'CNTT'), ('KT1', 'KT');

INSERT INTO MONHOC (Mamh, Tenmh, LT, TH) VALUES ('CSDL', N'Cơ sở dữ liệu', 30, 15), ('CTDL', N'Cấu trúc dữ liệu', 45, 15), ('MMT',  N'Mạng máy tính', 45, 0), ('LTHDT', N'Lập trình hướng đối tượng', 60, 30), ('KTLT', N'Kỹ thuật lập trình', 45, 30);

INSERT INTO SINHVIEN (Masv, Hosv, Tensv, Nssv, Dcsv, Loptr, Malop) VALUES
('SV01', N'Nguyễn Văn',  N'An', 2003, N'Hà Nội', 1, 'TH1'),
('SV02', N'Trần Thị',   N'Bình', 2003, N'Hà Nam', 0, 'TH1'),
('SV03', N'Phạm Minh',  N'Châu', 2002, N'Hải Phòng', 0, 'TH1'),
('SV04', N'Lê Đức',     N'Dũng', 2003, N'Nam Định', 1, 'TH2'),
('SV05', N'Hoàng Thị',  N'Hà', 2002, N'Nghệ An', 0, 'TH2'),
('SV06', N'Vũ Văn',     N'Khánh', 2003, N'Thanh Hóa', 0, 'KT1');

-- TH1 - HK1
INSERT INTO CTHOC VALUES
('TH1', 'HK1', 'KTLT'),
('TH1', 'HK1', 'CTDL'),
('TH1', 'HK1', 'CSDL');

-- TH1 - HK2
INSERT INTO CTHOC VALUES
('TH1', 'HK2', 'MMT'),
('TH1', 'HK2', 'LTHDT');

-- TH2 - HK1
INSERT INTO CTHOC VALUES
('TH2', 'HK1', 'KTLT'),
('TH2', 'HK1', 'CTDL'),
('TH2', 'HK1', 'CSDL');

-- TH2 - HK2
INSERT INTO CTHOC VALUES
('TH2', 'HK2', 'MMT'),
('TH2', 'HK2', 'LTHDT');

-- Lớp TH1 - SV01
INSERT INTO DIEMSV VALUES ('SV01', 'CSDL', 1, 8.0);
INSERT INTO DIEMSV VALUES ('SV01', 'CTDL', 1, 7.5);
INSERT INTO DIEMSV VALUES ('SV01', 'KTLT', 1, 9.0);
INSERT INTO DIEMSV VALUES ('SV01', 'MMT',  1, 6.5);
INSERT INTO DIEMSV VALUES ('SV01', 'LTHDT',1, 7.0);

-- Lớp TH1 - SV02
INSERT INTO DIEMSV VALUES ('SV02', 'CSDL', 1, 4.5);
INSERT INTO DIEMSV VALUES ('SV02', 'CSDL', 2, 6.5); -- thi lại
INSERT INTO DIEMSV VALUES ('SV02', 'CTDL', 1, 5.0);
INSERT INTO DIEMSV VALUES ('SV02', 'KTLT', 1, 7.0);
INSERT INTO DIEMSV VALUES ('SV02', 'MMT',  1, 8.0);
INSERT INTO DIEMSV VALUES ('SV02', 'LTHDT',1, 5.5);

-- Lớp TH1 - SV03
INSERT INTO DIEMSV VALUES ('SV03', 'CSDL', 1, 9.0);
INSERT INTO DIEMSV VALUES ('SV03', 'CTDL', 1, 6.0);
INSERT INTO DIEMSV VALUES ('SV03', 'KTLT', 1, 8.5);
INSERT INTO DIEMSV VALUES ('SV03', 'MMT',  1, 7.5);
INSERT INTO DIEMSV VALUES ('SV03', 'LTHDT',1, 8.0);

-- Lớp TH2 - SV04
INSERT INTO DIEMSV VALUES ('SV04', 'CSDL', 1, 6.0);
INSERT INTO DIEMSV VALUES ('SV04', 'CSDL', 2, 7.0);
INSERT INTO DIEMSV VALUES ('SV04', 'CTDL', 1, 8.0);
INSERT INTO DIEMSV VALUES ('SV04', 'KTLT', 1, 6.5);
INSERT INTO DIEMSV VALUES ('SV04', 'MMT',  1, 7.0);
INSERT INTO DIEMSV VALUES ('SV04', 'LTHDT',1, 6.5);

-- Lớp TH2 - SV05
INSERT INTO DIEMSV VALUES ('SV05', 'CSDL', 1, 8.5);
INSERT INTO DIEMSV VALUES ('SV05', 'CTDL', 1, 7.0);
INSERT INTO DIEMSV VALUES ('SV05', 'KTLT', 1, 8.0);
INSERT INTO DIEMSV VALUES ('SV05', 'MMT',  1, 6.0);
INSERT INTO DIEMSV VALUES ('SV05', 'LTHDT',1, 7.5);

-- Lớp KT1 - SV06
INSERT INTO DIEMSV VALUES ('SV06', 'KTLT', 1, 6.0);
INSERT INTO DIEMSV VALUES ('SV06', 'CTDL', 1, 5.5);
INSERT INTO DIEMSV VALUES ('SV06', 'CSDL', 1, 4.0);



-- 1) Danh sách lớp
SELECT Malop FROM LOP;

-- 2) Danh sách sinh viên lớp TH1
SELECT * FROM SINHVIEN WHERE Malop = 'TH1';

-- 3) Danh sách SV khoa CNTT
SELECT * FROM SINHVIEN s
JOIN LOP l ON s.Malop = l.Malop
JOIN KHOA k ON l.Makh = k.Makh
WHERE k.Makh = 'CNTT';

-- 4) Chương trình học của lớp TH1
SELECT * FROM CTHOC c
JOIN MONHOC m ON c.Mamh = m.Mamh
WHERE c.Malop = 'TH1';

-- 5) Điểm lần 1 môn CSDL của SV lớp TH1
SELECT s.Masv, s.Hosv, s.Tensv, d.Diem
FROM SINHVIEN s
JOIN DIEMSV d ON s.Masv = d.Masv
WHERE s.Malop = 'TH1'
  AND d.Mamh = 'CSDL'
  AND d.Lan = 1;

-- 6) Điểm trung bình lần 1 môn CTDL của lớp TH1
SELECT AVG(d.Diem) AS DiemTrungBinh_Lan1_CTDL
FROM SINHVIEN s
JOIN DIEMSV d ON s.Masv = d.Masv
WHERE s.Malop = 'TH1'
  AND d.Mamh = 'CTDL'
  AND d.Lan = 1;

-- 7) Số lượng SV của lớp TH2
SELECT COUNT(*) AS SoLuongSV
FROM SINHVIEN
WHERE Malop = 'TH2';

-- 8) Lớp TH1 phải học bao nhiêu môn trong HK1 và HK2
SELECT c.HK, COUNT(DISTINCT c.Mamh) AS SoMon
FROM CTHOC c
WHERE c.Malop = 'TH1' AND c.HK IN ('HK1','HK2')
GROUP BY c.HK;

-- 9) 3 SV đầu tiên có điểm thi lần 1 cao nhất môn CSDL


-- 10) Sĩ số từng lớp (kể cả lớp chưa có SV)
SELECT Malop, COUNT(*) AS SiSo
FROM SINHVIEN
GROUP BY Malop
ORDER BY Malop;

-- Cho biết điểm thi trung bình lần 1 của từng sinh viên
SELECT s.Masv ,AVG(d.Diem) AS DiemTrungBinh_Lan1
FROM SINHVIEN s
JOIN DIEMSV d ON s.Masv = d.Masv
WHERE s.Malop = 'TH1' AND d.Lan = 1
GROUP BY s.Masv;

-- IF ELSE
INSERT INTO SINHVIEN (Masv, Hosv, Tensv, Nssv, Dcsv, Loptr, Malop) VALUES ('SV07', N'',  N'Nguyễn Văn A', 2003, N'Hà Nội', 1, 'TH1');
INSERT INTO KETQUA VALUES ('SV07', 0.0);
INSERT INTO KETQUA VALUES ('SV07', 0.0);

declare @Diem as real;
select @Diem = AVG(Diem) from KETQUA, SINHVIEN
where KETQUA.Masv = SINHVIEN.Masv
and SINHVIEN.Tensv = N'Nguyễn Văn A';

print N'Điểm trung bình là: ' + cast(@Diem as char(4));
if (@Diem < 3.5)
    print N'Xếp loại: Không đạt'
else if (@Diem < 5.5)
    print N'Xếp loại: D'
else if (@Diem < 6.5)
    print N'Xếp loại: C'
else if (@Diem < 8)
    print N'Xếp loại: B'
else
    print N'Xếp loại: A'

-- Case
declare @Diem2 as real;
select @Diem2 = AVG(Diem) from KETQUA, SINHVIEN
where KETQUA.Masv = SINHVIEN.Masv
and SINHVIEN.Tensv = N'Nguyễn Văn A';
declare @XepLoai NVARCHAR(10);

select @XepLoai =
(CASE
    when @Diem2 < 3.5 then N'Không đạt'
    when @Diem2 < 5 then N'D'
    when @Diem2 < 6.5 then N'C'
    when @Diem2 < 8 then N'B'
    Else N'A'
End)
print @XepLoai

-- Exists
select Masv, Tensv, Ketqua =
(
    CASE
        when 3.5 <= all
        (select Diem from KETQUA
        where KETQUA.Masv = SINHVIEN.Masv)
        then N'Đã qua hết'
        else N'Còn nợ môn'
    END
)
from SINHVIEN

select * from KETQUA;

-- Lấy ví dụ và giải thích được cho các toán tử all, any, some, exists, in, between

---- Cursor
-- Khai báo con trỏ
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT MASV FROM SINHVIEN;
-- Mở con trỏ
OPEN X;
-- Xử lý các bản ghi/giá trị trong con trỏ (đếm số lượng sv)
DECLARE @DEM INT; SET @DEM=0;
FETCH FIRST FROM X;
WHILE (@@FETCH_STATUS=0)
BEGIN
    SET @DEM=@DEM-1; FETCH NEXT FROM X;
END;
PRINT @DEM;
-- Đóng và giải phóng bộ nhớ
CLOSE X;
DEALLOCATE X;

--BT1: Sử dụng biến kiểu con trỏ để in ra họ tên của những sinh viên có
--điểm trung bình > 8 sau đó cũng sử dụng con trỏ trên để in ra họ
--tên của những SV có điểm cao nhất
DECLARE X CURSOR
DYNAMIC SCROLL
FOR
    SELECT Masv, Tensv FROM SINHVIEN;

OPEN X;
