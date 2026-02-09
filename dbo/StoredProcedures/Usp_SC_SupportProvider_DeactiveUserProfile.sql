
CREATE PROCEDURE[Usp_SC_SupportProvider_DeactiveUserProfile]
-- =============================================
-- Author:		Aravindhan
-- Create date: 13-Jul-2023
-- Description:	Deactive support provider Profile
-- =============================================
@UserID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY  

	IF @UserID > 0

		BEGIN
			UPDATE UserMaster SET IsActive = 0 
				Where UserID = @UserID		
		END

	SELECT @UserID;

	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

