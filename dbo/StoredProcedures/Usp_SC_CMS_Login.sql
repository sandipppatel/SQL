

CREATE PROCEDURE [Usp_SC_CMS_Login]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 18-07-2022
-- Description: CMS Panel Login
-- EXEC [Usp_SC_CMS_Login] 'iam@rangam.com', '4bK3JTirSSouTt5b+wyd3A=='
-- =============================================
@UserEmail VARCHAR(255) = NULL
--@Password  VARCHAR(100) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		SELECT TOP 1 
			UM.UserID,
			UM.DisplayUserName,
			UM.IsActive,
			UM.UserEmail AS Email, 
			UM.WorkPhone AS PhoneNumber,						
			RM.RoleID,
			RM.RoleName,
			RM.CompanyUserTypeID
			,UM.PasswordHashEncoded
			,UM.Salt									
		FROM UserMaster UM WITH(NOLOCK) 
			INNER JOIN RoleMaster rm WITH(NOLOCK) ON um.RoleID = rm.RoleID						
		WHERE UM.UserEmail = @UserEmail --and UM.Password= @Password  
		AND UM.IsActive=1 AND UM.RoleID IN (49,50)
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

