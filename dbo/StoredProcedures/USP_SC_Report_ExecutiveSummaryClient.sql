CREATE PROCEDURE[dbo].[USP_SC_Report_ExecutiveSummaryClient]    
/*    
 Author  : Sandip Patel    
 Update date : 08/18/2020    
 Description : Get Statistical Summary for client wise...................    
  Parameters : Exec USP_SC_Report_ExecutiveSummaryClient 1,10, 1,6,'10/01/2020','10/31/2020',0    
    
 ModifiedBy: Sweta Rana    
 Date: 7/6/2021    
 Added Client Category to Select.    
 DECLARE    
*/    
@PageStart INT = 1,                        
@PageSize INT = 10,   
@CompanyID INT  = 1    
,@Type INT = 1     -------- 1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range    
,@StartDate DATETIME = NULL --'2020-10-01'    
,@EndDate DATETIME = NULL -- '2020-10-31'    
,@ClientID INT= NULL    
,@MSPMasterID INT= NULL    
AS    
BEGIN    
BEGIN TRY   
 DECLARE @FirstRecord INT;   
  
 SET @FirstRecord = CASE WHEN @PageStart <= 1 THEN 0                       
  ELSE (@PageStart - 1) * @PageSize                       
    END;  
  --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED    
  SET @EndDate=DATEADD(ms, 86399997,@EndDate)    
    
  SET NOCOUNT ON    
    IF Object_id('tempdb..#CurrClientSummary') IS NOT NULL    
        BEGIN    
        DROP TABLE #CurrClientSummary    
        END    
    IF Object_id('tempdb..#ClientAccountRequirment') IS NOT NULL    
        BEGIN    
        DROP TABLE #ClientAccountRequirment    
        END    
    IF Object_id('tempdb..#ClientList') IS NOT NULL    
        BEGIN    
        DROP TABLE #ClientList    
        END    
  CREATE TABLE #CurrClientSummary(ID INT IDENTITY(1,1), ClientID INT , TotalJobs INT , TotalSubmission INT , TotalInterview INT , TotalHired INT , StartDate datetime , EndDate dateTime,TotalClosedJobs INT)      
    
    IF Object_id('tempdb..#PrvClientSummary') IS NOT NULL    
        BEGIN    
        DROP TABLE #PrvClientSummary    
        END    
  CREATE TABLE #PrvClientSummary(ID INT IDENTITY(1,1), ClientID INT , TotalJobs INT , TotalSubmission INT , TotalInterview INT , TotalHired INT , StartDate datetime , EndDate dateTime,TotalClosedJobs INT)      
    
  --1 = Year, 2 = Qtr, 3 = Month, 4 = Week, 5 = day, 0 = Custom Date range    
  IF @Type in(1,2)    
   BEGIN    
    SET @Type=1    
   END    
  ELSE IF @Type in(3,4)    
   BEGIN    
    SET @Type=2    
   END     
  ELSE IF @Type in(5,6)    
   BEGIN    
    SET @Type=3    
   END     
  ELSE IF @Type in(7,8)    
   BEGIN    
    SET @Type=4    
   END                                                  
        ELSE IF @Type in(9,10)    
   BEGIN    
    SET @Type=5    
   END                
  ELSe     
   BEGIN    
    SET @Type=0    
   END          
                                
  IF @StartDate is null    
   BEGIN    
    SET @StartDate=GETDATE()    
    SET @EndDate=GETDATE()    
   END    
    
  IF @MSPMasterID IS NULL     
   BEGIN    
    SET @MSPMasterID = 0    
   END    
    
  IF @ClientID IS NULL     
   BEGIN    
    SET @ClientID = 0    
   END    
    
      
  -- get requirement ats by client account    
  CREATE Table #ClientAccountRequirment(RequirementID int)    
  CREATE Table #UserByLocation(UserID int)    
  CREATE Table #ClientList(ClientID int)    
    
  INSERT INTO #UserByLocation    
  SELECT UserID FROM UserMaster WITH(NOLOCK)    
      
    
  INSERT INTO #ClientAccountRequirment    
    SELECT rm.RequirementID    
     FROM RequirementMaster RM WITH(NOLOCK)     
      INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID    
     WHERE CLIENT.CompanyID=@CompanyID     
     AND ((@MSPMasterID > 0 and CLIENT.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and CLIENT.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    
  CREATE NONCLUSTERED INDEX [IX_ClientAccountRequirment_ReqID]    
    ON #ClientAccountRequirment ([RequirementID])        
        
  Insert into #ClientList(ClientID)      
    SELECT  RM.ClientID     
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
        
   union        
    
  SELECT RM.ClientID     
    FROM MultipleSelection AS MS WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK)     
     ON SS.SelectionID = MS.SelectionID    
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)     
     ON ST.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK)     
     ON SM.SubmissionID = ST.SubmissionID    
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID         
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE Ms.CompanyID=@CompanyID     
     AND MS.ActionTaken = 3    
     AND SM.SubmissionStatus = 2    
     AND SS.ActionID >= 3    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
        
   union        
          
    
       
  SELECT RM.ClientID     
    FROM dbo.MultipleSelection AS MS WITH (NOLOCK)     
     INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
     INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
     INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID    
     INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID    
     INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
     INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID      
     INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID      
     INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE Ms.CompanyID=@CompanyID    
     AND MS.ActionTaken>= 5    
     AND (MS.ActionTaken NOT IN (8,9,10))    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
        
   union        
          
     
  SELECT RM.ClientID     
    FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID      
     INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE SS.CompanyID=@CompanyID    
     AND SS.ActionID = 7    
     AND Ms.actionTaken = 7    
     AND OAM.HiringStatusID = 2    
     AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate    
     AND RM.ClientID <> 110    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
  
   --Select * from #ClientList order by 1 asc    
  
  DECLARE      
   @Submission INT    
   ,@Interview INT    
   ,@Hired INT    
   ,@RequirementCount INT    
  
  Insert into #CurrClientSummary (ClientID , TotalJobs , TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate,TotalClosedJobs )      
  SELECT CL.CLIENTID, CurrReq.TotalJobs, CurrSub.TotalSubmission, CurrInt.TotalInterview, CurrHire.TotalHired, @startDate as StartDate, @EndDate as EndDate,CurrClosedJobs.TotalClosedJobs    
  from #ClientList CL LEFT JOIN (    
  SELECT  RM.ClientID, 'TotalJobs' = COUNT(RM.RequirementID)    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
        
    Group by RM.ClientId     
    ) AS CurrReq ON CurrReq.ClientID = CL.ClientID     
    LEFT JOIN (    
    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )      
  SELECT RM.ClientID, 'TotalSubmission'=COUNT(RM.RequirementID)    
    FROM MultipleSelection AS MS WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK)     
     ON SS.SelectionID = MS.SelectionID    
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)     
     ON ST.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK)     
     ON SM.SubmissionID = ST.SubmissionID    
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID         
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID      
    WHERE Ms.CompanyID=@CompanyID     
     AND MS.ActionTaken = 3    
     AND SM.SubmissionStatus = 2    
     AND SS.ActionID >= 3    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND RM.ClientID <> 110    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))         
    Group by RM.ClientId     
     ) CurrSub ON CL.ClientID = CurrSub.ClientID    
      LEFT JOIN (    
    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )      
  SELECT RM.ClientID, 'TotalInterview' = COUNT(RM.RequirementID)    
    FROM dbo.MultipleSelection AS MS WITH (NOLOCK)     
     INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
     INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
     INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID    
     INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID    
     INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
     INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
     INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID          
     INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE Ms.CompanyID=@CompanyID    
     AND MS.ActionTaken>= 5    
     AND (MS.ActionTaken NOT IN (8,9,10))    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    Group by RM.ClientId     
     )CurrInt ON CL.ClientID = CurrInt.ClientID    
        LEFT JOIN (    
    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount, StartDate )      
  SELECT RM.ClientID, 'TotalHired' = COUNT(RM.RequirementID)    
    FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
     INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE SS.CompanyID=@CompanyID    
     AND SS.ActionID = 7    
     AND Ms.actionTaken = 7    
     AND OAM.HiringStatusID = 2    
     AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate    
     AND RM.ClientID <> 110    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    Group by RM.ClientId     
    )CurrHire ON CL.ClientID = CurrHire.ClientID    
    LEFT JOIN (    
    SELECT  RM.ClientID, 'TotalClosedJobs' = COUNT(RM.RequirementID)    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
    AND RST.StatusID IN(3,4)        
    Group by RM.ClientId     
    ) AS CurrClosedJobs ON CurrClosedJobs.ClientID = CL.ClientID    
  
 DECLARE @PYearStartDate datetime,@PYearEndDate datetime;    
  IF @Type=1     
   BEGIN        
    SET @PYearStartDate=DATEADD (DAY, -1, @StartDate)    
    SET @PYearEndDate=DATEADD (DAY, -1, @EndDate)        
   END      
  ELSE IF @Type=2 --WEEKS    
   BEGIN       
    SET @PYearStartDate=DATEADD(day, -7 ,DATEADD(wk, DATEDIFF(wk,0,@StartDate), -1))    
    SET @PYearEndDate=DATEADD(WK, DATEDIFF(WK,0,@StartDate),-2)    
   END    
   --quater and yea2    
  ELSE IF @Type=3    
   BEGIN    
    SET @PYearStartDate= DATEADD(MONTH, DATEDIFF(MONTH, 0, @StartDate)-1, 0) --First day of previous month    
    SET @PYearEndDate= DATEADD(MONTH, DATEDIFF(MONTH, -1, @StartDate)-1, -1) --Last Day of previous month    
   END    
  ELSE IF @Type=4    
   BEGIN    
    SET @PYearStartDate=DATEADD(QQ, DATEDIFF(QQ,0, Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), 0))),0)    
    SET @PYearEndDate= Dateadd(ms,-6,Dateadd(qq, Datediff(qq,0,@StartDate), -1))        
   END    
  ELSE IF @Type=5     
   BEGIN    
    SET @PYearStartDate=DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0)    
    SET @PYearEndDate=DATEADD(s,-1,DATEADD(YY, DATEDIFF(YY,0,DATEADD(YY, DATEDIFF(YY,0,DATEADD(year,-1,@StartDate)),0))+1,-1))             
   END    
  ELSE     
   BEGIN    
    declare @dayDiff int=datediff(day,@enddate,@startdate)     
    SET @PYearEndDate=DATEADD(day,-1,@StartDate)             
    SET @PYearStartDate=DATEADD(day,@dayDiff,@PYearEndDate)        
   END    
--Select @StartDate AS PreviousStartDate,@PrvEndDate AS PreviousEndDate    
SET @EndDate = @PYearEndDate    
SET @StartDate=@PYearStartDate    
SET @EndDate=DATEADD(ms, 86399997,@EndDate)    
    
--Select @StartDate AS PreviousStartDate,@EndDate AS PreviousEndDate    
    
     TRUNCATE TABLE #ClientList    
    
  INSERT INTO #ClientList(ClientID)      
  SELECT  RM.ClientID     
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
        
   union        
    
  SELECT RM.ClientID     
    FROM MultipleSelection AS MS WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK)     
     ON SS.SelectionID = MS.SelectionID    
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)     
     ON ST.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK)     
     ON SM.SubmissionID = ST.SubmissionID    
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID         
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE Ms.CompanyID=@CompanyID     
     AND MS.ActionTaken = 3    
     AND SM.SubmissionStatus = 2    
     AND SS.ActionID >= 3    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
        
   union        
          
    
       
  SELECT RM.ClientID     
    FROM dbo.MultipleSelection AS MS WITH (NOLOCK)     
     INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
     INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
     INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID    
     INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID    
     INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
     INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID     
     INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID       
     INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE Ms.CompanyID=@CompanyID    
     AND MS.ActionTaken>= 5    
     AND (MS.ActionTaken NOT IN (8,9,10))    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))          
   union        
  SELECT RM.ClientID     
    FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
     INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE SS.CompanyID=@CompanyID    
     AND SS.ActionID = 7    
     AND Ms.actionTaken = 7    
     AND OAM.HiringStatusID = 2    
     AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate    
     AND RM.ClientID <> 110    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    
      
  TRUNCATE TABLE #UserByLocation    
  TRUNCATE TABLE #ClientAccountRequirment    
  INSERT INTO #UserByLocation    
  SELECT UserID FROM UserMaster WITH(NOLOCK)    
    INSERT INTO #ClientAccountRequirment    
    SELECT rm.RequirementID    
     FROM RequirementMaster RM WITH(NOLOCK)     
      INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID    
     WHERE CLIENT.CompanyID=@CompanyID    
     AND ((@MSPMasterID > 0 and CLIENT.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    
  Insert into #PrvClientSummary (ClientID , TotalJobs , TotalSubmission, TotalInterview, TotalHired, StartDate, EndDate,TotalClosedJobs )      
  SELECT CL.CLIENTID, PrvReq.TotalJobs, PrvSub.TotalSubmission, PrvInt.TotalInterview, PrvHire.TotalHired, @startDate as StartDate, @EndDate as EndDate,PvrclosedJobs.TotalClosedJobs    
    
  from #ClientList CL LEFT JOIN (    
  SELECT  RM.ClientID, 'Totaljobs' = COUNT(RM.RequirementID)    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
        
    Group by RM.ClientId     
    ) PrvReq ON CL.ClientID = PrvReq.ClientID    
    LEFT JOIN (    
    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )      
  SELECT RM.ClientID, 'TotalSubmission' = COUNT(RM.RequirementID)    
    FROM MultipleSelection AS MS WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK)     
     ON SS.SelectionID = MS.SelectionID    
    INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)     
     ON ST.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK)     
     ON SM.SubmissionID = ST.SubmissionID    
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID         
    INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    WHERE Ms.CompanyID=@CompanyID     
     AND MS.ActionTaken = 3    
     AND SM.SubmissionStatus = 2    
     AND SS.ActionID >= 3    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    Group by RM.ClientId     
     ) PrvSub ON CL.ClientID = PrvSub.ClientID    
      LEFT JOIN (    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount,StartDate )      
  SELECT RM.ClientID, 'TotalInterview' = COUNT(RM.RequirementID)    
    FROM dbo.MultipleSelection AS MS WITH (NOLOCK)     
     INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
     INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
     INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID    
     INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID= IM.InterviewID    
     INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID=Ms.UserID    
     INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
     INNER JOIN RequirementMaster RM WITH(NOLOCK) ON s.RequirementID = RM.RequirementID    
     INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID        
     INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE Ms.CompanyID=@CompanyID    
     AND MS.ActionTaken>= 5    
     AND (MS.ActionTaken NOT IN (8,9,10))    
     AND MS.ActionTakenDate BETWEEN  @StartDate AND @EndDate    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    Group by RM.ClientId     
     )PrvInt ON CL.ClientID = PrvInt.ClientID    
        LEFT JOIN (    
    
  --Insert into #ClientStatestics (ClientID , [Status] , TotalCount, StartDate )      
  SELECT RM.ClientID, 'TotalHired'= COUNT(RM.RequirementID)    
    FROM dbo.Selection AS S WITH (NOLOCK)    
    INNER JOIN dbo.SingleSelection SS  WITH (NOLOCK) ON SS.SelectionID = S.SelectionID    
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID    
    INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
     INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID    
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID    
    inner join UserMaster UM WITH (NOLOCK) on um.UserID=Ms.UserID    
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) on EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID    
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) on EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    LEFT JOIN Employment E  WITH (NOLOCK) on E.EmploymentOATXNID = EOATXN.EmploymentOATXNID    
    INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID    
    INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID    
    WHERE SS.CompanyID=@CompanyID    
     AND SS.ActionID = 7    
     AND Ms.actionTaken = 7    
     AND OAM.HiringStatusID = 2    
     AND isnull( E.EmploymentStartDate,oam.OfferAcceptedStartDate) BETWEEN  @StartDate AND @EndDate    
     AND RM.ClientID <> 110    
     AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
     AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
         
    Group by RM.ClientId     
    )PrvHire ON CL.ClientID = PrvHire.ClientID    
    
    LEFT JOIN (    
    SELECT  RM.ClientID, 'TotalClosedJobs' = COUNT(RM.RequirementID)    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN ClientMaster CLM WITH(NOLOCK) ON RM.ClientID=CLM.ClientID    
    LEFT JOIN RequirementStatusTxn RST WITH(NOLOCK) ON RM.RequirementID=RST.RequirementID    
    WHERE RM.CompanyID=@CompanyID    
    AND RM.CreatedDate BETWEEN  @StartDate AND @EndDate    
    AND ((@MSPMasterID > 0 and CLM.MSPMasterID = @MSPMasterID)    
     OR (@MSPMasterID = 0 and 1 = 1))    
    AND ((@ClientID > 0 and RM.ClientID = @ClientID)    
     OR (@ClientID = 0 and 1 = 1))    
    AND RST.StatusID IN(3,4)        
    Group by RM.ClientId     
    ) AS PvrclosedJobs ON PvrclosedJobs.ClientID = CL.ClientID    
  
  DROP TABLE #UserByLocation    
  DROP TABLE #ClientAccountRequirment    
  
  ;WITH CL AS (  
    SELECT T.ClientID, CM.ClientName   
    FROM #ClientList T   
    INNER JOIN ClientMaster CM WITH(NOLOCK) ON T.ClientID = CM.ClientID    
    UNION   
    SELECT 0 ClientID, '-Over all:' ClientName   
),   
PrvClientSummary AS (    
    SELECT P.ClientID,   
           CAST(P.TotalJobs AS DECIMAL(9,2)) TotalJobs,   
           CAST(P.TotalSubmission AS DECIMAL(9,2)) TotalSubmission,   
           CAST(P.TotalInterview AS DECIMAL(9,2)) TotalInterview,   
           CAST(P.TotalHired AS DECIMAL(9,2)) TotalHired,  
           CAST(P.TotalClosedJobs AS DECIMAL(9,2)) TotalClosedJobs   
    FROM #PrvClientSummary P    
    UNION ALL    
    SELECT 000 AS ClientID,   
           SUM(CAST(P.TotalJobs AS DECIMAL(9,2))) AS TotalJobs,   
           SUM(CAST(P.TotalSubmission AS DECIMAL(9,2))) AS TotalSubmission,   
           SUM(CAST(P.TotalInterview AS DECIMAL(9,2))) AS TotalInterview,   
           SUM(CAST(P.TotalHired AS DECIMAL(9,2))) AS TotalHired,  
           SUM(CAST(P.TotalClosedJobs AS DECIMAL(9,2))) TotalClosedJobs   
    FROM #PrvClientSummary P    
),  
CurrClientSummary AS(    
    SELECT C.ClientID,   
           CAST(C.TotalJobs AS DECIMAL(9,2)) AS TotalJobs,  
           CAST(C.TotalSubmission AS DECIMAL(9,2)) AS TotalSubmission,   
           CAST(C.TotalInterview AS DECIMAL(9,2)) AS TotalInterview,    
           CAST(C.TotalHired AS DECIMAL(9,2)) AS TotalHired,  
           CAST(C.TotalClosedJobs AS DECIMAL(9,2)) TotalClosedJobs  
    FROM #CurrClientSummary C    
    UNION ALL    
    SELECT 000 AS ClientID,   
           SUM(CAST(C.TotalJobs AS DECIMAL(9,2))) AS TotalJobs,  
           SUM(CAST(C.TotalSubmission AS DECIMAL(9,2))) AS TotalSubmission,  
           SUM(CAST(C.TotalInterview AS DECIMAL(9,2))) AS TotalInterview,    
           SUM(CAST(C.TotalHired AS DECIMAL(9,2))) AS TotalHired,  
           SUM(CAST(C.TotalClosedJobs AS DECIMAL(9,2))) TotalClosedJobs   
    FROM #CurrClientSummary C    
),  
RImp AS (  
    SELECT CL.ClientID,   
           CL.ClientName,   
           CAST(P.TotalJobs AS INT) AS PrvTotalJobs,   
           CAST(P.TotalSubmission AS INT) AS PrvTotalSubmission,   
           CAST(P.TotalInterview AS INT) AS PrvTotalInterview,   
           CAST(P.TotalHired AS INT) AS PrvTotalHired,   
           CAST(P.TotalClosedJobs AS INT) PvrTotalClosedJobs,    
           CAST(C.TotalJobs AS INT) TotalJobs,   
           CAST(C.TotalSubmission AS INT) TotalSubmission,   
           CAST(C.TotalInterview AS INT) TotalInterview,   
           CAST(C.TotalHired AS INT) TotalHired,  
           CAST(C.TotalClosedJobs AS INT) TotalClosedJobs,  
           [SubPerJobsPrv] = CAST(CASE WHEN P.TotalSubmission > 0 THEN (P.TotalSubmission / P.TotalJobs) ELSE 0 END AS DECIMAL(9,2)),  
           [SubToHirePrv] = CAST(CASE WHEN P.TotalSubmission > 0 AND P.TotalHired > 0 THEN (P.TotalSubmission / P.TotalHired) ELSE 0 END AS DECIMAL(9,2)),        
           [SubToInterviewPrv] = CAST(CASE WHEN P.TotalSubmission > 0 AND P.TotalInterview > 0 THEN (P.TotalSubmission / P.TotalInterview) ELSE 0 END AS DECIMAL(9,2)),        
           [InterviewToHirePrv] = CAST(CASE WHEN P.TotalHired > 0 AND P.TotalInterview > 0 THEN (P.TotalInterview / P.TotalHired) ELSE 0 END AS DECIMAL(9,2)),        
           [CloseRatePrv] = CAST(CASE WHEN P.TotalJobs > 0 THEN (10 * P.TotalJobs) / 100 ELSE 0 END AS DECIMAL(9,2)),  
           [CloseRatioPrv] = CAST(CASE WHEN P.TotalClosedJobs > 0 THEN (25 * P.TotalClosedJobs) / 100 ELSE 0 END AS DECIMAL(9,2)),  
           [SubPerJobsCurr] = CAST(CASE WHEN C.TotalSubmission > 0 THEN (C.TotalSubmission / C.TotalJobs) ELSE 0 END AS DECIMAL(9,2)),      
           [SubToHireCurr] = CAST(CASE WHEN C.TotalSubmission > 0 AND C.TotalHired > 0 THEN (C.TotalSubmission / C.TotalHired) ELSE 0 END AS DECIMAL(9,2)),      
           [SubToInterviewCurr] = CAST(CASE WHEN C.TotalSubmission > 0 AND C.TotalInterview > 0 THEN (C.TotalSubmission / C.TotalInterview) ELSE 0 END AS DECIMAL(9,2)),      
           [InterviewToHireCurr] = CAST(CASE WHEN C.TotalHired > 0 AND C.TotalInterview > 0 THEN (C.TotalInterview / C.TotalHired) ELSE 0 END AS DECIMAL(9,2)),     
           [CloseRateCurr] = CAST(CASE WHEN C.TotalJobs > 0 THEN (10 * C.TotalJobs) / 100 ELSE 0 END AS DECIMAL(9,2)),    
           [CloseRatioCurr] = CAST(CASE WHEN C.TotalClosedJobs > 0 THEN (25 * C.TotalClosedJobs) / 100 ELSE 0 END AS DECIMAL(9,2)),    
           ClientCategory = ISNULL(CM.Category, ''),     
           PriorityCategoryName = ISNULL(PCM.PriorityCategoryName, ''),    
           MSPName = ISNULL(MSP.MSPName, '')      
    FROM CL    
    LEFT JOIN PrvClientSummary P ON CL.ClientID = P.ClientID    
    LEFT JOIN CurrClientSummary C ON CL.ClientID = C.ClientID    
    LEFT JOIN ClientMaster CM ON CL.ClientID = CM.ClientID    
    LEFT JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID = CM.PriorityCategoryID    
    LEFT JOIN MSPMaster MSP WITH(NOLOCK) ON MSP.MSPMasterID = CM.MSPMasterID    
)  
SELECT    
    ClientID,  
    CASE WHEN ClientName = '-Over all:' THEN 'Over All' ELSE ClientName END AS ClientName,  
    PrvTotalJobs,   
    PrvTotalSubmission,   
    PrvTotalInterview,   
    PrvTotalHired,   
    PvrTotalClosedJobs,   
    TotalJobs,   
    TotalSubmission,   
    TotalInterview,   
    TotalHired,   
    TotalClosedJobs,   
    [SubPerJobsPrv],   
    [SubToHirePrv],   
    [SubToInterviewPrv],  
    [InterviewToHirePrv],   
    [CloseRatePrv],   
    [CloseRatioPrv],   
    [SubPerJobsCurr],   
    [SubToHireCurr],   
    [SubToInterviewCurr],   
    [InterviewToHireCurr],   
    [CloseRateCurr],   
    [CloseRatioCurr],    
    [SubPerJobsRI] = CAST(CASE WHEN [SubPerJobsPrv] <> 0 THEN ([SubPerJobsCurr] / [SubPerJobsPrv]) - 1 ELSE 0 END AS DECIMAL(9,2)),      
    [SubToHireRI] = CAST(CASE WHEN [SubToHireCurr] <> 0 THEN ([SubToHirePrv] / [SubToHireCurr]) - 1 ELSE 0 END AS DECIMAL(9,2)),      
    [SubToInterviewRI] = CAST(CASE WHEN [SubToInterviewCurr] <> 0 THEN ([SubToInterviewPrv] / [SubToInterviewCurr]) - 1 ELSE 0 END AS DECIMAL(9,2)),      
    [InterviewToHireRI] = CAST(CASE WHEN [InterviewToHireCurr] <> 0 THEN ([InterviewToHirePrv] / [InterviewToHireCurr]) - 1 ELSE 0 END AS DECIMAL(9,2)),      
    [CloseRateRI] = CAST(CASE WHEN [CloseRatePrv] <> 0 THEN ([CloseRateCurr] / [CloseRatePrv]) - 1 ELSE 0 END AS DECIMAL(9,2)),    
    [CloseRatioRI] = CAST(CASE WHEN [CloseRatioPrv] <> 0 THEN ([CloseRatioCurr] / [CloseRatioPrv]) - 1 ELSE 0 END AS DECIMAL(9,2)),    
    ClientCategory,    
    PriorityCategoryName,    
    MSPName,  
    COUNT(*) OVER () AS TotalCount  
FROM RImp t     
ORDER BY t.ClientName ASC  
OFFSET @FirstRecord ROWS    FETCH NEXT @PageSize ROWS ONLY    
OPTION(RECOMPILE);  
  
  
  
    
  --;WITH CL AS (Select T.ClientID, CM.ClientName From #ClientList T INNER JOIN ClientMaster  CM WITH(NOLOCK) ON T.ClientID = CM.ClientID    
  -- UNION Select 0 ClientID, '-Over all:' ClientName )    
  --,PrvClientSummary AS (    
  --Select P.ClientID , CAST(P.TotalJobs  as DECIMAL(9,2)) TotalJobs, CAST(P.TotalSubmission  as DECIMAL(9,2)) TotalSubmission, CAST(P.TotalInterview  as DECIMAL(9,2)) TotalInterview,  CAST(P.TotalHired  as DECIMAL(9,2)) TotalHired,CAST(P.TotalClosedJobs as DECIMAL(9,2)) TotalClosedJobs from #PrvClientSummary P    
  --UNION ALL    
  --Select 000 as ClientID , Sum(CAST(P.TotalJobs  as DECIMAL(9,2))) AS TotalJobs , SUM(CAST(P.TotalSubmission  as DECIMAL(9,2))) as TotalSubmission, SUM(CAST(P.TotalInterview  as DECIMAL(9,2))) as TotalInterview,  SUM(CAST(P.TotalHired  as DECIMAL(9,2))) as TotalHired,SUM(CAST(P.TotalClosedJobs as DECIMAL(9,2))) TotalClosedJobs from #PrvClientSummary P    
      
  --), CurrClientSummary AS(    
    
  --Select C.ClientID , CAST(C.TotalJobs  as DECIMAL(9,2)) AS TotalJobs ,  
  --CAST(C.TotalSubmission  as DECIMAL(9,2)) as TotalSubmission, CAST(C.TotalInterview  as DECIMAL(9,2)) as TotalInterview,    
  --CAST(C.TotalHired  as DECIMAL(9,2)) as TotalHired,CAST(C.TotalClosedJobs as DECIMAL(9,2)) TotalClosedJobs  
  --from #CurrClientSummary C    
  --UNION ALL    
  --Select 000 as ClientID , Sum(CAST(C.TotalJobs  as DECIMAL(9,2))) AS TotalJobs ,  
  --SUM(CAST(C.TotalSubmission  as DECIMAL(9,2))) as TotalSubmission,  
  --SUM(CAST(C.TotalInterview  as DECIMAL(9,2))) as TotalInterview,  SUM(CAST(C.TotalHired  as DECIMAL(9,2))) as TotalHired,SUM(CAST(C.TotalClosedJobs as DECIMAL(9,2))) TotalClosedJobs from #CurrClientSummary C    
      
      
  --), RImp AS (    
  --Select CL.ClientID, CL.ClientName , CAST(P.TotalJobs AS INT)  as PrvTotalJobs , CAST(P.TotalSubmission AS INT) as PrvTotalSubmission, CAST(P.TotalInterview AS INT) as PrvTotalInterview,   
  --CAST(P.TotalHired AS INT) as PrvTotalHired, --P.StartDate, P.EndDate,    
  ----C.ClientID ,     
  --CAST(P.TotalClosedJobs AS INT) PvrTotalClosedJobs,    
  --CAST(C.TotalJobs AS INT) TotalJobs, CAST(C.TotalSubmission AS INT) TotalSubmission, CAST(C.TotalInterview AS INT) TotalInterview, CAST(C.TotalHired AS INT) TotalHired --, C.StartDate, C.EndDate     
  --,CAST(C.TotalClosedJobs AS INT) TotalClosedJobs    
  --,[SubPerJobsPrv] = CAST(CASE WHEN P.TotalSubmission > 0 THEN  (P.TotalSubmission / P.TotalJobs) ELSE 0 END AS DECIMAL(9,2))       
  --,[SubToHirePrv] = CAST(CASE WHEN P.TotalSubmission > 0 and P.TotalHired > 0 THEN  (P.TotalSubmission / P.TotalHired) ELSE 0 END AS DECIMAL(9,2))        
  --,[SubToInterviewPrv] = CAST(CASE WHEN P.TotalSubmission > 0 and P.TotalInterview > 0 THEN  (P.TotalSubmission / P.TotalInterview) ELSE 0 END AS DECIMAL(9,2))        
  --,[InterviewToHirePrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalInterview > 0 THEN  ( P.TotalInterview / P.TotalHired) ELSE 0 END AS DECIMAL(9,2))        
  ----,[CloseRatePrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalJobs > 0 THEN  (P.TotalHired/P.TotalJobs) ELSE 0 END  AS DECIMAL(9,2)) *100     
  --,[CloseRatePrv] = CAST(CASE WHEN  P.TotalJobs > 0 THEN  (10 * P.TotalJobs)/100 ELSE 0 END  AS DECIMAL(9,2))     
  ----,[CloseRatioPrv] = CAST(CASE WHEN P.TotalHired > 0 and P.TotalClosedJobs > 0 THEN  (P.TotalHired/P.TotalClosedJobs) ELSE 0 END  AS DECIMAL(9,2)) *100     
  --,[CloseRatioPrv] = CAST(CASE WHEN  P.TotalClosedJobs > 0 THEN  (25 * P.TotalClosedJobs)/100 ELSE 0 END  AS DECIMAL(9,2))    
      
      
      
  --,[SubPerJobsCurr] = CAST(CASE WHEN C.TotalSubmission > 0 THEN  (C.TotalSubmission / C.TotalJobs) ELSE 0 END AS DECIMAL(9,2))      
  --,[SubToHireCurr] = CAST(CASE WHEN C.TotalSubmission > 0 and C.TotalHired > 0 THEN  (C.TotalSubmission / C.TotalHired) ELSE 0 END AS DECIMAL(9,2))      
  --,[SubToInterviewCurr] = CAST(CASE WHEN C.TotalSubmission > 0 and C.TotalInterview > 0 THEN  (C.TotalSubmission / C.TotalInterview) ELSE 0 END AS DECIMAL(9,2))      
  --,[InterviewToHireCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalInterview > 0 THEN  ( C.TotalInterview / C.TotalHired) ELSE 0 END  AS DECIMAL(9,2))     
  ----,[CloseRateCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalJobs > 0 THEN  (C.TotalHired/C.TotalJobs) ELSE 0 END AS DECIMAL(9,2))*100    
  --,[CloseRateCurr] = CAST(CASE WHEN C.TotalJobs > 0 THEN  (10 * C.TotalJobs)/100 ELSE 0 END AS DECIMAL(9,2))    
  --,[CloseRatioCurr] = CAST(CASE WHEN  C.TotalClosedJobs > 0 THEN  (25 * C.TotalClosedJobs)/100 ELSE 0 END  AS DECIMAL(9,2))    
  ----,[CloseRatioCurr] = CAST(CASE WHEN C.TotalHired > 0 and C.TotalClosedJobs > 0 THEN  (C.TotalHired/C.TotalClosedJobs) ELSE 0 END  AS DECIMAL(9,2)) *100     
    
  --,ClientCategory=ISNULL(CM.Category,'')     
  --,PriorityCategoryName=ISNULL(PCM.PriorityCategoryName,'')    
  --,MSPName=ISNULL(MSP.MSPName,'')      
  --from CL    
  --LEFT JOIN PrvClientSummary P ON CL.ClientID = P.ClientID    
  --LEFT JOIN CurrClientSummary C on CL.ClientID = C.ClientID    
  --LEFT JOIN ClientMaster CM ON CL.ClientID=CM.ClientID    
  --LEFT JOIN PriorityCategoryMaster PCM  WITH(NOLOCK) ON PCM.PriorityCategoryID=CM.PriorityCategoryID    
  --LEFT JOIN MSPMaster MSP  WITH(NOLOCK) ON MSP.MSPMasterID=CM.MSPMasterID    
  -- )    
  -- Select      
  --  ClientID ,CASE WHEN ClientName = '-Over all:' THEN 'Over All' ELSE ClientName END ClientName ,PrvTotalJobs ,PrvTotalSubmission ,PrvTotalInterview ,PrvTotalHired , PvrTotalClosedJobs, TotalJobs     
  -- ,TotalSubmission, TotalInterview, TotalHired, TotalClosedJobs, [SubPerJobsPrv], [SubToHirePrv], [SubToInterviewPrv],[InterviewToHirePrv], [CloseRatePrv],[CloseRatioPrv]    
  -- ,[SubPerJobsCurr],[SubToHireCurr],[SubToInterviewCurr],[InterviewToHireCurr],[CloseRateCurr],[CloseRatioCurr]    
  -- ,[SubPerJobsRI] = CAST(CASE WHEN [SubPerJobsPrv] <> 0 THEN  ([SubPerJobsCurr] / [SubPerJobsPrv])-1 ELSE 0 END AS DECIMAL(9,2))      
  -- ,[SubToHireRI] = CAST(CASE WHEN [SubToHirecurr]  <> 0 THEN  ([SubToHirePrv] / [SubToHireCurr])-1 ELSE 0 END AS DECIMAL(9,2))      
  -- ,[SubToInterviewRI] = CAST(CASE WHEN [SubToInterviewCurr] <> 0 THEN  ([SubToInterviewPrv] / [SubToInterviewCurr]) -1 ELSE 0 END AS DECIMAL(9,2))      
  -- ,[InterviewToHireRI] = CAST(CASE WHEN [InterviewToHireCurr] <> 0 THEN  ([InterviewToHirePrv] / [InterviewToHireCurr]) -1 ELSE 0 END AS DECIMAL(9,2))      
  -- ,[CloseRateRI] = CAST(CASE WHEN [CloseRatePrv] <> 0 THEN  ([CloseRateCurr] / [CloseRatePrv]) -1 ELSE 0 END AS DECIMAL(9,2))    
  -- ,[CloseRatioRI] = CAST(CASE WHEN [CloseRatioPrv] <> 0 THEN  ([CloseRatioCurr] / [CloseRatioPrv]) -1 ELSE 0 END AS DECIMAL(9,2))    
  -- ,ClientCategory    
  -- ,PriorityCategoryName    
  -- ,MSPName    
  --  FROM RImp t     
  --  ORDER BY t.ClientName ASC  
  --Offset @FirstRecord ROWS                      
  -- FETCH NEXT @PageSize ROWS ONLY                      
  -- OPTION(RECOMPILE); ;    
    
    DROP TABLE #PrvClientSummary;    
    DROP TABLE #CurrClientSummary;    
    DROP TABLE #ClientList;    
 SET NOCOUNT OFF    
 END TRY           
 BEGIN CATCH    
   EXEC uspErrorHandling    
 END CATCH;    
END

GO

