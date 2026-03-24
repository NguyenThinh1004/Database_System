CREATE PROC PR1
@MALOP CHAR(5)
AS BEGIN
IF EXISTS (SELECT * FROM SINHVIEN WHERE MALOP=@MALOP)
	SELECT HOSV, TENSV FROM SINHVIEN
	WHERE MALOP=@MALOP
ELSE PRINT 'KO CO LOP'
END;

EXECUTE PR1 'TH1';

-- Danh sach diem thi cua 1 lop trong 1 mon
CREATE PROC PR3
@LOP CHAR(5), @MON CHAR(5)
AS BEGIN
SELECT HOSV, TENSV, DIEM FROM SINHVIEN JOIN DIEMSV ON SINHVIEN.MASV = DIEMSV.MASV WHERE MALOP=@LOP AND MAMH=@MON
END;

EXECUTE PR3 'TH1', 'CSDL';

SELECT * FROM SINHVIEN;
SELECT * FROM DIEMSV;

---- Thu tuc Tra ve tham so output
-- Tra ve so luong sv 1 lop bat ky
CREATE PROC PR4
@X CHAR(5), @Y INT OUT
AS BEGIN
SELECT @Y=COUNT(MASV) FROM SINHVIEN
WHERE MALOP=@X
END;

DECLARE @SOSV INT;
EXECUTE PR4 'TH1', @SOSV OUT;
PRINT @SOSV;

---- Thu tuc co output la con tro
-- Tra ve con tro chua ho ten sv 1 lop bat ky
CREATE PROC PR5
@X CHAR(5), @Y CURSOR VARYING OUT
AS BEGIN
SET @Y=CURSOR
FOR SELECT HOSV, TENSV FROM SINHVIEN
WHERE MALOP=@X
OPEN @Y
END;

DECLARE @MYCUR CURSOR;
EXECUTE PR5 'TH1', @Y=@MYCUR OUT

FETCH NEXT FROM @MYCUR
WHILE @@FETCH_STATUS=0
	FETCH NEXT FROM @MYCUR
CLOSE @MYCUR;
DEALLOCATE @MYCUR;

-- Tra ve con tro cho biet so luong sv thi lai cua moi mon hoc (diem <4 trong tat ca lan thi) (su dung kq de in ra nhung mon hoc co so sv thi lai nhieu nhat)
CREATE PROC PR6
@Y CURSOR VARYING OUT
AS BEGIN
SET @Y=CURSOR
FOR SELECT mh.Mamh, mh.Tenmh, COUNT(DISTINCT d.Masv) AS SoSVThiLai
FROM MONHOC mh
JOIN DIEMSV d ON mh.Mamh = d.Mamh
GROUP BY mh.Mamh, mh.Tenmh
HAVING MAX(d.Diem) < 4
OPEN @Y
END;

DECLARE @MYCUR CURSOR;
EXECUTE PR6 @Y=@MYCUR OUT

DECLARE @SoSVThiLai INT, @MaxThiLai INT = 0;

FETCH NEXT FROM @MYCUR INTO @
WHILE @@FETCH_STATUS=0

FETCH NEXT FROM MonHoc_Cursor INTO @Mamh, @Tenmh;

WHILE @@FETCH_STATUS = 0
    IF @SoSVThiLai > @MaxThiLai
        SET @MaxThiLai = @SoSVThiLai;

    FETCH NEXT FROM MonHoc_Cursor INTO @Mamh, @Tenmh;
CLOSE @MYCUR;
DEALLOCATE @MYCUR;

-- Bai1: Viet thu tuc cap nhat sv cu bang masv, neu la sv moi thi them moi
CREATE PROC Sp_Update_SV
@Masv NVARCHAR(10), @Hosv NVARCHAR(50), @Tensv NVARCHAR(50), @Nssv INT, @Dcsv NVARCHAR(200), @Loptr BIT, @Malop NVARCHAR(10)
AS BEGIN
    IF EXISTS (SELECT 1 FROM SINHVIEN WHERE Masv = @Masv)
    BEGIN
        UPDATE SINHVIEN
        SET Hosv = @Hosv,
            Tensv = @Tensv,
            Nssv = @Nssv,
            Dcsv = @Dcsv,
            Loptr = @Loptr,
            Malop = @Malop
        WHERE Masv = @Masv;

        PRINT 'Da cap nhat sinh vien ' + @Masv + ' ' + @Tensv;
    END
    ELSE
    BEGIN
        INSERT INTO SINHVIEN(Masv, Hosv, Tensv, Nssv, Dcsv, Loptr, Malop)
        VALUES (@Masv, @Hosv, @Tensv, @Nssv, @Dcsv, @Loptr, @Malop);

        PRINT 'Da them moi sinh vien ' + @Masv + ' ' + @Tensv;
    END
END;

EXECUTE Sp_Update_SV 'SV10', N'Nguyễn', N'Thịnh', '2005', N'Quảng Ninh', 1, 'TH2';

DELETE FROM SINHVIEN WHERE Masv= 'SV10';

-- Bai2: Viet thu tuc lay dtb 1 mon hoc cua ca lop, cua sv nu, cua sv nam, tenmh la tham so truyen vao
CREATE PROC PR8
@TenMH NVARCHAR(100)
AS BEGIN
    DECLARE @Mamh NVARCHAR(10);

    SELECT @Mamh = Mamh FROM MONHOC WHERE Tenmh = @TenMH;

    IF @Mamh IS NULL
    BEGIN
        PRINT 'Khong tim thay mon hoc';
        RETURN;
    END

    PRINT 'Diem trung binh mon: ' + @TenMH;

    SELECT AVG(DTB) AS DTB_CaLop
    FROM (
        SELECT Masv, AVG(Diem) AS DTB
        FROM DIEMSV
        WHERE Mamh = @Mamh
        GROUP BY Masv
    ) t;

    SELECT AVG(DTB) AS DTB_Nu
    FROM (
        SELECT sv.Masv, AVG(d.Diem) AS DTB
        FROM DIEMSV d
        JOIN SINHVIEN sv ON d.Masv = sv.Masv
        WHERE d.Mamh = @Mamh AND sv.GioiTinh = N'Nữ'
        GROUP BY sv.Masv
    ) t;

    SELECT AVG(DTB) AS DTB_Nam
    FROM (
        SELECT sv.Masv, AVG(d.Diem) AS DTB
        FROM DIEMSV d
        JOIN SINHVIEN sv ON d.Masv = sv.Masv
        WHERE d.Mamh = @Mamh AND sv.GioiTinh = N'Nam'
        GROUP BY sv.Masv
    ) t;
END;

EXECUTE PR8 'CSDL';

SELECT * FROM SINHVIEN;
SELECT * FROM DIEMSV;

-- Bai3:
ALTER PROC Sp_ThongKe_NamNu
    @Cur CURSOR VARYING OUTPUT
AS
BEGIN
    SET @Cur = CURSOR FOR
    SELECT 
        mh.Mamh,
        mh.Tenmh,
        -- ĐTB NAM
        (
            SELECT AVG(DTB)
            FROM (
                SELECT sv.Masv, AVG(d.Diem) AS DTB
                FROM DIEMSV d
                JOIN SINHVIEN sv ON d.Masv = sv.Masv
                WHERE d.Mamh = mh.Mamh AND sv.GioiTinh = N'Nam'
                GROUP BY sv.Masv
            ) t
        ) AS DTB_Nam,
        -- ĐTB NỮ
        (
            SELECT AVG(DTB)
            FROM (
                SELECT sv.Masv, AVG(d.Diem) AS DTB
                FROM DIEMSV d
                JOIN SINHVIEN sv ON d.Masv = sv.Masv
                WHERE d.Mamh = mh.Mamh AND sv.GioiTinh = N'Nữ'
                GROUP BY sv.Masv
            ) t
        ) AS DTB_Nu
    FROM MONHOC mh;
OPEN @Cur;
END;

DECLARE @MyCur CURSOR;

EXECUTE Sp_ThongKe_NamNu @Cur=@MyCur OUTPUT

DECLARE @Mamh NVARCHAR(10),
        @Tenmh NVARCHAR(100),
        @Nam FLOAT,
        @Nu FLOAT;

FETCH NEXT FROM @MyCur INTO @Mamh, @Tenmh, @Nam, @Nu;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT 'Mon: ' + @Mamh + ' - ' + @Tenmh;

    IF @Nam > @Nu
        PRINT ' --> Nam hoc tot hon (DTB: ' + CAST(@Nam AS NVARCHAR(10)) + ')';
    ELSE IF @Nu > @Nam
        PRINT ' --> Nu hoc tot hon (DTB: ' + CAST(@Nu AS NVARCHAR(10)) + ')';
    ELSE
        PRINT ' --> Nam va Nu hoc ngang nhau.';

    FETCH NEXT FROM @MyCur INTO @Mamh, @Tenmh, @Nam, @Nu;
END;

CLOSE @MyCur;
DEALLOCATE @MyCur;

-- Danh sach sv bi canh bao hoc tap neu AVG < 4 (avg tinh = diem thi cao nhat trong cac lan thi)
CREATE PROC PR10
@Y CURSOR VARYING OUT
AS BEGIN
SET @Y=CURSOR
FOR SELECT sv.Masv, sv.Tensv, AVG(t.DiemCaoNhat) AS DTB_DiemCaoNhat
FROM SINHVIEN sv
JOIN (
    SELECT Masv, Mamh, MAX(Diem) AS DiemCaoNhat
    FROM DIEMSV
    GROUP BY Masv, Mamh
) t ON sv.Masv = t.Masv
GROUP BY sv.Masv, sv.Tensv
HAVING AVG(t.DiemCaoNhat) < 7.5;

OPEN @Y
END;

DECLARE @MYCUR CURSOR;
EXECUTE PR6 @Y=@MYCUR OUT

CLOSE @MYCUR;
DEALLOCATE @MYCUR;