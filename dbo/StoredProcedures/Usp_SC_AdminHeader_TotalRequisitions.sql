


        
              
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_TotalRequisitions]              
/*    
============================================================================================  
 Author       : Haresh Kyada    
 Created On   : 23-Feb-2025    
 Description  : AdminHeader - requirement tiles
============================================================================================  
  Change History:  
 -------------------------------------------------------------------------------------------  
 | SrNo | UpdatedDate | UpdatedBy     | Description                                         |  
 |------|-------------|---------------|-----------------------------------------------------|  
 | 1    | 26-Apr-2024 | Ravisha       | Added CostCenterNumber parameter and updated logic |  
 | 2    | 06-Jun-2025 | Brijesh       | Pfizer dashboard issue resolved                     |  
 | 3    | 06-Aug-2025 | Haresh Kyada  | Added Pfizer ClientID-based conditional logic       |  
 Pfizer ClientID Logic:  
   1. Retrieve PfizerClientID from AppConfig for CompanyID = 1.  
   2. If @ClientID = PfizerClientID, enforce: RM.CompanyID = 14 (Pfizer-specific).  
   3. Else (for other clients), allow all (1 = 1).  
   4. Ensure RM.ClientID = @ClientID always.  
         
EXEC Usp_SC_AdminHeader_TotalRequisitions              
@PageNo = 1,              
@PageSize = 20,              
@ClientID = 5,              
@RequirementID = 0,              
@DepartmentID = 0,              
@StartDate = '03/29/2020',              
@EndDate = '03/31/2022',              
@LocationID = NULL,              
@StatusID = '1,7',              
@TileID =5,              
@CompanyID = 0,              
@OrderBy = 'HiringManagers',              
@SortBy = 0 --Asc=0 ,desc=1              
,@SearchText =null              
,@FilterText =NULL              
*/              
@PageNo INT= 1,              
@PageSize INT= 20,              
@ClientID INT= 227,              
@RequirementID INT= 0,              
@DepartmentID INT= 0,              
@StartDate DATETIME= NULL,              
@EndDate DATETIME= NULL,              
@LocationID VARCHAR(2000)= NULL,              
@StatusID VARCHAR(100)= 1,              
@TileID INT=0,              
@CompanyID INT= 0,              
@OrderBy VARCHAR(20) = 'HiringManagers',              
@SortBy BIT = 0 --Asc=0 ,desc=1              
,@SearchText VARCHAR(150)='""'              
,@FilterText VARCHAR(250)=NULL              
AS              
BEGIN              
               
 SET NOCOUNT ON;              
 BEGIN TRY              
   --DECLARE @PfizerID INT=0    
   --select @PfizerID=KeyValue FROM AppConfig WITH(NOLOCK) WHERE keytext='PfizerClientID' AND CompanyID=1; 
	
  DECLARE @FirstRec INT, @SCNT INT= 1              
              
  SELECT @FirstRec = (@PageNo - 1) * @PageSize;              
        DECLARE @tmpLocation TABLE(LocationID INT);      
 IF OBJECT_ID('tempdb..#BasicSearchRequirement') IS NOT NULL    
 BEGIN    
     DROP TABLE #BasicSearchRequirement;    
 END    
 IF OBJECT_ID('tempdb..#BasicSearchRequirementID') IS NOT NULL    
 BEGIN    
     DROP TABLE #BasicSearchRequirementID;    
 END    
 IF OBJECT_ID('tempdb..#TempRequirementIDs') IS NOT NULL    
 BEGIN    
     DROP TABLE #TempRequirementIDs;    
 END    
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
                  
              
  IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )              
                BEGIN              
                    INSERT INTO @tmpLocation(LocationID)              
                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a              
       INNER JOIN statemaster sm WITH(NOLOCK)              
        ON sm.statename=a.data              
                END              
                  
              
  INSERT INTO #BasicSearchRequirementID              
        SELECT DISTINCT RM.RequirementID              
  FROM RequirementMaster RM WITH (NOLOCK)              
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)              
   ON RM.RequirementID = RST.RequirementID              
  WHERE
  	 RM.CompanyID = @CompanyID AND RM.ClientID = @ClientID   
       
              
                
  INSERT INTO #BasicSearchRequirement              
        SELECT *              
        FROM #BasicSearchRequirementID;              
                      
  CREATE NONCLUSTERED INDEX IX_BasicSearchRequirementID_RequirementID ON #BasicSearchRequirementID(RequirementID DESC);              
              
      ------ Requirement Status Wise Search -----------              
  IF @StatusID = '0'               
   BEGIN              
    SET @StatusID = NULL;              
   END              
                  
  IF @StatusID IS NOT NULL              
   BEGIN              
       INSERT INTO #BasicSearchRequirement              
       SELECT DISTINCT RM.RequirementID              
    FROM RequirementMaster RM WITH (NOLOCK)              
       INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID              
       WHERE  RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Udf_SC_Split(@StatusID,','))                            
       AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = rm.RequirementID);              
              
       SET @SCNT = @SCNT + 1;              
                  
   END              
  ELSE IF @StatusID IS NULL              
   BEGIN              
    INSERT INTO #BasicSearchRequirement              
   SELECT DISTINCT RM.RequirementID              
    FROM RequirementMaster RM WITH (NOLOCK)              
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID              
    WHERE ((@TileID NOT IN (14) AND RST.StatusID <> 10) OR (@TileID IN (14) AND RST.StatusID = 10))              
    AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = rm.RequirementID);             
              
    SET @SCNT = @SCNT + 1;              
   END;              
               
------ Requirement Date Range Wise Search -----------              
  IF @StartDate IS NOT NULL  ---AND @TileID NOT IN (5,6,16)              
   BEGIN                   
    INSERT INTO #BasicSearchRequirement              
                SELECT DISTINCT RM.RequirementID              
    FROM RequirementMaster RM WITH (NOLOCK)              
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID              
                WHERE(CONVERT(DATE, RD.CreatedDate) BETWEEN CONVERT(DATE, @StartDate) AND CONVERT(DATE, @EndDate))              
                AND EXISTS(SELECT 1 FROM #BasicSearchRequirementID WHERE RequirementID = rm.RequirementID);              
                  
    SET @SCNT = @SCNT + 1;                  
   END;              
                      
  ;WITH CTE AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN, RequirementID FROM #BasicSearchRequirement)              
                
  INSERT INTO #TempRequirementIDs              
        SELECT DISTINCT CTE.RequirementID              
        FROM CTE WHERE RN = @SCNT;              
              
               
  DECLARE @newReqHired INT = 0, @activeReqPos INT = 0, @activePos INT = 0               
                
  IF @StatusID IS NOT NULL              
   BEGIN                  
    IF @TileID IN (5,6)              
     BEGIN              
      SELECT @newReqHired = COUNT(RM.RequirementID)              
      FROM #TempRequirementIDs bsm              
      INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID              
      INNER JOIN dbo.Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID              
      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID              
      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                                      
      INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID              
                                       AND RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Udf_SC_Split(@StatusID,','))              
      INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID              
      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID              
      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID              
      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID              
      INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID              
      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
      LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
      WHERE SS.ActionID = 7              
       AND Ms.actionTaken = 7              
       AND OAM.HiringStatusID = 2                                   
              
      SELECT @activeReqPos = ISNULL(SUM(PositionsOpened), 0)              
      FROM dbo.RequirementMaster RM WITH (NOLOCK)              
      INNER JOIN #TempRequirementIDs bsm ON bsm.RequirementID = RM.RequirementID              
              
      SET @activePos = @activeReqPos - @newReqHired              
     END                
    IF @TileID NOT IN (5,6)              
     BEGIN              
      SELECT @newReqHired = COUNT(RM.RequirementID)              
      FROM #TempRequirementIDs bsm              
      INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID              
      INNER JOIN dbo.Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID              
      INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID              
      INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                                      
      INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID              
                                                          AND RST.StatusID IN (SELECT CAST(data AS INT) FROM dbo.Udf_SC_Split(@StatusID,','))              
      INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID              
      INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID              
      INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID              
      INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID              
      INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID              
      LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
      LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
      WHERE SS.ActionID = 7              
       AND Ms.actionTaken = 7              
       AND OAM.HiringStatusID = 2                         
       AND (((@StartDate IS NULL OR @EndDate IS NULL) AND 1 = 1)            
   OR ((@StartDate IS NOT NULL AND @EndDate IS NOT NULL) AND ((CAST(RD.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, RD.CreatedDate) AS DATE)               
   AND CAST(ISNULL(@EndDate, RD.CreatedDate) AS DATE) AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate))) )             
              
      SELECT @activeReqPos = ISNULL(SUM(PositionsOpened), 0)              
      FROM dbo.RequirementMaster RM WITH (NOLOCK)              
      INNER JOIN #TempRequirementIDs bsm ON bsm.RequirementID = RM.RequirementID              
                    
      SET @activePos = @activeReqPos - @newReqHired              
     END                
   END              
  ELSE IF @StatusID IS NULL              
   BEGIN              
    SELECT @newReqHired = COUNT(RM.RequirementID)              
    FROM #TempRequirementIDs bsm              
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID              
    INNER JOIN dbo.Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID              
    INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID              
    INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                                      
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID              
     AND ((@TileID NOT IN (14,5,6) AND RST.StatusID <> 10) OR (@TileID IN (14,5,6) AND RST.StatusID = 7))              
    INNER JOIN RequirementDates RD WITH (NOLOCK) ON RM.RequirementID = RD.RequirementID              
    INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID              
    INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID              
    INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID              
    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID              
    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
    LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID              
    WHERE SS.ActionID = 7              
     AND Ms.actionTaken = 7              
     AND OAM.HiringStatusID = 2                 
   END              
              
                 
  ;WITH CTE1 AS (              
  SELECT DISTINCT RM.RequirementID,              
   RM.RequirementCode,              
   JobLocation = COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, ''),              
            JT.JobTitleText,              
            CLM.ClientName,              
   CLM.ParentClientID,               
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
                                    AND ras.CompanyID = 1                
         AND UM.IsActive = 1               
                              FOR XML PATH('')              
                          ), 1, 1, ''),              
   TotalSubmission = (              
    SELECT SUM(TotalSubmission)              
    FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)              
    WHERE TSubmission.RequirementID = RM.RequirementID              
               
   ),              
   ReadyToSubmit = (              
    SELECT SUM(RTS.ReadyToSubmit)              
    FROM vw_SC_ReadyToSubmit RTS WITH (NOLOCK)              
    WHERE RTS.RequirementID = RM.RequirementID              
              
   ),              
   ActiveSubmission = (              
    SELECT SUM(ASb.ActiveSubmission)              
    FROM vw_SC_ActiveSubmission ASb WITH (NOLOCK)              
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
                      FROM vw_SC_ActiveSubmission ASb WITH (NOLOCK)              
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
    FROM dbo.vw_SC_EmailToCandidate etc WITH (NOLOCK)              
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
            ST.StatusName,              
            DueDate = CASE              
                WHEN RM.DueDate IS NOT NULL              
                THEN FORMAT(RM.DueDate, 'MM/dd/yyyy')              
                ELSE '-'              
            END,        
            IsPipelineReq = CONVERT(BIT, 0),              
            TotalRejected =              
   (              
    SELECT SUM(vRJT.TotalRejected)              
    FROM vw_SC_TotalRejected vRJT WITH (NOLOCK)              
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
           ABS(RM.PositionsOpened - ISNULL((SELECT COUNT(DISTINCT S.RequirementID)      
      FROM  Selection S WITH (NOLOCK)       
       INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID       
       INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID      
       INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID      
      WHERE S.RequirementID = RM.RequirementID       
       AND SS.ActionID = 7      
       AND Ms.actionTaken = 7      
       AND OAM.HiringStatusID = 2), 0))  AS PositionsOpened,  
            RM.PositionsOpened AS RequirementPositionsOpened,               
   DepartmentName as JobDepartment,              
   RequirementOpenDate=CONVERT(VARCHAR(12),RequirementOpenDate,101),              
   RequirementDuration,              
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
                                  ), 1, 1, '')              
   FROM #TempRequirementIDs bsm              
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID              
    LEFT JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID          
    LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID              
    LEFT JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID --LEFT OUTER JOIN vw_SC_ReadyToSubmit RTS ON RTS.RequirementID = RM.RequirementID              
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID              
    LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID              
    LEFT JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID              
    LEFT JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
    LEFT JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID              
    LEFT JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID              
    LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID              
    LEFT JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID             
    LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID              
    LEFT JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID              
    LEFT JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID                  
    LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON RM.RemoteOptionTypeID = ROTM.RemoteOptionTypeID -- Adding remote status | Anthony Mallgren, Feb 2021, CAB 3683                  
    LEFT JOIN DepartmentMaster DM WITH(NOLOCK) ON DM.DepartmentID=RM.DepartmentID              
    LEFT JOIN @tmpLocation tt ON tt.LocationID = SM.StateID              
                  
    LEFT OUTER JOIN(              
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
    ) ReqPrioritySearch ON ReqPrioritySearch.RequirementID = RM.RequirementID)              
              
    SELECT *,              
    parentCM.ClientName As ParentClientName,              
    parentCM.ShortName As ParentClientShortName,              
    COUNT(C.RequirementID) OVER() AS TotalCount,              
    C.PositionsOpened as TotalPositions              
   
    
      
        
          
    FROM CTE1  C            
 INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = C.RequirementID                        
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID              
    LEFT JOIN ClientMaster parentCM ON parentCM.ClientID = C.ParentClientID              
             WHERE  ((@TileID = 16 AND IsPriority = 1) OR (@TileID <> 16 AND 1 = 1))   AND RM.CompanyID = @CompanyID    
    AND ((@SearchText='""' AND 1=1)                        
      OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) OR Contains(JTM.JobTitleText,@SearchText)))                        
     --for filtrabl grid option                        
     AND ((@Value='""' AND 1=1)                        
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))                        
      OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))                        
                              
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)                        
      OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)                        
                        
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)                        
      OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)                        
      )            
             ORDER BY CASE              
                          WHEN @OrderBy = 'ClientJobCode'              
                               AND @SortBy = 0              
                          THEN C.ClientJobCode              
                      END ASC,              
                      CASE              
                          WHEN @OrderBy = 'JobTitleText'              
                               AND @SortBy = 1              
                          THEN C.ClientJobCode              
                      END DESC,              
                      CASE              
                          WHEN @OrderBy = 'RequirementCode'              
                               AND @SortBy = 0              
                          THEN C.RequirementCode              
                      END ASC,              
                      CASE              
                          WHEN @OrderBy = 'RequirementCode'              
                               AND @SortBy = 1              
                          THEN C.RequirementCode              
                      END DESC,              
                      CASE              
                          WHEN @OrderBy = 'JobTitleText'              
                               AND @SortBy = 1              
                          THEN C.JobTitleText              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'JobTitleText'              
                               AND @SortBy = 0              
                          THEN C.JobTitleText              
                      END ASC,              
       CASE              
                          WHEN @OrderBy = 'TentativeDate'              
                               AND @SortBy = 1              
              THEN C.TentativeDate              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'TentativeDate'              
                               AND @SortBy = 0              
                          THEN C.TentativeDate              
                      END ASC,              
       CASE              
                          WHEN @OrderBy = 'RequirementOpenDate'              
                               AND @SortBy = 1              
                          THEN C.RequirementOpenDate              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'RequirementOpenDate'              
                               AND @SortBy = 0              
                          THEN C.RequirementOpenDate              
                      END ASC,              
        CASE              
                          WHEN @OrderBy = 'RequirementDuration'              
                               AND @SortBy = 1              
                          THEN C.RequirementDuration              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'RequirementDuration'              
                               AND @SortBy = 0              
                          THEN C.RequirementDuration              
                      END ASC,              
        CASE              
                          WHEN @OrderBy = 'BillRateFromClient'              
                               AND @SortBy = 1              
                          THEN RR.BillRateFromClient              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'BillRateFromClient'              
                               AND @SortBy = 0              
                          THEN RR.BillRateFromClient              
                      END ASC,              
       CASE              
                          WHEN @OrderBy = 'PayRateToCandidate'              
                               AND @SortBy = 1              
                          THEN RR.PayRateToCandidate              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'PayRateToCandidate'              
                               AND @SortBy = 0              
                          THEN RR.PayRateToCandidate              
                      END ASC,              
       CASE              
                          WHEN @OrderBy = 'RemoteOptionTypeText'              
                               AND @SortBy = 1              
                          THEN RemoteOptionTypeText              
                      END DESC,            
       CASE              
                          WHEN @OrderBy = 'RemoteOptionTypeText'              
                               AND @SortBy = 0              
                          THEN RemoteOptionTypeText              
                      END ASC,              
       CASE              
                          WHEN @OrderBy = 'HiringManagers'              
                               AND @SortBy = 1              
THEN HiringManagers              
                      END DESC,              
       CASE              
                          WHEN @OrderBy = 'HiringManagers'              
                               AND @SortBy = 0              
                          THEN HiringManagers              
                      END ASC               
                     
                                   
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY              
             OPTION(RECOMPILE);              
             DROP TABLE #BasicSearchRequirement;              
             DROP TABLE #BasicSearchRequirementID;              
             DROP TABLE #TempRequirementIDs;              
              
 END TRY              
 BEGIN CATCH              
  EXEC uspErrorhandling;              
 END CATCH              
              
 SET NOCOUNT OFF;              
END

GO

