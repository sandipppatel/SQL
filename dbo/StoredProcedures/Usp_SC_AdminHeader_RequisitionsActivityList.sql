         
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_RequisitionsActivityList]        
-- =============================================        
-- | Author        | Date       | Description                                             |
-- |---------------|------------|---------------------------------------------------------|
-- | Ravisha Joshi | 17/05/2024 | Created: Requirement listing for Filterable Activities  |
-- | Haresh Kyada  | 06/08/2025 | Added Pfizer ClientID-based conditional filter logic    |
		-- =========================================================================================
		-- Pfizer ClientID Logic:
		-- 1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.
		-- 2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).
		-- 3. Else (for other clients), allow all (1 = 1).
		-- 4. Ensure RM.ClientID = @ClientID always.

/* EXEC Usp_SC_AdminHeader_RequisitionsActivityList        
@PageNo = 1,        
@PageSize = 20,        
@ClientID = 227,        
@RequirementID = 0,        
@DepartmentID = 0,        
@StartDate = '01/01/2019',        
@EndDate = '05/31/2025',        
@LocationID = NULL,        
@StatusID ='All' --'1,7',        
@TileID =1,  --1:New Requisition 2:New Position 3:Filled Requisition 4:Filled Position  
@CompanyID = 0,        
@OrderBy = 'HiringManagers',        
@SortBy = 0 --Asc=0 ,desc=1        
,@SearchText =null        
,@FilterText =NULL        
,@CostCenterNumber INT = NULL      
*/        
-- =============================================         
--DECLARE        
@PageNo INT= 1,        
@PageSize INT= 20,        
@ClientID INT= 0,   --227     
@RequirementID INT= 0,        
@DepartmentID INT= 0,        
@StartDate DATETIME= NULL,--'01/01/2024',        
@EndDate DATETIME= NULL,--'12/31/2024',        
@LocationID VARCHAR(2000)= '0',        
@StatusID VARCHAR(100)= NULL,--'All',        
@TileID INT = 0,        
@CompanyID INT = 14,        
@OrderBy VARCHAR(20) = 'HiringManagers',        
@SortBy BIT = 0 --Asc=0 ,desc=1        
,@SearchText VARCHAR(150) = '""'        
,@FilterText VARCHAR(250) = NULL        
,@CostCenterNumber INT = 0      
AS        
BEGIN        
-- -- SET NOCOUNT ON added to prevent extra result sets from        
-- -- interfering with SELECT statements.        
 SET NOCOUNT ON;        
        
    -- Insert statements for procedure here        
BEGIN TRY        
        
   DECLARE @FirstRec INT, @SCNT INT= 1, @CompanyUserTypeID INT = 0        
      DECLARE @PfizerID INT=0
			 select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1  

    
   SELECT @FirstRec = (@PageNo - 1) * @PageSize;        
         CREATE TABLE #BasicSearchRequirement(RequirementID INT);        
         CREATE TABLE #BasicSearchRequirementID(RequirementID INT);        
         CREATE TABLE #TempRequirementIDs(RequirementID INT);        
       DECLARE @tblCondition as table(id int,data varchar(50))                      
    DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)                      
                      
    INSERT INTO @tblCondition (ID,data)                      
    SELECT id,data FROM dbo.split(@FilterText,'_')                       
                        
    SELECT @Condition=data FROM @tblCondition WHERE Id=2                      
    SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1                      
    SELECT @Value=data FROM @tblCondition  WHERE Id=3        
      
  IF (@SearchText is null)                      
     BEGIN                      
   SET @SearchText='""'                      
     END                      
    IF(@Value IS NULL)                      
     BEGIN                      
   SET @Value='""'                      
     END                      
    ELSE                      
     BEGIN                      
   SET @Value='"'+@value+'"'                      
     END        
     
   IF @LocationID = 'null'        
         OR @LocationID = '0'        
         OR @LocationID = ''        
         OR @LocationID = '1'        
          BEGIN        
              SET @LocationID = NULL;        
          END;        
           
       
        
   IF @StartDate IS NULL        
                OR @StartDate = ''        
   BEGIN        
       SET @StartDate = DATEADD(YEAR, -10, GETDATE());        
   END;        
         IF @EndDate IS NULL        
                OR @EndDate = ''        
            BEGIN        
                SET @EndDate = GETDATE();        
            END;        
        
   DECLARE @InputStatusID VARCHAR(100) = NULL;          
    SET @InputStatusID = @StatusID;          
    IF @InputStatusID = '0'          
    BEGIN          
    SET @InputStatusID = NULL;          
    END          
          
    IF @StatusID = '0'          
    BEGIN          
    SET @StatusID = NULL;          
    END          
     ELSE IF @StatusID = 'All'          
    BEGIN          
    SET @StatusID =  STUFF(          
                         (          
                             SELECT ', '+ CAST(StatusID AS VARCHAR(5))          
                             FROM StatusMaster  WITH (NOLOCK)  WHERE   
        (@TileID = 14 AND StatusID = 10) OR (@TileID <> 14 AND StatusID <> 10)        
                             FOR XML PATH('')          
                         ), 1, 1, '')          
    END    
  
   -- TileID IN (3,5,7,11,26)  
   SELECT RM.RequirementID  
INTO #ReqStatusLog  
FROM VW_SC_GetRequirementStatusLog RM WITH (NOLOCK)  
INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID AND RST.StatusID <> 10 
INNER JOIN RequirementMAster R WITH(NOLOCK) ON R.RequirementID=RM.RequirementID
WHERE ((@PfizerID=@ClientID AND R.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  R.ClientID = @ClientID AND
		   -- Closed Tile Logic
        ((@TileID = 7 AND RM.StatusID = CASE 
                                          WHEN R.CompanyID = 14 THEN 2 
                                          ELSE 3 
                                       END)
        -- On Hold Tile Logic
     OR (@TileID = 26 AND RM.StatusID = CASE 
                                          WHEN R.CompanyID = 14 THEN 3 
                                          ELSE 2 
                                       END)
        -- Default: use provided @StatusID list
     OR (@TileID NOT IN (7,26) 
          AND RM.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID, ',')))
      ) 
  AND CONVERT(DATE, RM.CreatedDate) BETWEEN CONVERT(DATE, ISNULL(@StartDate, RM.CreatedDate))   
                                     AND CONVERT(DATE, ISNULL(@EndDate, RM.CreatedDate));  
          
  -- TileID = 27  
  SELECT S.RequirementID  
 INTO #ReqSubmission  
  FROM [dbo].[VW_SC_AdminHeader_SUBMISSION] S WITH(NOLOCK)  
 WHERE CAST(S.ActionTakenDate AS DATE)         
    BETWEEN CAST(ISNULL(@StartDate, S.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, S.ActionTakenDate) AS DATE) AND S.SubmissionStatus = 2  
  
 -- TileID = 29  
 SELECT I.RequirementID  
 INTO #ReqInterview  
  FROM [dbo].[VW_SC_AdminHeader_ScheduledInterview] I WITH(NOLOCK)  
  INNER JOIN [dbo].[VW_SC_AdminHeader_Submission] S ON S.RequirementID =I.RequirementID AND S.SubmissionStatus = 2        
  WHERE CAST(I.InterviewDateTime AS DATE)         
  BETWEEN CAST(ISNULL(@StartDate, I.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, I.InterviewDateTime) AS DATE)        
      
                
            INSERT INTO #BasicSearchRequirementID        
                SELECT DISTINCT RM.RequirementID        
                FROM RequirementMaster RM WITH (NOLOCK)                        
     INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID        
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID        
     LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK)   
  ON ReqLocation.RequirementID = RM.RequirementID        
    WHERE   
 (  
        (@TileID = 1 AND RD.CreatedDate BETWEEN @StartDate AND @EndDate  
  AND RST.StatusID <> 10  
  )  
  OR   
  (@TileID IN(3,5,7,11,26) AND EXISTS (  
                SELECT 1 FROM #ReqStatusLog RSL WHERE RSL.RequirementID = RM.RequirementID  
            ))  
  OR  
  (@TileID = 27 AND EXISTS (  
                SELECT 1 FROM #ReqSubmission RSL WHERE RSL.RequirementID = RM.RequirementID  
            ))  
  OR (@TileID = 29 AND EXISTS (  
   SELECT 1 FROM #ReqInterview RI WHERE RI.RequirementID = RM.RequirementID  
  ))   
    )  
  AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
        and  RM.ClientID = @ClientID            
               
     --select Count(0) from #BasicSearchRequirementID  
  --------------------------------------------------------------------------------------------        
                       INSERT INTO #BasicSearchRequirement        
                    SELECT DISTINCT *        
                    FROM #BasicSearchRequirementID;        
            CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON #BasicSearchRequirementID(RequirementID DESC);        
          
  --select Count(0) from #BasicSearchRequirement  
    
  
   ------ Requirement Wise Search -----------        
             IF @RequirementID IS NOT NULL        
                AND @RequirementID <> 0        
                 BEGIN        
                     INSERT INTO #BasicSearchRequirement        
                            SELECT DISTINCT        
                                   RM.RequirementID        
        FROM RequirementMaster RM WITH (NOLOCK)        
                            WHERE RM.RequirementID = @RequirementID;                                      
                     SET @SCNT = @SCNT + 1;        
                 END;        
        
    ------ Department of Requirement Search -----------        
             IF @DepartmentID IS NOT NULL        
                AND @DepartmentID <> 0        
                 BEGIN        
                     INSERT INTO #BasicSearchRequirement        
                            SELECT DISTINCT        
                                   RM.RequirementID        
                            FROM RequirementMaster RM WITH (NOLOCK)        
                                 WHERE RM.DepartmentID = @DepartmentID
								  AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
									and  RM.ClientID = @ClientID  
                     SET @SCNT = @SCNT + 1;        
                 END;        
        
  ------ Cost Center Number of Requirement Search -----------        
             IF @CostCenterNumber IS NOT NULL        
                AND @CostCenterNumber <> ''        
                 BEGIN        
                     INSERT INTO #BasicSearchRequirement        
                            SELECT DISTINCT        
                                   RM.RequirementID        
                            FROM RequirementMaster RM WITH (NOLOCK)        
                                 WHERE RM.CostCenterNumber = @CostCenterNumber 
								  AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
								and  RM.ClientID = @ClientID  
                     SET @SCNT = @SCNT + 1;        
                 END;        
                   
         ------ Location Wise Search -----------        
             IF (@LocationId IS NOT NULL)        
                 BEGIN        
      --PRINT @LocationName        
                     INSERT INTO #BasicSearchRequirement        
                            SELECT DISTINCT        
                                   RM.RequirementID        
                            FROM RequirementMaster RM WITH (NOLOCK)        
      LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID        
                            WHERE (ReqLocation.StateID IN (SELECT Data FROM dbo.Split(@LocationId, ',')))  
								 AND ((@PfizerID=@ClientID AND RM.CompanyID = 14)OR(@PfizerID<>@ClientID AND 1=1))                             
								and  RM.ClientID = @ClientID  
                     SET @SCNT = @SCNT + 1;        
                 END;        
      
   
           
   ;WITH CTE        
               AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN, RequirementID FROM #BasicSearchRequirement)        
                         
   INSERT INTO #TempRequirementIDs        
                         SELECT DISTINCT CTE.RequirementID        
                         FROM CTE        
                         WHERE RN = @SCNT;        
        
   DECLARE @newReqHired INT = 0, @activeReqPos INT = 0, @activePos INT = 0         
   IF @StatusID IS NOT NULL        
                 BEGIN            
      IF @TileID IN (3,5,7)        
      BEGIN        
       SELECT @newReqHired = COUNT(DISTINCT dh.MultipleSelectionID)        
       FROM #TempRequirementIDs bsm        
       INNER JOIN [VW_DIrectHired] dh WITH (NOLOCK) ON bsm.RequirementID = dh.RequirementID        
          INNER JOIN RequirementDates RD WITH (NOLOCK) ON dh.RequirementID = RD.RequirementID        
       WHERE dh.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))        
             AND dh.ActionID = 7        
             AND dh.actionTaken = 7        
          AND dh.HiringStatusID = 2                             
        
       SELECT @activeReqPos = ISNULL(SUM(PositionsOpened), 0)        
       FROM dbo.RequirementMaster RM WITH (NOLOCK)        
            INNER JOIN #TempRequirementIDs bsm ON bsm.RequirementID = RM.RequirementID        
        
        SET @activePos = @activeReqPos - @newReqHired        
         END          
      IF @TileID NOT IN (3,5,7)        
      BEGIN        
       SELECT @newReqHired = COUNT(distinct dh.MultipleSelectionID)        
        FROM #TempRequirementIDs bsm        
        INNER JOIN [VW_DIrectHired] dh WITH (NOLOCK) ON bsm.RequirementID = dh.RequirementID        
        INNER JOIN RequirementDates RD WITH (NOLOCK) ON dh.RequirementID = RD.RequirementID        
                                                                --AND RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))                    
       WHERE  dh.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))        
             AND dh.ActionID = 7        
             AND dh.actionTaken = 7        
          AND dh.HiringStatusID = 2                   
          AND ((CAST(dh.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, RD.CreatedDate) AS DATE)         
          AND CAST(ISNULL(@EndDate, RD.CreatedDate) AS DATE) AND ISNULL(dh.EmploymentStartDate, dh.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate))        
        
       SELECT @activeReqPos = ISNULL(SUM(PositionsOpened), 0)        
       FROM dbo.RequirementMaster RM WITH (NOLOCK)        
            INNER JOIN #TempRequirementIDs bsm ON bsm.RequirementID = RM.RequirementID        
              
        SET @activePos = @activeReqPos - @newReqHired        
      END          
                 END;        
             ELSE        
             IF @StatusID IS NULL        
                 BEGIN        
                     SELECT @newReqHired = COUNT(DISTINCT dh.MultipleSelectionID)        
       FROM #TempRequirementIDs bsm        
       INNER JOIN [VW_DIrectHired] dh WITH (NOLOCK) ON bsm.RequirementID = dh.RequirementID        
        INNER JOIN RequirementDates RD WITH (NOLOCK) ON dh.RequirementID = RD.RequirementID        
                                                                ---AND ((@TileID NOT IN (16,14,5,6) AND RST.StatusID <> 7) OR (@TileID IN (16,14,5,6) AND RST.StatusID = 7))        
                    
       WHERE ((@TileID NOT IN (16,14,5,6) AND dh.StatusID <> 10) OR (@TileID IN (16,14,5,6) AND dh.StatusID = 10))        
             AND dh.ActionID = 7        
             AND dh.actionTaken = 7        
          AND dh.HiringStatusID = 2           
                 END;        
   ;WITH CTE1 AS (        
   SELECT DISTINCT RM.RequirementID,        
                    RM.RequirementCode,        
                    JobLocation = COALESCE(ReqLocation.City +', ', '')+COALESCE(ReqLocation.StateShortName+' ', '')+ISNULL(ReqLocation.ZIPCode, ''),        
                    JT.JobTitleText,        
                    CLM.ClientName,        
     CLM.ParentClientID, --Nehal Client - Parent-Child        
                    clm.IsVisible,        
     RD.CreatedDate,        
                    RD.ModifiedDate,        
                    SearchString = STUFF(        
                         (        
                             SELECT ', '+SearchString        
                             FROM RequirementSearchString RSS WITH (NOLOCK)        
                             WHERE RSS.RequirementID = RM.RequirementID        
                             FOR XML PATH('')        
            ), 1, 1, ''),        
                    RUC.RequirementUpdateClientText,        
     RR.BillRateFromClient,        
                    RR.PayRateToCandidate,        
     RR.BillRateFromClientCurrencyID,        
     BillRateFromClientCurrencyCode = (        
     SELECT ISNULL(        
      (        
       SELECT TOP 1 cum.Code FROM CurrencyMaster cum WITH(NOLOCK) WHERE cum.CurrencyID = RR.BillRateFromClientCurrencyID)        
      , 'USD')        
     ),        
     RR.PayRateToCandidateCurrencyID,        
        PayRateToCandidateCurrencyCode = (SELECT        
       ISNULL((SELECT TOP 1        
         cum.Code        
        FROM CurrencyMaster cum WITH(NOLOCK)        
        WHERE cum.CurrencyID = RR.PayRateToCandidateCurrencyID)        
       , 'USD')),        
                    RequirementCloseTentativeDate = ISNULL(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),        
     TentativeDate = FORMAT(RM.TentativeDate, 'MM/dd/yyyy'),        
                    Owners = STUFF(        
                                  (        
                                      SELECT ', '+UM.DisplayUserName        
                                      FROM RequirementAssignTxn RAS WITH (NOLOCK)        
                                           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID        
                                      WHERE ras.IsRequirementAssignedActive = 1        
                                            AND RAS.RequirementID = RM.RequirementID        
                                                   
           AND UM.IsActive = 1 -- Added IsActive flag because we should not be displaying assigned users that are inactive        
                                      --                                AND (ras.CompanyID=1          
                                      --or ras.CompanyID = @CompanyID)        
                                      FOR XML PATH('')        
                                  ), 1, 1, ''),        
     TotalSubmission = (        
      SELECT SUM(TotalSubmission)        
      FROM vw_TotalSubmission TSubmission WITH (NOLOCK)        
      WHERE TSubmission.RequirementID = RM.RequirementID        
            
     ),        
     ReadyToSubmit = (        
      SELECT SUM(RTS.ReadyToSubmit)        
      FROM vw_ReadyToSubmit RTS WITH (NOLOCK)        
      WHERE RTS.RequirementID = RM.RequirementID        
           
     ),        
     ActiveSubmission = (        
      SELECT SUM(ASb.ActiveSubmission)        
      FROM vw_ActiveSubmission ASb WITH (NOLOCK)        
      WHERE ASb.RequirementID = RM.RequirementID        
           
     ),        
                    RequiredSubmission = ISNULL(        
                          (        
                              SELECT(CASE        
                                         WHEN PositionsOpened = 0        
                                              OR PositionsOpened IS NULL        
                                         THEN CASE        
                                                  WHEN Slots = 0        
                                                 OR Slots IS NULL        
                                                  THEN 1 - SUM(ISNULL(ASb.ActiveSubmission, 0))        
                                                  ELSE Slots - SUM(ISNULL(ASb.ActiveSubmission, 0))        
                                              END        
                                         ELSE CASE        
                                                  WHEN Slots = 0        
                                                       OR Slots IS NULL        
                                                  THEN PositionsOpened - SUM(ISNULL(ASb.ActiveSubmission, 0))        
                                                  ELSE(PositionsOpened * Slots) - SUM(ISNULL(ASb.ActiveSubmission, 0))        
                                              END        
                                     END)        
            FROM vw_ActiveSubmission ASb WITH (NOLOCK)        
    WHERE ASb.RequirementID = RM.RequirementID        
                                    
                              GROUP BY ASb.RequirementID        
                          ), 0),        
     MailIn =         
     (        
      SELECT COUNT(requirementID)        
      FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)        
       LEFT OUTER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID        
       LEFT OUTER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID        
       LEFT OUTER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = rvcCan.CandidateID        
      WHERE RequirementID IS NOT NULL        
       AND RequirementID = rm.RequirementID        
       AND EmailFrom <> 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'        
       
     ),        
     MailOut =         
     (        
      SELECT COUNT(requirementID)        
      FROM dbo.vw_EmailToCandidate etc WITH (NOLOCK)        
       LEFT OUTER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID        
      WHERE RequirementID = rm.RequirementID        
           
     ),                            
                    ReqPriorSort.IsPriority,        
                    IsSearchPriority = ISNULL(ReqPrioritySearch.IsSearchPriority, 0),        
                    Approved = CONVERT( BIT, (CASE        
                                                  WHEN RUT.IsTLApproved = 1        
                                                       AND Rut.IsRCApproved = 1        
                                                  THEN 1        
                                                  ELSE 0        
                                              END)),        
                    (SELECT top 1 RST.StatusName from VW_GetRequirementStatusLog RST WITH (NOLOCK)         
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))) AS StatusName,        
                    DueDate = CASE        
                        WHEN RM.DueDate IS NOT NULL        
                        THEN FORMAT(RM.DueDate, 'MM/dd/yyyy')        
                        ELSE '-'        
                    END,        
                    IsPipelineReq = CONVERT(BIT, 0),        
                    TotalRejected =        
     (        
      SELECT SUM(vRJT.TotalRejected)        
      FROM vw_TotalRejected vRJT WITH (NOLOCK)        
      WHERE vRJT.RequirementID = RM.RequirementID        
        
     ),        
                    CallConfirmedOnPriority =        
     (        
      SELECT COUNT(0)        
      FROM Selection S WITH (nolock)        
      LEFT JOIN        
      (        
       SELECT CandidateID,        
        RequirementID,        
        COUNT(0) AS cnt        
       FROM CandidateCallConversationTxn cct WITH (NOLOCK)        
       GROUP BY CandidateID,        
         RequirementID        
      ) CCall ON CCall.CandidateID = s.CandidateID        
       AND CCall.RequirementID = s.RequirementID        
      WHERE s.PriorityID = 1        
       AND s.RequirementID = rm.RequirementID        
       AND CCall.cnt IS NULL        
     ),        
                    IfAttachment = (CASE        
                                        WHEN @ClientID = 0        
                                             OR @ClientID IS NULL        
                                        THEN CASE        
                                                 WHEN EXISTS        
                                   (        
                                       SELECT 1        
       FROM RequirementAttachment RA WITH (NOLOCK)        
                                       WHERE RA.RequirementID = RM.RequirementID        
                                   )        
                                                 THEN 1        
                                                 ELSE 0        
                                             END        
                                        ELSE CASE        
                                                 WHEN EXISTS        
                                  (        
                    SELECT 1        
                                       FROM RequirementAttachment RA WITH (NOLOCK)        
                                            INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RA.RequirementID = RM.RequirementID        
            
                                   )        
                                                 THEN 1        
                                                 ELSE 0        
                                             END        
                                  END),        
               RM.ClientJobCode,        
                    HiringManagers = STUFF(        
                                          (        
                                              SELECT CASE        
                                                         WHEN EXISTS        
                                              (        
                                                  SELECT 1        
                                                  FROM DepartmentMaster DM WITH (NOLOCK)        
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID        
                                              )        
                                                         THEN ', '+CHMM.ClientHiringManagerName+' - '+        
                                              (        
                                                  SELECT DM.DepartmentName        
                                                  FROM DepartmentMaster DM WITH (NOLOCK)        
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID        
                                              )        
                                                         ELSE ', '+CHMM.ClientHiringManagerName        
                                                     END        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
                                              WHERE RM.RequirementID = RHMT.RequirementID        
                                              FOR XML PATH('')        
                                          ), 1, 1, ''),        
     --RM.PositionsOpened,        
                    CASE WHEN @TileID IN (3,4) THEN        
      ISNULL((SELECT COUNT(OAM.OfferAcceptedID)        
      FROM  Selection S WITH (NOLOCK)         
       INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID        
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID         
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID        
       INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID        
      WHERE S.RequirementID = RM.RequirementID         
       AND SS.ActionID = 7        
       AND Ms.actionTaken = 7        
       AND OAM.HiringStatusID = 2), 0)        
      WHEN @TileID IN (7,8) THEN        
      RM.PositionsOpened        
      WHEN @TileID IN (1,2) THEN        
      ABS(RM.PositionsOpened - ISNULL((SELECT COUNT(DISTINCT S.RequirementID)        
      FROM  Selection S WITH (NOLOCK)         
       INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID        
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID         
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID        
       INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID        
       INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID        
       LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID        
      WHERE S.RequirementID = RM.RequirementID         
       AND SS.ActionID = 7        
       AND Ms.actionTaken = 7        
       AND OAM.HiringStatusID = 2  AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate), 0))        
      ELSE        
      ABS(RM.PositionsOpened - ISNULL((SELECT COUNT(DISTINCT S.RequirementID)        
      FROM  Selection S WITH (NOLOCK)         
       INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID        
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID         
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID        
       INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID        
      WHERE S.RequirementID = RM.RequirementID         
       AND SS.ActionID = 7        
       AND Ms.actionTaken = 7        
       AND OAM.HiringStatusID = 2), 0))        
       END         
      AS PositionsOpened,        
     JobDepartment = (        
      SELECT ISNULL(DepartmentName, '')        
      FROM DepartmentMaster WITH (NOLOCK)        
      WHERE DepartmentID = RM.DepartmentID        
     ),        
     RemoteOptionTypeText = ROTM.DisplayText,        
     ROTM.RemoteOptionTypeID,        
     PriorityReq = ReqPriorSort.RequirementID,        
     HiringManagersUserIDs = STUFF(        
                                          (        
                                              SELECT ', '+ CAST(UMHM.UserID AS VARCHAR)        
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)        
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID        
               INNER JOIN UserMaster UMHM WITH(NOLOCK) ON UMHM.UserEmail = CHMM.Email        
                                              WHERE RM.RequirementID = RHMT.RequirementID        
                                              FOR XML PATH('')        
                                          ), 1, 1, ''),        
     JTM.JobTypeText AS JobType,        
     RM.PositionsOpened AS RequirementPositionsOpened, -- Anthony Mallgren - CAB 7939 - Added for # of # format for positions         
     RM.RequirementDuration,        
      (SELECT top 1 RST.CreatedDate from VW_GetRequirementStatusLog RST WITH (NOLOCK)         
     WHERE RM.RequirementID = RST.RequirementID AND RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Split(@StatusID,','))) as StatusLogDate,        
     Submissions = (        
     SELECT COUNT(MultipleSelectionID)        
            FROM [dbo].[VW_Submission] S WITH (NOLOCK)          
   WHERE S.RequirementID = RM.RequirementID AND CAST(S.ActionTakenDate AS DATE)         
    BETWEEN CAST(ISNULL(@StartDate, S.ActionTakenDate) AS DATE)         
    AND CAST(ISNULL(@EndDate, S.ActionTakenDate) AS DATE) AND S.SubmissionStatus = 2        
     ),        
     CountSubmissionAndInteriew = CASE         
     WHEN @TileID = 27 THEN (        
       SELECT COUNT(S.MultipleSelectionID)        
       FROM [dbo].[VW_Submission] S WITH (NOLOCK)          
      WHERE S.RequirementID = RM.RequirementID AND CAST(S.ActionTakenDate AS DATE)         
       BETWEEN CAST(ISNULL(@StartDate, S.ActionTakenDate) AS DATE)         
       AND CAST(ISNULL(@EndDate, S.ActionTakenDate) AS DATE) AND S.SubmissionStatus = 2        
     )         
     WHEN @TileID = 28 THEN (        
       select COUNT(distinct I.InterviewID) FROM [dbo].[VW_ScheduledInterview] I        
      INNER JOIN [dbo].[VW_Submission] S ON S.RequirementID =RM.RequirementID AND CAST(S.ActionTakenDate AS DATE)         
       BETWEEN CAST(ISNULL(@StartDate, S.ActionTakenDate) AS DATE) AND CAST(ISNULL(@EndDate, S.ActionTakenDate) AS DATE) AND S.SubmissionStatus = 2        
      WHERE I.RequirementID = RM.RequirementID --AND I.InterviewResultID = 3        
     )         
     WHEN @TileID = 29 THEN (        
       select COUNT(distinct I.InterviewDetailID) FROM [dbo].[VW_ScheduledInterview] I          
      INNER JOIN [dbo].[VW_Submission] S ON S.RequirementID =RM.RequirementID AND S.SubmissionStatus = 2        
      WHERE I.RequirementID = RM.RequirementID --AND I.InterviewResultID = 3        
       AND CAST(I.InterviewDateTime AS DATE)         
      BETWEEN CAST(ISNULL(@StartDate, I.InterviewDateTime) AS DATE) AND CAST(ISNULL(@EndDate, I.InterviewDateTime) AS DATE)        
     )         
     ELSE        
     0        
     END        
        
        
    FROM #TempRequirementIDs bsm        
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID        
    --INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID        
    --INNER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID          
    INNER JOIN JobTypeMaster JTM WITH (NOLOCK) ON RM.JobTypeID = JTM.JobTypeID        
    LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID        
    LEFT JOIN vw_SC_AdminHeader_RequirementLocation AS ReqLocation WITH (NOLOCK)   
  ON ReqLocation.RequirementID = RM.RequirementID         
    LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID        
    LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID        
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID        
    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID        
    LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID        
    LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID            
    LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON RM.RemoteOptionTypeID = ROTM.RemoteOptionTypeID -- Adding remote status | Anthony Mallgren, Feb 2021, CAB 3683            
    LEFT OUTER JOIN        
    (        
     SELECT RequirementID,        
      MAX(PriorityDateFrom) AS PriorityDateFrom,        
      IsPriority        
     FROM RequirementPriorityStartDate WITH (NOLOCK)        
     WHERE IsPriority = 1        
     GROUP BY RequirementID,        
       IsPriority        
    ) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID        
    LEFT OUTER JOIN        
    (        
     SELECT RequirementID,        
      IsSearchPriority        
     FROM RequirementPriorityTxn WITH (NOLOCK)        
     WHERE IsSearchPriority = 1        
     GROUP BY RequirementID,        
       IsSearchPriority        
    ) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = RM.RequirementID       
 WHERE ((@SearchText='""' AND 1=1)                      
      OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JT.JobTitleText,@SearchText)))                      
     --for filtrabl grid option                      
     AND ((@Value='""' AND 1=1)                      
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JT.JobTitleText,@value))                      
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))                      
                            
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JT.JobTitleText=@value)                      
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)                      
                      
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JT.JobTitleText<>@value)                      
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value) )      
   )        
        
    SELECT *,        
    parentCM.ClientName As ParentClientName, --Nehal Client - Parent-Child        
    parentCM.ShortName As ParentClientShortName, --Nehal Client - Parent-Child        
    COUNT(RequirementID) OVER() AS TotalCount,        
    CASE WHEN  @TileID IN (3,4,9,10) THEN @newReqHired WHEN @TileID IN (13,14,1,2,5,6,0) THEN @activePos         
    --WHEN @TileID NOT IN (1,2,5,6,3,4,9,10,13,14,0) THEN SUM(PositionsOpened) OVER()         
    ELSE SUM(PositionsOpened) OVER() END as TotalPositions        
    FROM CTE1        
    LEFT JOIN ClientMaster parentCM WITH(NOLOCK) ON parentCM.ClientID = CTE1.ParentClientID --Nehal Client - Parent-Child        
             WHERE  ((@TileID = 16 AND IsPriority = 1) OR (@TileID <> 16 AND 1 = 1))                             
             ORDER BY CASE        
                          WHEN @OrderBy = 'JobTitleText'        
                               AND @SortBy = 0        
                          THEN JobTitleText        
                      END ASC,        
                      CASE        
                          WHEN @OrderBy = 'JobTitleText'        
              AND @SortBy = 1        
                          THEN JobTitleText        
                      END DESC,        
                      CASE        
                          WHEN @OrderBy = 'ClientName'        
                               AND @SortBy = 0        
                          THEN CTE1.ClientName--Nehal Client - Parent-Child        
                      END ASC,        
                      CASE        
                          WHEN @OrderBy = 'ClientName'        
                               AND @SortBy = 1        
                          THEN CTE1.ClientName--Nehal Client - Parent-Child        
                      END DESC,        
                      CASE        
                          WHEN @OrderBy = 'RequirementID'        
                               AND (@SortBy = 1)        
                          THEN RequirementID        
                      END DESC,        
       CASE        
                          WHEN @OrderBy = 'RequirementID'        
                               AND (@SortBy = 0)        
                          THEN RequirementID        
                      END ASC,        
                      CASE        
                          WHEN @OrderBy = 'PriorityDateFrom'        
             AND (@SortBy = 0        
                                  OR @SortBy IS NULL        
                                    OR @SortBy = '')        
                          THEN PriorityReq        
                      END ASC,        
                      CASE        
                          WHEN @OrderBy = 'PriorityDateFrom'        
                               AND @SortBy = 1        
                          THEN PriorityReq        
                      END DESC        
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY            
             OPTION(RECOMPILE);        
        
             DROP TABLE #BasicSearchRequirement;        
             DROP TABLE #BasicSearchRequirementID;        
             DROP TABLE #TempRequirementIDs;   
    DROP TABLE #ReqStatusLog;  
    DROP TABLE #ReqSubmission;  
    DROP TABLE #ReqInterview;  
     
        
 END TRY        
 BEGIN CATCH        
  EXEC uspErrorhandling;        
 END CATCH        
        
 SET NOCOUNT OFF;        
END

GO

