CREATE PROCEDURE  [Usp_SC_GetAll_JobSeekerTimesheet]    
/*    
 Author  : Sunil Patel    
 Created date: 24th Nov 2022    
 Description : Get All Candidate Timesheet.......    
  Parameters : Exec [Usp_SC_GetAll_JobSeekerTimesheet] 1,10,4869,'2019-06-03','2023-06-09'    
-- =============================================    
-- Change History     
-- No  Date   Author    Desc    
-- 1  1 MAY 2025  Vaibhavi Raval  Renamed TimeSheetStatus to TimesheetStatus and added TotalHours in output param  
-- =============================================    
*/    
 @PageNo INT=1,    
 @PageSize INT=0,     
 @CandidateID INT = 0,    
 @StartDate DateTime =0,    
 @EndDate DateTime = 0,    
 @StatusId INT = 0    
AS           
BEGIN              
 BEGIN TRY    
  SET NOCOUNT ON;     
  DECLARE @StartWeekno INT= 0;    
        DECLARE @EndWeekno INT= 0;    
    
  SET @StartWeekno = DATEPART(WK, @StartDate);    
  SET @EndWeekno = DATEPART(WK, @EndDate);    
    
  IF @StartDate = NULL     
    BEGIN    
     SET @StartDate = DATEADD(d,7,GETDATE())    
    END     
    
   IF @EndDate = NULL     
    BEGIN    
     SET @EndDate = GETDATE()    
    END     
    
    SET @StartWeekno = DATEPART(WK, @StartDate);    
    SET @EndWeekno = DATEPART(WK, @EndDate);    
    
    
    declare  @firstRecord int     
    SET @firstRecord = (@pageNo - 1) * @pageSize     
   IF OBJECT_ID('tempdb..#JobSeekerTimesheet') IS NOT NULL          
    BEGIN          
     DROP TABLE #JobSeekerTimesheet          
    END      
   CREATE TABLE #JobSeekerTimesheet (ID INT Primary Key IDENTITY(1,1),    
                 ClientName VARCHAR (250),    
                 QBTimesheetID INT ,    
                 QBTWeekNo INT,    
                 QBTYear INT,    
                 TotalHours NUMERIC (5,2),    
                 WeekDates VARCHAR (250),    
                 TotalCount INT,    
                 TimeSheetStatus VARCHAR (250)    
                 )    
    
    
    IF(@StatusId = 1) --  Not Submitted    
     BEGIN    
    
   INSERT INTO #JobSeekerTimesheet (ClientName,QBTimesheetID,QBTWeekNo,QBTYear,TotalHours,WeekDates,TotalCount,TimeSheetStatus)    
      SELECT CM.ClientName    
       ,QB.QBTimesheetID    
       ,QB.QBTWeekNo    
       ,QB.QBTYear    
       ,(SELECT     
        SUM(QBTHoursWorked) AS Expr1    
        FROM QBTimesheetWorkedHours AS TSH WITH(NOLOCK)    
        WHERE (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours    
        ,CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) +     
        CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates    
        ,COUNT(0) over() as TotalCount    
       ,TimesheetStatus = CASE    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)    
              INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID    
             WHERE QBT.QBTimesheetID = QB.QBTimesheetID    
               AND EXISTS    
             (    
             SELECT 1    
             FROM InvoiceDetail I WITH (NOLOCK)    
             WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0    
             )    
             )    
                                          THEN 'Invoice'    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID =    
             (    
             SELECT QBTimesheetID    
             FROM QBTimesheet WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID    
             )    
             )    
                                          THEN 'Approved'    
            WHEN EXISTS    
    (    
             SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1    
             )    
                                          THEN 'Rejected'    
            WHEN EXISTS    
           (    
            SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1    
           )    
           THEN 'Pending Approval'    
  ELSE 'Not Submitted'    
                                      END    
     FROM     QBTimesheet AS QB WITH (NOLOCK)     
     INNER JOIN EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID    
     INNER JOIN CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID     
     INNER JOIN FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID    
     Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN    
        QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID    
     WHERE       (EMM.CandidateID = @CandidateID)    
        AND QBTYear>= Year(@StartDate)     
        AND QBTYear<=Year(@EndDate)            
        AND (QB.QBTWeekNo >= @StartWeekno)    
        AND QB.QBTWeekNo <= @EndWeekno      
        --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))    
        --  OR    
        --   ((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno)    
        --  --((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno AND QB.QBTYear = Year(@StartDate))    
        --  OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))    
        --  )))    
        --AND QBTH.QBTHoursWorked > 0     
        --AND QBTH.IsDeleted <> 1    
        AND NOT EXISTS( SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID)    
        AND NOT EXISTS( SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)    
        AND IsSubmit <> 1    
    
     Order by QB.QBTYear DESC, QB.QBTWeekNo DESC    
     Offset @firstRecord rows    
     FETCH NEXT @pageSize rows ONLY;    
     END    
     ELSE IF(@StatusId = 2) -- Approved    
      BEGIN    
      INSERT INTO #JobSeekerTimesheet (ClientName,QBTimesheetID,QBTWeekNo,QBTYear,TotalHours,WeekDates,TotalCount,TimeSheetStatus)    
      
       SELECT CM.ClientName    
       ,QB.QBTimesheetID    
       ,QB.QBTWeekNo    
       ,QB.QBTYear    
       ,(SELECT SUM(QBTHoursWorked) AS Expr1    
        FROM  QBTimesheetWorkedHours AS TSH WITH(NOLOCK)    
        WHERE (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours    
       ,CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) +     
        CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates    
       ,COUNT(0) over() as TotalCount    
       ,TimesheetStatus = CASE    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)    
              INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID    
             WHERE QBT.QBTimesheetID = QB.QBTimesheetID    
               AND EXISTS    
             (    
             SELECT 1    
             FROM InvoiceDetail I WITH (NOLOCK)    
             WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0    
             )    
             )    
                                          THEN 'Invoice'                                              WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID =    
             (    
             SELECT QBTimesheetID    
             FROM QBTimesheet WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID    
             )    
             )    
                                          THEN 'Approved'    
            WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1    
             )    
                                          THEN 'Rejected'    
                                          WHEN EXISTS    
           (    
            SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1    
           )    
           THEN 'Pending Approval'    
                                          ELSE 'Not Submitted'    
                                      END    
       FROM  QBTimesheet AS QB WITH (NOLOCK) INNER JOIN    
        EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN    
        CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN    
        FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID    
        Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN    
        QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID    
       WHERE       (EMM.CandidateID = @CandidateID)     
        AND QBTYear>= Year(@StartDate)     
        AND QBTYear<=Year(@EndDate)            
        AND (QB.QBTWeekNo >= @StartWeekno)    
        AND QB.QBTWeekNo <= @EndWeekno       
        --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))    
        --  OR    
        --   ((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno)    
        --  OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))    
        --  )))    
        AND EXISTS( SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID)            
          
       Order by QB.QBTYear DESC, QB.QBTWeekNo DESC    
       Offset @firstRecord rows    
       FETCH NEXT @pageSize rows ONLY;    
      END    
     ELSE IF(@StatusId = 3) -- Reject    
      BEGIN    
      INSERT INTO #JobSeekerTimesheet (ClientName,QBTimesheetID,QBTWeekNo,QBTYear,TotalHours,WeekDates,TotalCount,TimeSheetStatus)    
      
       SELECT            
        CM.ClientName    
       ,QB.QBTimesheetID    
       ,QB.QBTWeekNo    
       ,QB.QBTYear    
       ,(SELECT SUM(QBTHoursWorked) AS Expr1    
        FROM  QBTimesheetWorkedHours AS TSH WITH(NOLOCK)    
        WHERE (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours    
       ,CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) +     
        CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates    
       ,COUNT(0) over() as TotalCount    
       ,TimesheetStatus = CASE    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)    
              INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID    
             WHERE QBT.QBTimesheetID = QB.QBTimesheetID    
               AND EXISTS    
             (    
             SELECT 1    
             FROM InvoiceDetail I WITH (NOLOCK)    
         WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0    
             )    
             )    
                                          THEN 'Invoice'    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID =    
             (    
             SELECT QBTimesheetID    
             FROM QBTimesheet WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID    
             )    
             )    
                                          THEN 'Approved'    
            WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1    
             )    
                                          THEN 'Rejected'    
                                          WHEN EXISTS    
           (    
            SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1    
           )    
           THEN 'Pending Approval'    
                                          ELSE 'Not Submitted'    
                                      END    
       FROM QBTimesheet AS QB WITH (NOLOCK) INNER JOIN    
        EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN    
        CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN    
        FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID    
        Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN    
        QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID    
       WHERE       (EMM.CandidateID = @CandidateID)    
        AND QBTYear>= Year(@StartDate)     
        AND QBTYear<=Year(@EndDate)            
        AND (QB.QBTWeekNo >= @StartWeekno)    
        AND QB.QBTWeekNo <= @EndWeekno         
        --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))    
        --  OR    
        --   ((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno)    
        --  OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))    
        --  )))    
        AND EXISTS( SELECT 1    
        FROM QBTimesheetRejectTxn WITH (NOLOCK)    
        WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)    
         
       Order by QB.QBTYear DESC, QB.QBTWeekNo DESC    
       Offset @firstRecord rows    
       FETCH NEXT @pageSize rows ONLY;    
      END    
     ELSE IF(@StatusId = 4) --Pending    
      BEGIN    
      INSERT INTO #JobSeekerTimesheet (ClientName,QBTimesheetID,QBTWeekNo,QBTYear,TotalHours,WeekDates,TotalCount,TimeSheetStatus)    
      
       SELECT            
        CM.ClientName    
       ,QB.QBTimesheetID    
       ,QB.QBTWeekNo    
       ,QB.QBTYear    
       ,(SELECT SUM(QBTHoursWorked) AS Expr1    
        FROM QBTimesheetWorkedHours AS TSH WITH(NOLOCK)    
        WHERE (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours    
       ,CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) +     
        CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates    
       ,COUNT(0) over() as TotalCount    
       ,TimesheetStatus = CASE    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)    
              INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID    
             WHERE QBT.QBTimesheetID = QB.QBTimesheetID    
               AND EXISTS    
             (    
             SELECT 1    
             FROM InvoiceDetail I WITH (NOLOCK)    
             WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0    
             )    
             )    
                                          THEN 'Invoice'    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID =    
             (    
             SELECT QBTimesheetID    
             FROM QBTimesheet WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID    
             )    
             )    
                                          THEN 'Approved'    
            WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1    
             )    
                                          THEN 'Rejected'    
            WHEN EXISTS    
           (    
            SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1    
           )    
           THEN 'Pending Approval'    
                                          ELSE 'Not Submitted'    
                                      END    
       FROM QBTimesheet AS QB WITH (NOLOCK) INNER JOIN            
        EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN    
        CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN    
        FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID    
        Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN    
        QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID    
       WHERE (EMM.CandidateID = @CandidateID)     
        AND QBTYear>= Year(@StartDate)     
        AND QBTYear<=Year(@EndDate)            
        AND (QB.QBTWeekNo >= @StartWeekno)    
        AND QB.QBTWeekNo <= @EndWeekno       
        --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))    
        --  OR    
        --   ((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno)    
        --  OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))    
        --  )))    
        AND NOT EXISTS( SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID)    
        AND NOT EXISTS( SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1)    
        AND IsSubmit = 1    
       Order by QB.QBTYear DESC, QB.QBTWeekNo DESC    
       Offset @firstRecord rows    
       FETCH NEXT @pageSize rows ONLY;    
      END     
     ELSE    
      BEGIN    
      INSERT INTO #JobSeekerTimesheet (ClientName,QBTimesheetID,QBTWeekNo,QBTYear,TotalHours,WeekDates,TotalCount,TimeSheetStatus)    
      
       SELECT            
        CM.ClientName    
       ,QB.QBTimesheetID    
       ,QB.QBTWeekNo    
       ,QB.QBTYear    
       ,(SELECT SUM(QBTHoursWorked) AS Expr1    
        FROM  QBTimesheetWorkedHours AS TSH WITH(NOLOCK)    
        WHERE (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours    
       ,CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) +     
        CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates    
       ,COUNT(0) over() as TotalCount    
       ,TimesheetStatus = CASE    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)    
              INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID    
             WHERE QBT.QBTimesheetID = QB.QBTimesheetID    
               AND EXISTS    
             (    
             SELECT 1    
             FROM InvoiceDetail I WITH (NOLOCK)    
             WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0    
             )    
             )    
                                          THEN 'Invoice'    
                                          WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetApprovedTxn WITH (NOLOCK)    
             WHERE QBTimesheetID =    
             (    
             SELECT QBTimesheetID    
             FROM QBTimesheet WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID    
             )    
             )    
                                          THEN 'Approved'    
            WHEN EXISTS    
             (    
             SELECT 1    
             FROM QBTimesheetRejectTxn WITH (NOLOCK)    
             WHERE QBTimesheetID = QB.QBTimesheetID AND IsReject = 1    
             )    
                                          THEN 'Rejected'    
                                          WHEN EXISTS    
           (    
            SELECT 1 FROM QBTimesheet WITH (NOLOCK) WHERE QBTimesheetID = QB.QBTimesheetID AND IsSubmit = 1    
           )    
           THEN 'Pending Approval'    
                                          ELSE 'Not Submitted'    
                                      END    
       FROM QBTimesheet AS QB WITH (NOLOCK) INNER JOIN    
        EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID INNER JOIN    
        CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID INNER JOIN    
        FinanceClientMaster AS CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID    
        Inner Join FinanceSourceProsClientMapping FSCM  WITH (NOLOCK) ON FSCM.FinanceClientID = CM.FinanceClientID  LEFT OUTER JOIN    
        QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID    
       WHERE (EMM.CandidateID = @CandidateID)    
        AND QBTYear>= Year(@StartDate)     
        AND QBTYear<=Year(@EndDate)            
        AND (QB.QBTWeekNo >= @StartWeekno)    
        AND QB.QBTWeekNo <= @EndWeekno         
        --AND ((Year(@StartDate) = Year(@EndDate) AND (@StartWeekno <= @EndWeekno) AND QB.QBTYear = Year(@StartDate) AND (QB.QBTWeekNo BETWEEN @StartWeekno AND @EndWeekno ))    
        --  OR    
        --  ((Year(@StartDate) <> Year(@EndDate)) AND ((QB.QBTWeekNo >= @StartWeekno)    
        --  OR (QB.QBTWeekNo <= @EndWeekno AND QB.QBTYear = Year(@EndDate))    
        --  )))    
       Order by QB.QBTYear DESC, QB.QBTWeekNo DESC    
       Offset @firstRecord rows    
       FETCH NEXT @pageSize rows ONLY;    
      END     
      
  ;WITH CTE AS (SELECT  ClientName,QBTimesheetID,QBTWeekNo,QBTYear,WeekDates,TotalCount,TimeSheetStatus,TotalHours,    
   ROW_NUMBER() OVER(PARTITION BY QBTimesheetID ORDER BY QBTYear )RN    
  FROM #JobSeekerTimesheet    
  )    
  SELECT ClientName,QBTimesheetID,QBTWeekNo,QBTYear,WeekDates,TotalCount,TimesheetStatus,TotalHours    
  FROM CTE    
  WHERE RN =1    
    
      
    
   SET NOCOUNT OFF    
 END TRY           
 BEGIN CATCH    
   EXEC uspErrorHandling     
 END CATCH;    
END

GO

