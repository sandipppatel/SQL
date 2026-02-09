
CREATE PROCEDURE [Beta_Usp_Career_GetAll_SkillAutoComplete]
/*
Author		: Apeksha Patel 
Updated NO  :22-March-2019
Description : Retrive the [Beta_Usp_Career_GetAll_SkillAutoComplete] 
Parameters	: Exec Beta_Usp_Career_GetAll_SkillAutoComplete '.net'
They need starting with not contains word.
*/
	@SkillName varchar(500)=NULL
AS
BEGIN
	BEGIN TRY
		IF(@SkillName is not null and @SkillName<>'')
			BEGIN
				SELECT TOP 50 SkillID,SkillName 
				FROM SkillMaster WITH (NOLOCK) 
				WHERE SkillName like @SkillName+'%'
				ORDER BY SkillName		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT SkillID,SkillName 
				FROM SkillMaster WITH (NOLOCK)
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

