use test;

begin tran
set tran isolation level read uncommitted
select * from test
commit tran;

begin tran
set tran isolation level read committed
select * from test
commit tran;

--
begin tran
set tran isolation level read committed
update test set NameB = 'x' where ID = 3
commit tran;