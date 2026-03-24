create database test;

use test;

create table test (
	ID int primary key,
	NameB char(5)
);

insert into test values(1, 'a');
insert into test values(2, 'b');
insert into test values(3, 'C');

select * from test;
drop table test;

begin tran
update test set NameB = 'x'
where ID = 3;
waitfor delay '00:00:10'
rollback tran;

--
begin tran
set tran isolation level read committed
select * from test
waitfor delay '00:00:10'
select * from test
commit tran;