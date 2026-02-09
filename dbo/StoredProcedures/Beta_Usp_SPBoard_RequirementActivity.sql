CREATE PROCEDURE [Beta_Usp_SPBoard_RequirementActivity]         
/*        
Author  : Nehal.        
Created On : 05/28/2021        
Description : Get Requirement Activity Board...        
Parameters :         
Exec [Beta_Usp_SPBoard_RequirementActivity]         
  --@CompanyID = 1,         
  --@ClientAccountTypeID = 0,         
  --@LogInUserID = 1078,         
  @StartDate = '05/29/2022',         
  @EndDate = '06/04/2022'--,        
  --@udtAllREQparam udt_AllREQ_IDs READONLY       
  Changed History ------------------------------------------------------------------------        
SRNo. Date.          Modifier          Description                                                                                                                                                                      
1  07-June-2024    Srishti Gaur      Added a check for statusId CABID:10493         
2  10-June-2024    Srishti Gaur      Added a check for statusId CABID:10533       
3  23-Aug-2024     Srishti Gaur      Added Hit Ratio , Close Ratio , Fill Ration CABID:10715        
DECLARE  
*/        
@StartDate DATETIME = NULL ---'2024-01-01'        
,@EndDate DATETIME  = NULL ---'2024-12-31'   
,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY        
AS        
BEGIN        
BEGIN TRY        
  SET NOCOUNT ON;        
  SET @EndDate=CAST(@EndDate as date);        
  SET @StartDate=CAST(@StartDate as date);        
  CREATE Table #AllReqIDs(RequirementID INT);        
  CREATE Table #TotalActualRequirements(RequirementID INT);  
    
  
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);        
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]        
    ON #AllReqIDs ([RequirementID]);        
  
  DECLARE @CalculateForOpenPos INT        
    ,@CalculateForActiveOpenPos INT        
    ,@NewRequirementCount INT        
    ,@OpenPos INT        
    ,@ActiveReqCount INT        
    ,@ActiveOpenPos INT       
 ,@CloseRatio DECIMAL(8,2)      
 ,@HitRatio DECIMAL(8,2)      
 ,@FillRatio DECIMAL(8,2)      
  SELECT @CalculateForOpenPos=count(0)         
  FROM Selection S WITH(NOLOCK)        
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID        
   INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID        
   INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID        
   INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID        
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID        
   INNER JOIN #AllReqIDs TCAR WITH (NOLOCK) ON TCAR.RequirementID = RM.RequirementID        
   INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID        
  WHERE CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate        
  SELECT @CalculateForActiveOpenPos=count(0)         
  FROM Selection S WITH(NOLOCK)        
   INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID        
   INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK) ON OTXN.MultipleSelectionID=MS.MultipleSelectionID        
   INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK) ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID        
   INNER JOIN Employment E WITH(NOLOCK) ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID        
   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID        
   INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID        
  WHERE RM.RequirementID IN (        
    SELECT s.RequirementID         
    FROM Selection S WITH(NOLOCK)        
     INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=S.SelectionID        
    WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate        
    )        
  SELECT @NewRequirementCount = COUNT(RM.RequirementID),        
    @OpenPos=(sum(rm.PositionsOpened)-ISNULL(@CalculateForOpenPos,0))        
  FROM RequirementMaster RM WITH (NOLOCK)        
   INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID        
   INNER JOIN RequirementDates RD ON RM.RequirementID = RD.RequirementID        
  WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate         
  
  SELECT @ActiveReqCount=COUNT(RM.RequirementID),        
    @ActiveOpenPos=(sum(rm.PositionsOpened) - ISNULL(@CalculateForActiveOpenPos,0))        
  FROM RequirementMaster RM WITH (NOLOCK)         
   INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID        
  WHERE RM.RequirementID IN (        
     SELECT s.RequirementID         
     FROM Selection S WITH(NOLOCK)        
     INNER JOIN MultipleSelection MS WITH(NOLOCK)        
      ON MS.SelectionID=S.SelectionID        
     WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate        
    )        
  ---SELECT  @CalculateForOpenPos, @CalculateForActiveOpenPos        
  DECLARE @ActualTotalRequirement int  = 0,@AnsweredRequirement int  = 0 , @ResponseRate DECIMAL(5,2) = 0.0     
  
  INsert into #TotalActualRequirements(RequirementID)  
   SELECT DISTINCT RM.RequirementID         
     FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID        
      INNER JOIN RequirementDates RD ON RM.RequirementID = RD.RequirementID        
      INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID        
     WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate         
       AND RST.Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533    
  
    Select @AnsweredRequirement = Count(DISTINCT t.RequirementID)  
   from [VW_Submission] v WITH(NOLOCK)   
   INNER JOIN #TotalActualRequirements t ON  v.RequirementID = t.RequirementID   
   INNER JOIN #AllReqIDs Allreq ON  v.RequirementID = Allreq.RequirementID   
   WHERE v.SubmissionStatus = 2       
    and CAST(v.ActionTakenDate as DATE) BETWEEN  @StartDate AND @EndDate      
  
 SELECT @ActualTotalRequirement = count(1) from #TotalActualRequirements   
    
  
  DECLARE @Hired INT = 0, @CloseReqs INT  = 0       
  SELECT @Hired = COUNT(1)      
  FROM [dbo].[VW_Hired] vwh      
   INNER JOIN #AllReqIDs Allreq ON  vwh.RequirementID = Allreq.RequirementID   
  WHERE ActionTakenDate BETWEEN @StartDate AND @EndDate      
    and  vwh.StatusID not in (5,7,8,10,12,13,14,15)       
        
  SELECT @CloseReqs = Count(DISTINCT RM.RequirementID) FROM RequirementMaster RM      
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID       
   INNER JOIN RequirementDates RD ON RM.RequirementID = RD.RequirementID        
   INNER JOIN #AllReqIDs t ON RM.RequirementID = t.RequirementID        
    Where RST.StatusID = 3     
     and CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate      
        
      
   SET @ResponseRate = CASE WHEN @ActualTotalRequirement=0 THEN 0 ELSE (CAST(@AnsweredRequirement as DECIMAL(8,2)) / CAST(@ActualTotalRequirement as DECIMAL(8,2)))*100  END       
   SET @HitRatio = CASE WHEN @ActualTotalRequirement=0 THEN 0 ELSE (CAST(@Hired as DECIMAL(8,2)) / CAST(@ActualTotalRequirement as DECIMAL(8,2)))*100  END  --CABID:10715      
       
   IF @CloseReqs = 0    
   BEGIN    
    SET @FillRatio = 0.0    
    SET @CloseRatio = 0.0    
   END    
   ELSE    
   BEGIN    
    SET @FillRatio =CASE WHEN @CloseReqs=0 THEN 0 ELSE  (CAST(@Hired as DECIMAL(8,2)) /  CAST(@CloseReqs as DECIMAL(8,2))  )*100 END  --CABID:10715       
    SET @CloseRatio = CASE WHEN @ActualTotalRequirement=0 THEN 0 ELSE (CAST(@CloseReqs as DECIMAL(8,2)) / CAST(@ActualTotalRequirement as DECIMAL(8,2)) )*100 END  --CABID:10715       
 END    
    
     
       
  SELECT @NewRequirementCount As 'NewRequirementCount',         
    @OpenPos As 'OpenPosition',        
    @ActiveReqCount As 'ActiveNewRequirementCount',        
    @ActiveOpenPos As 'ActiveOpenPosition',        
    @AnsweredRequirement as 'AnsweredRequirement',        
    @ResponseRate as 'ResponseRate',      
 @ActualTotalRequirement as 'ActualTotalRequirement',      
 @HitRatio as 'HitRatio',        
 @CloseRatio as 'CloseRatio',        
 @FillRatio as 'FillRatio',  
 @Hired as 'Hired',  
 @CloseReqs as 'CloseReqs';        
    
  SELECT  SM.StatusName,        
    SM.StatusID,         
    Count(0) AS RequirementCount         
  FROM RequirementMaster RM WITH (NOLOCK)        
    INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID        
    INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusID=RST.StatusID        
    INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID        
    INNER JOIN RequirementDates RD WITH(NOLOCK) ON RM.RequirementID = RD.RequirementID        
  WHERE CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate        
  GROUP BY SM.StatusName, SM.StatusID        
  ORDER BY SM. StatusName;        
      
      
  DROP TABLE #AllReqIDs;        
  DROP TABLE #TotalActualRequirements;        
SET NOCOUNT OFF        
END TRY        
BEGIN CATCH        
  EXEC uspErrorHandling        
END CATCH;        
END

GO

