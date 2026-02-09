
CREATE PROCEDURE [USP_SC_Get_UserApprovalTxn]
 --=============================================
-- Author		: Aravindhan
-- Create date	: 02-Sep-2022
-- Description	: Get all additional Comp txn 
-- EXEC USP_SC_Get_UserApprovalTxn 'aravindhan@rangam.com'
-- =============================================
@UserEmail VARCHAR(50) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
		StatusID
  FROM [dbo].[UserApprovalTxn] UAT WITH(NOLOCK)
  INNER JOIN Usermaster UM ON UM.UserID = UAT.UserID
  WHERE Um.UserEmail = @UserEmail
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

