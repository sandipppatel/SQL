
CREATE PROCEDURE [Beta_Usp_Get_RequirementSelectedSkills]
/*==============================================================
Author		:	Kruti Tur 
Created date:	19-08-2022
Description	:	Requirement Added Skills value and text				
Parameters	:	EXEC [dbo].[Beta_Usp_Get_RequirementSelectedSkills] 
				@RequirementID=51398 
=================================================================*/
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1                            26-Sept-2023					  Kruti tur                     ISNULL(ProcessedSkill,Skills) in select statement
------------------------------------------------------------------------------------------------------

@RequirementID int = 0
AS
BEGIN
	BEGIN TRY
	--Declare @AddedSkills varchar(255)='0';

	--SET @AddedSkills=(select top 1 SkillsAddedID from RequirementSkills RS with(nolock)
	--where RequirementID=@RequirementID and ISActive=1 and FlagID=0);
	-----As per decided solution, we have to consider active record with flag=0 to display skills in requirement page, if flag =1 then requirement description is modified.
	---- for that specific requirementID - Jeevanshu 19 Aug 2022.

	--select  @RequirementID as RequirementID, SkillSourceID as value  
	--  ,ProcessedSkill as name from [SkillSource] with(nolock) where 
	--  SkillSourceID in (SELECT DISTINCT data FROM dbo.Split( @AddedSkills,','))

	DECLARE @mx int  = 0 
	SELECT @mx  = MAX(NumberOfUpdates) from [dbo].[SkillAddedTxn] WITH(NOLOCK) WHERE RequirementID = @RequirementID	

	Select @RequirementID as RequirementID, SS.SkillSourceID as SkillSourceIDs,ISNULL(ProcessedSkill,Skills) as SkillName    
		from [dbo].[SkillAddedTxn] SA WITH(NOLOCK) 
			INNER JOIN [SkillSource] SS WITH(NOLOCK) ON SS.SkillSourceID = SA.SkillSourceID
			INNER JOIN requirementskills rk WITH(NOLOCK) ON rk.RequirementID = SA.RequirementID -- Added By Kruti 
			WHERE SA.RequirementID = @RequirementID and SA.NumberOfUpdates = @mx	
			and rk.SkillsAddedID is not null -- Added By Kruti
	   
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

