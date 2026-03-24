create table TaiKhoan (
	ID int primary key,
	Sodu money
);

insert into TaiKhoan values(1, 500);
insert into TaiKhoan values(2, 200);

select * from TaiKhoan;

-- t1 chuyển 20 từ tk1 -> tk2
begin tran
set tran isolation level serializable
update TaiKhoan set Sodu = Sodu - 20 where ID = 1
waitfor delay '00:00:10'
update TaiKhoan set Sodu = Sodu + 20 where ID = 2
commit tran;

-- thủ tục chuyển tiền
create proc ChuyenTien
@IDGui int, @IDNhan int, @SoTien money
as
begin
    begin try
        begin tran
            if not exists (select * from TaiKhoan where ID = @IDGui or ID = @IDNhan)
            begin
                raiserror(N'Tài khoản gửi hoặc nhận không tồn tại', 16, 1);
            end

            if (select SoDu from TaiKhoan with (updlock) where ID = @IDGui) < @SoTien
            begin
                raiserror(N'Số dư không đủ', 16, 1);
            end

            update TaiKhoan set SoDu = SoDu - @SoTien where ID = @IDGui;
            update TaiKhoan set SoDu = SoDu + @SoTien where ID = @IDNhan;
        commit tran;
        print N'Chuyển tiền thành công';
    end try
    begin catch
        rollback tran;
        print N'Lỗi: ' + error_message();
    end catch
end;