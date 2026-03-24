-- t2 chuyển 30 từ tk2 sang tk1
begin tran
set tran isolation level serializable
update TaiKhoan set Sodu = Sodu - 30 where ID = 2
waitfor delay '00:00:10'
update TaiKhoan set Sodu = Sodu + 30 where ID = 1
commit tran;