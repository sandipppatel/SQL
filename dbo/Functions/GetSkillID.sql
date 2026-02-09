CREATE FUNCTION [dbo].[GetSkillID]
(
    @SID varchar(4000)
)
RETURNS int
AS
begin

Declare @CID int 

	if (@SID is null)
		begin
			set @CID=0
		end
	else
		begin
			select top 1 @CID=SkillID from SkillMaster where SkillName like '%'+ @SID +'%'
		end
	return @CID
end

GO

