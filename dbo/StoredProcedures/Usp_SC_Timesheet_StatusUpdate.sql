

CREATE PROCEDURE [Usp_SC_Timesheet_StatusUpdate]
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 25-04-2022  
-- Description: Timesheet Approve - Reject [Status Update]  
-- =============================================  
@TimeSheetID AS INT = NULL,
@UserEmail AS VARCHAR(255) = NULL,
@Description AS NVARCHAR(1000) = NULL,
@CompanyID INT = 1,
@TimeSheetStatusID AS INT = 0 -- 2 = Approve | 3 = Reject  
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @UserID INT = 0;
		DECLARE @ID INT = 0;
		DECLARE @IsSendMail BIT = 0;
		SET @UserID = (SELECT TOP 1
				UserID
			FROM UserMaster
			WHERE UserEmail = @UserEmail);
		BEGIN TRANSACTION;
		IF (@TimeSheetStatusID = 2) -- Approve  
		BEGIN
			IF NOT EXISTS (SELECT TOP 1
						*
					FROM QBTimesheetApprovedTxn WITH (NOLOCK)
					WHERE QBTimesheetID = @TimeSheetID
					AND IsApproved = 1)
			BEGIN
				INSERT INTO QBTimesheetApprovedTxn ([QBTimesheetID],
				[IsApproved],
				[ApprovedBy],
				[ApprovedDate],
				[Description],CompanyID)
					VALUES (@TimeSheetID, 1, @UserID, GETDATE(), @Description,@CompanyID);

				SET @ID = IDENT_CURRENT('QBTimesheetApprovedTxn');
				SET @IsSendMail = 1;
			END;
			ELSE
			BEGIN
				UPDATE QBTimesheetApprovedTxn
				SET [QBTimesheetID] = @TimeSheetID
				   ,[IsApproved] = 1
				   ,[ApprovedBy] = @UserID
				   ,[ApprovedDate] = GETDATE()
				   ,[Description] = @Description
				WHERE QBTimesheetID = @TimeSheetID;

				SELECT
					@ID = QBTimesheetApprovedTxnID
				FROM [dbo].[QBTimesheetApprovedTxn] WITH (NOLOCK)
				WHERE QBTimesheetID = @TimeSheetID
				AND IsApproved = 1;
			END;
		END;
		ELSE
		IF (@TimeSheetStatusID = 3) -- Reject  
		BEGIN
			IF NOT EXISTS (SELECT TOP 1
						*
					FROM QBTimesheetRejectTxn WITH (NOLOCK)
					WHERE QBTimesheetID = @TimeSheetID
					AND IsReject = 1)
			BEGIN
				INSERT INTO QBTimesheetRejectTxn ([QBTimesheetID],
				[IsReject],
				[RejectBy],
				[RejectDate],
				[Description],CompanyID)
					VALUES (@TimeSheetID, 1, @UserID, GETDATE(), @Description,@CompanyID);

				SET @IsSendMail = 1;
			END;
		END;
		COMMIT TRANSACTION;
		SELECT
			@ID AS ID
		   ,@IsSendMail AS IsSendMail;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

