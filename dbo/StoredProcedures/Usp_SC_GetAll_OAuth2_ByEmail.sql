
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 16-09-2022
-- Description:	Get OAuth2 Data ny email
-- EXEC Usp_SC_GetAll_OAuth2_ByEmail 'xrangtester@gmail.com'
-- =============================================
CREATE PROCEDURE  [Usp_SC_GetAll_OAuth2_ByEmail]
@Email AS VARCHAR(250) = NULL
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
		WHERE OA.Email = @Email
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

