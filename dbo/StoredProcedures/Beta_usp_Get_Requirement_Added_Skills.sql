CREATE PROCEDURE [Beta_usp_Get_Requirement_Added_Skills]
/*==============================================================
Author		:	Kruti Tur 
Created date:	05-07-2022
Description	:	Requirement Added Skills value and text				
Parameters	:	EXEC [dbo].[Beta_usp_Get_Requirement_Added_Skills] 
				@AddedSkills ='177812,178072,185494,188356,1850'
================================================================
--Change History 
--Sr.No       Name               Date                     Change                     Reason 
--1)     Sunil Jadhav         2022-08-18        default value Null to '0'       coversion error.

=================================================================*/
--DECLARE
@AddedSkills varchar(255) = '0'


AS
BEGIN
	BEGIN TRY
		select  SkillSourceID as value
      ,ProcessedSkill as name from [SkillSource] where SkillSourceID in (SELECT DISTINCT data FROM dbo.Split( @AddedSkills,','))
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

