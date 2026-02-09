
CREATE PROCEDURE [Usp_SC_GetAll_ApprovedRejectComment] 
-- --=============================================
--	--Author		: Sunil Patel
--	--Create date	: 14th Dec 2022
--	--Description	: Getall Approved Reject timesheet comment...
--	--Parameters	: Exec Usp_SC_GetAll_ApprovedRejectComment 269
-- --=============================================
--DECLARE

@QBTimesheetID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             
			 ;WITH CTE AS (
			 SELECT QBA.QBTimesheetID AS TimesheetID
					,NULL AS DisplayUserName
					,(Convert(Varchar(11),QBA.CreatedDate,101))+' '+(Right(('0'+(LTrim((Left((Right((Convert(Varchar,QBA.CreatedDate,100)),7)),5))))),5))+' '+(Right((Convert(Varchar,QBA.CreatedDate,100)),2)) AS Date						
					,QBA.CreatedDate AS FilterDate
					,NULL AS Comment
					,'Not Submitted' AS Status
			 FROM QBTimesheet QBA WITH(NOLOCK)			 
			 WHERE QBA.QBTimesheetID = @QBTimesheetID
			 UNION ALL
			 SELECT TOP 1 QBPT.QBTimesheetID  AS TimesheetID
					,NULL AS DisplayUserName
					,(Convert(Varchar(11),QBPT.CreatedDate,101))+' '+(Right(('0'+(LTrim((Left((Right((Convert(Varchar,QBPT.CreatedDate,100)),7)),5))))),5))+' '+(Right((Convert(Varchar,QBPT.CreatedDate,100)),2)) AS Date						
					,QBPT.CreatedDate AS FilterDate
					,NULL AS Comment
					,'Pending Approval' AS Status
			 FROM QBTimesheetPendingTxn QBPT WITH(NOLOCK)			 
			 WHERE QBTimesheetID = @QBTimesheetID ORDER BY QBPT.QBTimesheetPendingTxnID DESC
			 UNION ALL
			 SELECT QBTimesheetID  AS TimesheetID					
						,UM.DisplayUserName
						,(Convert(Varchar(11),RejectDate,101))+' '+(Right(('0'+(LTrim((Left((Right((Convert(Varchar,RejectDate,100)),7)),5))))),5))+' '+(Right((Convert(Varchar,RejectDate,100)),2)) AS Date						
						,RejectDate AS FilterDate
						,Description AS Comment
						,'Rejected' AS Status
			 FROM QBTimesheetRejectTxn QBR WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBR.RejectBy
			 WHERE QBTimesheetID = @QBTimesheetID

			 UNION ALL

			 SELECT QBTimesheetID  AS TimesheetID
					,UM.DisplayUserName
					,(Convert(Varchar(11),ApprovedDate,101))+' '+(Right(('0'+(LTrim((Left((Right((Convert(Varchar,ApprovedDate,100)),7)),5))))),5))+' '+(Right((Convert(Varchar,ApprovedDate,100)),2)) AS Date						
					,ApprovedDate AS FilterDate
					,Description AS Comment
					,'Approved' AS Status
			 FROM QBTimesheetApprovedTxn QBA WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBA.ApprovedBy
			 WHERE QBTimesheetID = @QBTimesheetID
			 )
			 
			 SELECT * FROM CTE ORDER BY FilterDate DESC --DATE ASC, Right(('0'+(LTrim((Left((Right((Convert(Varchar,Date,100)),7)),5))))),5) ASC


             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

