

CREATE PROCEDURE [Usp_SC_GetAll_TimesheetComment] 
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 23-04-2022
-- Description:	Get all timesheet comments
-- EXEC Usp_SC_GetAll_TimesheetComment 22235
-- =============================================
@TimesheetID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 ;WITH CTE AS (
			 SELECT TimesheetID = QBA.QBTimesheetID
					,NULL AS DisplayUserName					
					,[Date] = QBA.CreatedDate
					,NULL AS Comment
					,'Not Submitted' AS Status
			 FROM QBTimesheet QBA WITH(NOLOCK)			 
			 WHERE QBA.QBTimesheetID = @TimesheetID
			 UNION ALL
			 SELECT TOP 1 TimesheetID = QBPT.QBTimesheetID
					,NULL AS DisplayUserName					
					,[Date] = QBPT.CreatedDate  
					,NULL AS Comment
					,'Pending Approval' AS Status
			 FROM QBTimesheetPendingTxn QBPT WITH(NOLOCK)			 
			 WHERE QBTimesheetID = @TimesheetID ORDER BY QBPT.QBTimesheetPendingTxnID DESC
			 UNION ALL
			 SELECT TimesheetID = QBTimesheetID					
						,UM.DisplayUserName						
						,[Date] = RejectDate 
						,Description AS Comment
						,'Rejected' AS Status
			 FROM QBTimesheetRejectTxn QBR WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBR.RejectBy
			 WHERE QBTimesheetID = @TimesheetID

			 UNION ALL

			 SELECT TimesheetID = QBTimesheetID
					,UM.DisplayUserName					
					,[Date] = ApprovedDate  
					,Description AS Comment
					,'Approved' AS Status
			 FROM QBTimesheetApprovedTxn QBA WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBA.ApprovedBy
			 WHERE QBTimesheetID = @TimesheetID
			 )
			 
			 SELECT * FROM CTE ORDER BY [Date] DESC;
	END TRY
	BEGIN CATCH  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

