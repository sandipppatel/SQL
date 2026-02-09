  
CREATE PROCEDURE[Usp_SC_Report_TimeByJobDetail]  
 -- =============================================  
 -- Author  : Shailesh Desai  
 -- Create date : 12-FEB-2025  
 -- Description : get specified Timecard report summary.....  
 --Parameters : Exec [Usp_SC_Report_TimeByJobDetail] '01/01/2017','02/10/2017',23  
 -- =============================================  
   
 @StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@ClientID INT  = 0  
 ,@EmploymentMasterID INT = 0
 ,@CompanyID INT  = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
   IF @StartDate = NULL   
    BEGIN  
     SET @StartDate = DATEADD(d,7,GETDATE())  
    END   
  
   IF @EndDate = NULL   
    BEGIN  
     SET @EndDate = GETDATE()  
    END   
  
    IF(@EmploymentMasterID <> '' OR @EmploymentMasterID <> 0)   
    BEGIN  
  
   ;WITH RET  
  AS (SELECT   DISTINCT     FCM.FinanceClientID AS ClientID, FCM.ClientName as ClientName,   
       CONCAT(dbo.CandidateMaster.FirstName,' ',dbo.CandidateMaster.LastName) EmployeeName,   
       dbo.QBTimesheet.QBTWeekNo,   
       dbo.QBTimesheet.QBTYear,   
       dbo.QBTimesheetWorkedHours.QBTDated as TimesheetDate,   
       dbo.QBTPayRollTypeMaster.QBTPayRollTypeID as PayrollTypeID,  
       dbo.QBTPayRollTypeMaster.QBTPayRollTypeText as PayrollText, dbo.QBTimesheetWorkedHours.QBTHoursWorked  as Duration,  
       dbo.EmploymentMaster.EmploymentMasterID as EmployeeMasterID,  
       BillingStatus = CASE WHEN X.Data IS NOT NULL THEN 'Billed' ELSE 'Unbilled' END   
       ,QBTNotes AS Notes  
   FROM dbo.QBTimesheet WITH(NOLOCK)   
      INNER JOIN dbo.QBTimesheetWorkedHours WITH(NOLOCK) ON dbo.QBTimesheet.QBTimesheetID = dbo.QBTimesheetWorkedHours.QBTimesheetID   
      INNER JOIN dbo.QBTPayRollTypeMaster  WITH(NOLOCK) ON dbo.QBTimesheetWorkedHours.QBTPayRollTypeID = dbo.QBTPayRollTypeMaster.QBTPayRollTypeID  
      INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QBTimesheet.ClientID         
      INNER JOIN dbo.EmploymentMaster WITH(NOLOCK) ON dbo.QBTimesheet.EmploymentMasterID = dbo.EmploymentMaster.EmploymentMasterID  
      INNER JOIN dbo.CandidateMaster WITH(NOLOCK) ON dbo.EmploymentMaster.CandidateID = dbo.CandidateMaster.CandidateID  
      LEFT OUTER JOIN dbo.Split(  STUFF(   
        (Select ','+ CAST(QBTimesheetWorkedHoursID as varchar(2000)) from InvoiceDetail WITH (NOLOCK) Where InvoiceMasterID in   
        (Select InvoiceMasterID from InvoiceMaster With(NOLOCK) Where ClientID = @ClientID ) for xml path('')   
        ),1,1,''),',') X ON  X.Data = dbo.QBTimesheetWorkedHours.QBTimesheetWorkedHoursID  
     WHERE  FCM.FinanceClientID = @ClientID  
       AND dbo.QBTimesheetWorkedHours.QBTDated BETWEEN @StartDate AND @EndDate  
       AND dbo.QBTimesheetWorkedHours.QBTHoursWorked > 0  
       AND dbo.EmploymentMaster.EmploymentMasterID = @EmploymentMasterID  
       AND dbo.QBTimesheetWorkedHours.IsDeleted <> 1 
	   AND dbo.QBTimesheet.CompanyID = @CompanyID
       )  
  
       Select * from RET RT  
       INNER JOIN (  
        SELECT EmployeeMasterID,PayrollTypeID  
         ,sum(Duration) AS Total  
        FROM RET          
        GROUP BY EmployeeMasterID,PayrollTypeID  
        ) t ON t.EmployeeMasterID = rt.EmployeeMasterID and t.PayrollTypeID = rt.PayrollTypeID  
       ORDER BY rt.EmployeeName,rt.TimesheetDate ASC  
       OPTION( MAXRECURSION 0)  
  
   END  
   ELSE  
    BEGIN  
     ;WITH RET  
  AS (SELECT   DISTINCT     FCM.FinanceClientID AS ClientID, FCM.ClientName as ClientName,   
       CONCAT(dbo.CandidateMaster.FirstName,' ',dbo.CandidateMaster.LastName) EmployeeName,   
       dbo.QBTimesheet.QBTWeekNo,   
       dbo.QBTimesheet.QBTYear,   
       dbo.QBTimesheetWorkedHours.QBTDated as TimesheetDate,   
       dbo.QBTPayRollTypeMaster.QBTPayRollTypeID as PayrollTypeID,  
       dbo.QBTPayRollTypeMaster.QBTPayRollTypeText as PayrollText, dbo.QBTimesheetWorkedHours.QBTHoursWorked  as Duration,  
       dbo.EmploymentMaster.EmploymentMasterID as EmployeeMasterID,  
       BillingStatus = CASE WHEN X.Data IS NOT NULL THEN 'Billed' ELSE 'Unbilled' END   
       ,QBTNotes AS Notes  
   FROM dbo.QBTimesheet WITH(NOLOCK)   
       INNER JOIN dbo.QBTimesheetWorkedHours WITH(NOLOCK) ON dbo.QBTimesheet.QBTimesheetID = dbo.QBTimesheetWorkedHours.QBTimesheetID  
       INNER JOIN dbo.QBTPayRollTypeMaster  WITH(NOLOCK) ON dbo.QBTimesheetWorkedHours.QBTPayRollTypeID = dbo.QBTPayRollTypeMaster.QBTPayRollTypeID  
       INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = dbo.QBTimesheet.ClientID          
       INNER JOIN dbo.EmploymentMaster WITH(NOLOCK) ON dbo.QBTimesheet.EmploymentMasterID = dbo.EmploymentMaster.EmploymentMasterID  
       INNER JOIN dbo.CandidateMaster WITH(NOLOCK) ON dbo.EmploymentMaster.CandidateID = dbo.CandidateMaster.CandidateID  
       LEFT OUTER JOIN dbo.Split(  STUFF(   
        (Select ','+ CAST(QBTimesheetWorkedHoursID as varchar(2000)) from InvoiceDetail WITH (NOLOCK) Where InvoiceMasterID in   
        (Select InvoiceMasterID from InvoiceMaster With(NOLOCK) Where ClientID = @ClientID ) for xml path('')   
        ),1,1,''),',') X ON  X.Data = dbo.QBTimesheetWorkedHours.QBTimesheetWorkedHoursID  
     WHERE  FCM.FinanceClientID = @ClientID  
       AND dbo.QBTimesheetWorkedHours.QBTDated BETWEEN @StartDate AND @EndDate  
       AND dbo.QBTimesheetWorkedHours.QBTHoursWorked > 0  
       AND dbo.QBTimesheetWorkedHours.IsDeleted <> 1 
	   AND dbo.QBTimesheet.CompanyID = @CompanyID
       )  
  
       Select * from RET RT  
       INNER JOIN (  
        SELECT EmployeeMasterID,PayrollTypeID  
         ,sum(Duration) AS Total  
        FROM RET          
        GROUP BY EmployeeMasterID,PayrollTypeID  
        ) t ON t.EmployeeMasterID = rt.EmployeeMasterID and t.PayrollTypeID = rt.PayrollTypeID  
       ORDER BY rt.EmployeeName,rt.TimesheetDate ASC  
       OPTION( MAXRECURSION 0)  
  
    END  
    
  SET NOCOUNT OFF;  
  
 END TRY  
 BEGIN CATCH   
  EXEC dbo.Usperrorhandling  
 END CATCH  
END

GO

