
CREATE PROCEDURE [Usp_SC_GetAll_JobTitleAutoComplete]
/*
Author		: Haresh 
Updated NO  : 06/17/2022
Description : Retrive the [Usp_SC_GetAll_JobTitleAutoComplete] 
They need starting with not contains word.
*/
	@JobTitle varchar(500)=NULL
AS
BEGIN
	BEGIN TRY
		IF(@JobTitle is not null and @JobTitle<>'')
			BEGIN
				SELECT TOP 100 JobTitleID,JobTitleText 
				FROM JobTitleMaster WITH (NOLOCK) 
				WHERE JobTitleText like @JobTitle+'%'
				ORDER BY JobTitleText		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT JobTitleID,JobTitleText 
				FROM JobTitleMaster WITH (NOLOCK)
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

