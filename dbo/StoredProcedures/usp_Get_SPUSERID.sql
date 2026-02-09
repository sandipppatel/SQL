CREATE PROCEDURE [usp_Get_SPUSERID]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 30-06-2021
-- Description	: Get USERID based on Email. 
-- Parameters	: Exec [usp_Get_SPUSERID] NULL
-- =============================================

--Declare 
	@UserEmail Varchar(250) = NULL
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT ISNULL(UserID,0) AS UserID
		FROM UserMaster WITH(NOLOCK)
		WHERE UserEmail = @UserEmail

	SET NOCOUNT OFF;

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

