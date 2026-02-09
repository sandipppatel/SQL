
CREATE PROCEDURE [Usp_SC_Get_SupportProvider_ByEmail]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-08-2023
-- Description:	Get support provider by email
-- EXEC Usp_SC_Get_SupportProvider_ByEmail 'adminJC@AnimateConsulting.com'
-- =============================================
@UserEmail VARCHAR(255) = NULL
AS
BEGIN
         BEGIN TRY  
		  SELECT TOP 1 
						um.UserID,
						um.DisplayUserName,
						Um.IsActive,
						um.UserEmail, 
						um.WorkPhone AS PhoneNumber
						
					FROM UserMaster um WITH(NOLOCK) 						 
					WHERE UserEmail = @userEmail  
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

