
CREATE PROCEDURE [Beta_usp_IU_UserLockInformation]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 09/12/2019
-- Description	: Lock Or unlock user account 
-- =============================================
-- Add the parameters for the stored procedure here	
@UserID int =0
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
		IF(@userID<>0)
			BEGIN						 
				UPDATE UserLockInformation SET AttemptCount=0,IsLocked=0,LockedDateTime=GETDATE() WHERE UserID=@UserID
			END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

