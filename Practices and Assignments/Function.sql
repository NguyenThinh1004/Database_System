-- Ham tra ve so lg sv thi qua 1 mon bat ky (1 lan thi diem > 4 la thi qua)
create function func1 (@mamh nvarchar(5))
return int as
begin
	declare @x int;
	select @x = count(t.masv) from SINHVIEN sv
	join (
		select masv, mamh, max(diem) as maxdiem
		from DIEMSV
		group by Masv, Mamh
		having max(maxdiem) > 4;
		) t on sv.masv = t.masv
	group by sv.masv, t.Mamh

select * from SINHVIEN sv join DIEMSV d on sv.masv = d.masv;
select * from DIEMSV;

-- Bai 1:
CREATE FUNCTION FUNC2()
RETURNS FLOAT
AS BEGIN
    DECLARE @TuoiTB FLOAT;

    SELECT @TuoiTB = AVG(DATEDIFF(YEAR, NgaySinh, GETDATE()) 
                        - CASE 
                            WHEN DATEADD(YEAR, DATEDIFF(YEAR, NgaySinh, GETDATE()), NgaySinh) > GETDATE() 
                                THEN 1 
                            ELSE 0 
                          END)
    FROM SinhVien;

    RETURN @TuoiTB;
END;

SELECT dbo.FUNC2()

ALTER TABLE SINHVIEN
ADD NgaySinh DATE NOT NULL DEFAULT '2000-01-01';

UPDATE SINHVIEN SET NgaySinh = N'2004-01-01' WHERE Masv IN ('SV01', 'SV03');
UPDATE SINHVIEN SET NgaySinh = N'2006-01-01' WHERE Masv IN ('SV02', 'SV05');


-- Bai 2;
