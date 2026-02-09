
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 01-08-2022
-- Description:	Remove OAuth2 Data
-- EXEC Usp_SC_Delete_OAuth2
-- =============================================
CREATE PROCEDURE [Usp_SC_Delete_OAuth2]
@UserID AS INT = NULL,
@Provider AS VARCHAR(250) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		DELETE 
			FROM OAuth2Identity 
			WHERE UserID = @UserID AND Provider = @Provider 
	SELECT 1;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

