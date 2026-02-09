CREATE PROCEDURE [Usp_AI_VerifyClient]
/*
Author		:	Anugrah Shrivastava
Created ON.	:	23-Mar-2023
Description :	get details for client if exists
*/
	@ClientKey varchar(100),
	@ClientSecret varchar(100)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
          SELECT TOP 1 * FROM [AIClientApiKey] WITH(NOLOCK)
          WHERE ClientKey = @ClientKey AND ClientSecret = @ClientSecret AND IsActive = 1
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

