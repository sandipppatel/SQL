CREATE FUNCTION [dbo].[fn_GetSkillsStringByRequirmentID] 
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
-- Change History
-- =============================================
-- SrNo			Changed By			Date				Description
-- 1			Sandip Patel		03-Nov-2022			Added Flagid in where condition
(
 @RequirementID INT
)
RETURNS  VarChar(MAX)
AS
BEGIN
	-- Declare the return variable here
DECLARE @table TABLE (Skills nvarchar(MAX))
DECLARE @SkillSourceID Nvarchar(MAX) 
declare @skillsstr varchar(max)
set @SkillSourceID =  (SELECT  top 1 SkillsAddedID FROM [dbo].[RequirementSkills] WITH(NOLOCK) 
	WHERE [RequirementID] = @RequirementID and ISActive = 1 and flagid  = 0)  
   
     
SET @skillsstr = (SELECT STUFF((SELECT Skills + ','
		from SkillSource WITH(NOLOCK)
		WHERE SkillSourceID IN( select Data from dbo.split (@SkillSourceID,','))
           for XML PATH('')), 1,0,'') )   


	-- Return the result of the function
	RETURN @skillsstr

END

GO

