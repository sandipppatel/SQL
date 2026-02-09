CREATE FUNCTION [dbo].[CategoryGet]
(
    @List NVARCHAR(MAX)
    ---  Add comment by sandip for testing.
)
RETURNS int
AS
begin

DECLARE @siteIds VARCHAR(255)
DECLARE @strngLen TINYINT
DECLARE @split TABLE(rowid int identity,siteId VARCHAR(255))
declare @inputStr varchar(255)
declare @ID  int
SET @siteIds= @List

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


if (@List='Accountant')
	begin
		set @ID=1
	end
	 
else if (@List='PROCEDURE WRITER')
	begin
		set @ID=9
	end
else if (@List='Technical/Engineering')
	begin
		set @ID=11
	end

else if (@List='Admin/Clerical')
	begin
		set @ID=2
	end
else if (@List='Government jobs')
	begin
		set @ID=26
	end
else if (@List='Resort Jobs')
	begin
		set @ID=6
	end
else if (@List='Airline Jobs' OR @List='Buyer')
	begin
		set @ID=24
	end
else if (@List='Automotive jobs' OR @List='Factory Jobs')
	begin
		set @ID=11
	end
else if (@List='Category Manager' OR  @List='Fulltime Jobs' or  @List='Trainer' or @List='Union Temp' or @List='')
	begin
		set @ID=21
	end
	
	
else
	begin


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
				--select * from categorymaster where categoryname like @result
				
				select @countResult=count(0) from categorymaster where categoryname like @result
				if (@countResult>0)
					begin
						select top 1 @ID=categoryID from categorymaster where categoryname like @result 
						set @i=@max
					end
				set @i=@i+1
				
			end
			
	end
return @ID
end

GO

