CREATE PROCEDURE [Beta_Usp_ExportCandidateTimeSheet]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 01-08-2020
	-- Description	: get specified Timecard export summary for HM.....
	--Parameters	: Exec [Usp_ExportCandidateTimeSheet] 
	-- =============================================
	
	@QBTimesheetID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		;WITH RET
		AS (
			SELECT   DISTINCT   ROW_NUMBER() OVER(Partition by QBTWeekNo, dbo.QBTPayRollTypeMaster.QBTPayRollTypeID ORDER BY dbo.QBTimesheetWorkedHours.QBTDated ASC) Rno ,
							  FCM.FinanceClientID AS ClientID, FCM.ClientName as ClientName, 
							CONCAT(dbo.CandidateMaster.FirstName,' ',dbo.CandidateMaster.LastName) EmployeeName, 
							dbo.QBTimesheet.QBTWeekNo, 
							dbo.QBTimesheet.QBTYear, 
							dbo.QBTimesheetWorkedHours.QBTDated as TimesheetDate, 
							dbo.QBTPayRollTypeMaster.QBTPayRollTypeID as PayrollTypeID,
							dbo.QBTPayRollTypeMaster.QBTPayRollTypeText as PayrollText, dbo.QBTimesheetWorkedHours.QBTHoursWorked  as Duration,
							dbo.EmploymentMaster.EmploymentMasterID as EmployeeMasterID							
							,QBTNotes AS Note
							,HiringManagerNote = (CASE WHEN EXISTS(SELECT 1 FROM QBTimesheetApprovedTxn WITH(NOLOCK) WHERE QBTimesheetID = dbo.QBTimesheet.QBTimesheetID)
							THEN (SELECT TOP 1 [Description] FROM QBTimesheetApprovedTxn WITH(NOLOCK) WHERE QBTimesheetID = dbo.QBTimesheet.QBTimesheetID ORDER BY 1 DESC)
							WHEN EXISTS(SELECT 1 FROM QBTimesheetRejectTxn WITH(NOLOCK) WHERE QBTimesheetID = dbo.QBTimesheet.QBTimesheetID)
							THEN (SELECT TOP 1 [Description] FROM QBTimesheetRejectTxn WITH(NOLOCK) WHERE QBTimesheetID = dbo.QBTimesheet.QBTimesheetID ORDER BY 1 DESC) END)
			FROM            dbo.QBTimesheet WITH(NOLOCK) 
						INNER JOIN dbo.QBTimesheetWorkedHours WITH(NOLOCK) ON dbo.QBTimesheet.QBTimesheetID = dbo.QBTimesheetWorkedHours.QBTimesheetID 
						INNER JOIN dbo.QBTPayRollTypeMaster  WITH(NOLOCK) ON dbo.QBTimesheetWorkedHours.QBTPayRollTypeID = dbo.QBTPayRollTypeMaster.QBTPayRollTypeID
						INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QBTimesheet.ClientID 
						Inner Join FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.FinanceClientID = FCM.FinanceClientID
						--INNER JOIN dbo.ClientMaster WITH(NOLOCK) ON dbo.QBTimesheet.ClientID = dbo.ClientMaster.ClientID
						INNER JOIN dbo.EmploymentMaster WITH(NOLOCK) ON dbo.QBTimesheet.EmploymentMasterID = dbo.EmploymentMaster.EmploymentMasterID
						INNER JOIN dbo.CandidateMaster WITH(NOLOCK) ON dbo.EmploymentMaster.CandidateID = dbo.CandidateMaster.CandidateID
						
					WHERE   dbo.QBTimesheet.QBTimesheetID = @QBTimesheetID												
							--ORDER BY TimesheetDate ASC		
							)
							
							Select *
							,CASE WHEN Rno != 1 THEN '' else Note END AS Notes	
							,CASE WHEN Rno != 1 THEN '' else HiringManagerNote END AS HiringManagerNotes									
							 from RET RT
							 ORDER BY rt.TimesheetDate ASC	
			
		
		SET NOCOUNT OFF;

	END TRY
	BEGIN CATCH 
		IF @@ERROR <> 0
		EXEC dbo.Usperrorhandling
	END CATCH
END

GO

