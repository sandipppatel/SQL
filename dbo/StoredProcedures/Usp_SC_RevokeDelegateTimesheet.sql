
CREATE PROCEDURE[Usp_SC_RevokeDelegateTimesheet]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 26-04-2022
-- Description:	Revoke Delegate Timesheet Access
-- =============================================
@UserID AS INT = 0,
@ApproverID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			UPDATE DelegateUserDateTxn
				SET IsActive = 0
			WHERE CreatedBy = @UserID
			AND DelegateUserID = @ApproverID;
		COMMIT TRANSACTION;
	SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

