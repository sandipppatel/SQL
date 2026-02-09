
CREATE PROCEDURE [Usp_SC_Get_UserByEmail]

-- =============================================
-- Author		: Aravindhan
-- Create date	: 12/23/2021
-- Description	: Check User exists in usermaster By Email
-- EXEC command : EXEC [Usp_SC_Get_UserByEmail] 'abc@email1.com'
-- =============================================	
@UserEmail VARCHAR(150) = NULL
AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             
	  IF(@UserEmail IS NOT NULL)
		BEGIN		    
		SELECT UM.UserID AS UserID, UM.UserEmail AS UserEmail, UM.DisplayUserName AS DisplayUserName
		FROM [dbo].[UserMaster] UM WITH (NOLOCK)
		WHERE UM.UserEmail = @UserEmail AND UM.IsActive = 1;			  
	 END;		
	 SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

