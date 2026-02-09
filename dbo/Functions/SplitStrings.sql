CREATE FUNCTION [dbo].[SplitStrings]
(
    @List NVARCHAR(MAX)
    
)
RETURNS int
AS
begin

DECLARE @siteIds VARCHAR(255)
DECLARE @strngLen TINYINT
DECLARE @split TABLE(rowid int identity,siteId VARCHAR(255))
declare @inputStr varchar(255)
declare @jobTitleID  int

--declare @list varchar(50)
--set @List='sr. jr. Business Analyst IS IO'
set @List=replace(@List,'Sr.','')
set @List=replace(@List,'Jr.','')
set @list=RTRIM(LTRIM(@list)) 
--select @list

SET @siteIds =@List--Sr. Business Analyst IS IO

--insert into @split
--select @inputStr

SET @strngLen = CHARINDEX(' ', @siteIds)

WHILE CHARINDEX(' ', @siteIds) > 0
BEGIN
	SET @strngLen = CHARINDEX(' ', @siteIds);
	
	INSERT INTO @split
	SELECT SUBSTRING(@siteIds,1,@strngLen - 1);
	
	SET @siteIds = SUBSTRING(@siteIds, @strngLen + 1, LEN(@siteIds));
END

INSERT INTO @split
SELECT @siteIds

declare @i int
declare @max int
declare @len int
declare @mySiteId varchar(255)
declare @previous int 
declare @result  varchar(255)

select @len=count(0) from @split
select @max=count(0) from @split

set @i=0


while (@i<=@max)
	begin
		set @previous=@i
		select @result=reverse(stuff(reverse(
						(SELECT  STUFF(( SELECT  siteid +' '
						FROM @split  
						where rowid between 1 and @len- @previous
						FOR 
							XML PATH('')), 1, 0,'')) 
						),1,1,''))

		set @result='%' +@result +'%'
		declare @countResult int
		select @countResult=count(0) from JobTitleMaster where JobTitleText like @result 
		if (@countResult>0)
			begin
				
				;with Temp (jobtitleID,sublength,jobtitletext)
						 as
						  (SELECT jobtitleID,
							LEN(REPLACE(jobtitletext, @result, '')) as sublength,
							jobtitletext FROM jobtitlemaster
						  WHERE  jobtitletext like  @result 
						  
						  )
						 --select  * from temp order by sublength
				
				
				select top 1 @jobTitleID=jobTitleID from temp order by sublength
				set @i=@max
			end
		set @i=@i+1
		
	end
	
	return @jobTitleID
end

GO

