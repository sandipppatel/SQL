



CREATE PROCEDURE [Beta_usp_GetAllJobTitleAutoComplete]
/*
Author		: Haresh 
Updated NO  : 10/05/2017
Description : Retrive the 
	EXEC [Beta_usp_GetAllJobTitleAutoComplete] 1,'Recruiting Coordinator'
They need starting with not contains word.
*/
	@CompanyID TINYINT=0
	,@JobTitle varchar(500)=NULL
AS
BEGIN
	BEGIN TRY
		IF(@JobTitle is not null and @JobTitle<>'')
			BEGIN
				SELECT TOP 100 JobTitleID,JobTitleText 
					FROM JobTitleMaster WITH (NOLOCK) 
						WHERE CompanyID=@CompanyID AND JobTitleText like LTRIM(RTRIM(@JobTitle))+'%'
				ORDER BY JobTitleText		
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				SELECT JobTitleID,JobTitleText 
					FROM JobTitleMaster WITH (NOLOCK)
						WHERE CompanyID=@CompanyID 
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

