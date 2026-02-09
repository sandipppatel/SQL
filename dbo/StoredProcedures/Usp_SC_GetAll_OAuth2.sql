
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 01-08-2022
-- Description:	Get OAuth2 Data
-- EXEC Usp_SC_GetAll_OAuth2 6446
/* History
------------------------------------------------
Name		Date		Description
Suchit		16-09-22	UserId dynamic
*/
-- =============================================
CREATE PROCEDURE [Usp_SC_GetAll_OAuth2]
@UserID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			OA.OAuth2IdentityID
			,OA.UserID
			,OA.FirstName
			,OA.LastName
			,OA.Email
			,OA.Provider
			,OA.Picture
			,OA.AuthIdentity
			,OA.CreatedBy
			,OA.CreatedDate
		FROM OAuth2Identity OA WITH(NOLOCK)
		WHERE UserID = @UserID
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

