  
CREATE PROCEDURE[Usp_SC_Report_TimeSheetEnteredDetails]   
/*  
 Author  : Shailesh Desai  
 Create date : 12-FEB-2025
 Description : Get Entered TimeSheet Details...................  
  Parameters : Exec [Usp_SC_Report_TimeSheetEnteredDetails]   1,500,2,N'2015-07-01',N'2016-07-30'  
    
  Exec [Usp_SC_Report_TimeSheetEnteredDetails]   1, 50,3,N'2016-01-01',N'2016-12-31'  
    
*/  
--Declare  
  @PageNo INT = 1  
 ,@PageSize INT = 10  
 ,@FilterBy INT = 0 ----------   
 ,@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'  
 ,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
 ,@CompanyID INT  = 0 
AS         
BEGIN            
 BEGIN            
 BEGIN TRY  
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
  SET NOCOUNT ON  
  
  IF (@StartDate IS NULL)  
   BEGIN  
    SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 7, GETDATE()))  
   END  
     
  IF (@EndDate IS NULL)  
   BEGIN  
    SET @EndDate = GETDATE();  
   END  
  
  Select   
    FromDate = @StartDate,ToDate = @EndDate,  
    TimesheetNotEntered = (  
        SELECT COUNT(1)  
         FROM EmploymentMaster  AS EM WITH (NOLOCK)    
         inner join CandidateMaster CM WITH(NOLOCK) on CM.CandidateID=EM.CandidateID   
         inner join Selection S WITH(NOLOCK) on S.CandidateID=CM.CandidateID  
         inner join SingleSelection SS WITH(NOLOCK) on S.SelectionID=SS.SelectionID  
         inner join MultipleSelection MS WITH(NOLOCK) on MS.SelectionID=S.SelectionID  
         inner join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = S.RequirementID  
         INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID  
         INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID           
         inner join OfferAcceptedTXN OAT WITH(NOLOCK) on OAT.MultipleSelectionID=MS.MultipleSelectionID  
         inner join OfferAcceptedMaster OAM WITH(NOLOCK) on OAM.OfferAcceptedID=OAT.OfferAcceptedID  
         left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
         inner join HiringStatusMaster HSM WITH(NOLOCK) on HSM.HiringStatusID=OAM.HiringStatusID  
         LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
         LEFT OUTER JOIN (  
         SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,  
          ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
          FROM EmploymentEnd                      
         ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1  
         Where not exists (Select 1 from  QBTimesheet AS QB WITH (NOLOCK) where QB.EmploymentMasterID = EM.EmploymentMasterID           
         AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate) AND QB.CompanyID = @CompanyID)  
         And SS.ActionID=7 and MS.ActionTaken=7    
         and  HSM.HiringStatusID = 2    
         and EmploymentProjectStatusMasterID in (1)         
         AND (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(@StartDate AS DATE)  
         AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(@EndDate AS DATE))
		 AND S.CompanyID = @CompanyID          
         ) -----------   Filter here Data Range  
    ,TimeSheetNotApproved = (Select COUNT(1) FROM     QBTimesheet AS QB WITH (NOLOCK)   
         LEFT OUTER JOIN QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID  
         WHERE  (TAT.QBTimesheetID IS NULL)         
         AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate)
		 AND QB.CompanyID = @CompanyID)  
  
    ,TimeSheetApproved = (Select COUNT(1) FROM     QBTimesheet AS QB WITH (NOLOCK)   
         INNER JOIN QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID  
         WHERE  (TAT.QBTimesheetID IS NOT NULL)
         AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate)
		 AND QB.CompanyID = @CompanyID)  
  
  IF @FilterBy = 1  -----  
  
   BEGIN  
    SELECT REPLACE(ISNULL(CM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CM.LastName, '')) AS EmployeeName  
      , FCM.ClientName        
      ,EM.EmploymentMasterID   
      ,0 AS TotalHours       
      ,'--' AS WeekDates  
      ,COUNT(0) over() as TotalCount  
       FROM EmploymentMaster  AS EM WITH (NOLOCK)  
       inner join CandidateMaster CM WITH(NOLOCK) on CM.CandidateID=EM.CandidateID   
       inner join Selection S WITH(NOLOCK) on S.CandidateID=CM.CandidateID  
       inner join SingleSelection SS WITH(NOLOCK) on S.SelectionID=SS.SelectionID  
       inner join MultipleSelection MS WITH(NOLOCK) on MS.SelectionID=S.SelectionID  
       inner join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = S.RequirementID  
       INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID  
       INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID         
       inner join OfferAcceptedTXN OAT WITH(NOLOCK) on OAT.MultipleSelectionID=MS.MultipleSelectionID  
       inner join OfferAcceptedMaster OAM WITH(NOLOCK) on OAM.OfferAcceptedID=OAT.OfferAcceptedID  
       left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID  
       inner join HiringStatusMaster HSM WITH(NOLOCK) on HSM.HiringStatusID=OAM.HiringStatusID  
       LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID  
       LEFT OUTER JOIN (  
       SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,  
        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank  
        FROM EmploymentEnd                      
       ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID and enddate.destrank = 1  
       Where NOT EXISTS (Select 1 from  QBTimesheet AS QB WITH (NOLOCK) where QB.EmploymentMasterID = EM.EmploymentMasterID         
       AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate) AND QB.CompanyID = @CompanyID)  
       And SS.ActionID=7 and MS.ActionTaken=7    
       and  HSM.HiringStatusID = 2    
       and EmploymentProjectStatusMasterID in (1)          
       AND (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(@StartDate AS DATE)  
           AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(@EndDate AS DATE))
		   AND S.CompanyID = @CompanyID               
   END  
  
   ELSE IF @FilterBy = 2  -----  
  
    BEGIN        
     Select   
      REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName  
      , FCM.ClientName  
      , QB.QBTimesheetID  
      ,EMM.EmploymentMasterID  
      ,(SELECT        SUM(QBTHoursWorked) AS Expr1  
       FROM            QBTimesheetWorkedHours AS TSH  
       WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours      
      ,WeekDates = (Select WeekDates from [dbo].Udf_GetWeeklyDatesByClient(QB.QBTYear , QB.ClientID, QB.QBTWeekNo))  
      ,COUNT(0) over() as TotalCount  
      FROM     QBTimesheet AS QB WITH (NOLOCK)   
       INNER JOIN EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID   
       INNER JOIN CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID          
       INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QB.ClientID         
       LEFT OUTER JOIN QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID         
      WHERE (TAT.QBTimesheetID IS NULL)           
         AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate) 
		 AND QB.CompanyID = @CompanyID
    END  
  
   ELSE IF @FilterBy = 3  -----  
  
    BEGIN   
     Select   
      REPLACE(ISNULL(CMM.FirstName, ''), ' ', '') + ' ' + RTRIM(ISNULL(CMM.LastName, '')) AS EmployeeName  
      , FCM.ClientName  
      , QB.QBTimesheetID  
      ,EMM.EmploymentMasterID  
      ,(SELECT        SUM(QBTHoursWorked) AS Expr1  
       FROM            QBTimesheetWorkedHours AS TSH  
       WHERE        (QBTimesheetID = QB.QBTimesheetID AND IsDeleted = 0)) AS TotalHours
      ,WeekDates = (Select WeekDates from [dbo].Udf_GetWeeklyDatesByClient(QB.QBTYear , QB.ClientID, QB.QBTWeekNo))  
      ,COUNT(0) over() as TotalCount  
      FROM     QBTimesheet AS QB WITH (NOLOCK)   
       INNER JOIN EmploymentMaster AS EMM WITH (NOLOCK) ON EMM.EmploymentMasterID = QB.EmploymentMasterID   
       INNER JOIN CandidateMaster AS CMM WITH (NOLOCK) ON CMM.CandidateID = EMM.CandidateID          
       INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QB.ClientID         
       LEFT OUTER JOIN QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID         
      WHERE (TAT.QBTimesheetID IS NOT NULL)           
         AND QB.QBTWeekNo Between DATEPART(WEEK, @StartDate) AND DATEPART(WEEK, @EndDate) AND QBTYear = Year(@StartDate)
		 AND QB.CompanyID = @CompanyID
    END     
    
  SET NOCOUNT OFF  
 END TRY         
 BEGIN CATCH  
   EXEC uspErrorHandling  
 END CATCH;  
END    
END

GO

