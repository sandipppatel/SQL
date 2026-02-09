
CREATE PROCEDURE[Usp_SC_IU_GetUsersDetailsForAdminLogin]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 24-03-2022
-- Description	: GetUserDetailsForAdminLogin
-- 	Parameters	: Exec [Usp_SC_IU_GetUsersDetailsForAdminLogin] 110
-- =============================================
@ClientID INT
AS
     BEGIN
         BEGIN TRY
		        
			SELECT um.*,rm.RoleName from UserMaster um WITH(NOLOCK) 
			INNER JOIN ClientUserTxn cut WITH(NOLOCK) 
				ON um.UserID = cut.UserID 
			INNER JOIN RoleMaster rm WITH(NOLOCK) 
				ON rm.RoleID =um.RoleID
			WHERE cut.ClientID =@ClientID                   
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

