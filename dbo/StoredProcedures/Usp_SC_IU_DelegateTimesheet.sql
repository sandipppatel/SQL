
CREATE PROCEDURE[Usp_SC_IU_DelegateTimesheet]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-04-2022
-- Description:	IU Delegate Timesheet
/*	History =============================================
	Author			Date			Description
	Suchit			20-06-2022		Tune-up
*/
-- ============================================= 
@UserID AS INT = 0,
@IsDelegateAssign AS INT = 0,
@StartDate AS DATETIME = NULL,
@EndDate AS DATETIME = NULL,
@ApproverID AS INT = 0  
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	DECLARE @ID INT= 0;
	BEGIN TRANSACTION;
	IF NOT EXISTS (SELECT 1 FROM TimesheetDelegateUserTxn WITH (NOLOCK) WHERE UserID = @UserID)
	BEGIN 
	
		INSERT INTO TimesheetDelegateUserTxn
			(UserID, DelegateUserID, IsDelegateAssign, CreatedBy, CreatedDate )
		VALUES
			(@UserID, @ApproverID, @IsDelegateAssign, @UserID, GETDATE());

		SET @ID = IDENT_CURRENT('TimesheetDelegateUserTxn');

		UPDATE DelegateUserDateTxn SET ISActive = 0 WHERE TimesheetDelegateUserTxnID = @ID;
        
		INSERT INTO DelegateUserDateTxn
			(TimesheetDelegateUserTxnID, StartDate, EndDate, CreatedBy, CreatedDate, CompanyID, ISActive, DelegateUserID)
        VALUES
			(@ID, @StartDate, @EndDate, @UserID, GETDATE(), 1, 1, @ApproverID); 
	
	END;
	ELSE
	BEGIN
		UPDATE TimesheetDelegateUserTxn
		SET	DelegateUserID = @ApproverID,
			IsDelegateAssign = @IsDelegateAssign,
			ModifiedBy = @UserID,
			ModifiedDate = GETDATE()
        WHERE UserID = @UserID;

		SET @ID = (SELECT TimesheetDelegateUserTxnID FROM TimesheetDelegateUserTxn WITH(NOLOCK) WHERE UserID = @UserID);

		UPDATE DelegateUserDateTxn SET ISActive = 0 WHERE TimesheetDelegateUserTxnID = @ID;
		
		INSERT INTO DelegateUserDateTxn
			(TimesheetDelegateUserTxnID, StartDate, EndDate, CreatedBy, CreatedDate, CompanyID, ISActive, DelegateUserID )
		VALUES
			(@ID, @StartDate, @EndDate, @UserID, GETDATE(), 1, 1, @ApproverID );
	END;	
	COMMIT TRANSACTION;
	SELECT @ID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

