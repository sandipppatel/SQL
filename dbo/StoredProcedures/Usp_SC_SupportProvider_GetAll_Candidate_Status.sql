


CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_Candidate_Status]     
-- =============================================     
-- Author  : Shilpa K    
-- Create date : 13 Aug 2024    
-- Description : Get All Candidate Hiring status for Support Provider     

-- =============================================      
@PageNo AS INT = 1,     
@PageSize AS INT = 10,       
@SupportProviderID INT=0,     
 @CandidateKeywords NVARCHAR(500) = '""',     
@CandidateCityIDs VARCHAR(200) = NULL,     
@CandidateStateIDs VARCHAR(200) = NULL,     
@CandidateCountryID INT = 0,     
@CandidateZipCodeIds AS NVARCHAR(500) = NULL,     
@Miles INT = 0,     
@UserID INT = 0,     
@CurrentStatus VARCHAR(200) = NULL,     
@AssignedCandidates bit = 0,     
@RestrictedToClients  AS VARCHAR(250) = NULL     
AS     
BEGIN     
SET NOCOUNT ON;     
 BEGIN TRY     
       
    
  DECLARE @FirstRec INT     
      ,@SCNTJob INT = 1     
      ,@SCNTCandidate INT = 1     
      ,@HighLatitude FLOAT     
      ,@LowLatitude FLOAT     
      ,@HighLongitude FLOAT     
      ,@LowLongitude FLOAT     
      ,@StartLatitude FLOAT     
      ,@StartLongitude FLOAT     
      ,@LatitudeRange FLOAT     
      ,@LongitudeRange FLOAT;     
     
  CREATE TABLE #BasicSearchCandidate (CandidateID INT);       
  CREATE TABLE #TempCandidateIDs (CandidateID INT);       
  CREATE TABLE #TempSelectionIDs(SelectionID INT);       
  CREATE TABLE #AssociateClient (ClientID INT);     
     
  DECLARE @IsVMP BIT     
  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID =@SupportProviderID     
     
  IF(@IsVMP=1)     
   BEGIN    
     INSERT INTO #AssociateClient(ClientID)     
    SELECT CRT.ClientID     
    FROM ClientReferralTxn CRT WITH (NOLOCK)      
    INNER JOIN ClientMaster C WITH (NOLOCK)     
     ON C.ClientID = CRT.ClientID       
    INNER JOIN SupportProviderMaster CM WITH (NOLOCK)      
     ON CM.SupportProviderID = CRT.ReferredByCompanyID     
    INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)      
     ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId             
    WHERE CM.SupportProviderID = @SupportProviderID     
     AND CM.IsActive=1 --client Status Active     
     AND CRT.IsActive=1 -- associate employer status active     
     AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved      
   END     
  ELSE     
   BEGIN     
    INSERT INTO #AssociateClient(ClientID)     
    SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1     
   END     
     
  INSERT INTO #BasicSearchCandidate     
  SELECT DISTINCT CM.CandidateID     
  FROM CandidateMaster CM WITH (NOLOCK)     
  INNER JOIN SupportProviderCandidateConnection CCM WITH(NOLOCK)     
   ON CCM.CandidateID=CM.CandidateID     
  WHERE CCM.SupportProviderID=@SupportProviderID AND CCM.StatusID IN (2,5);      
       
       
  --IF @CandidateKeywords IS NOT NULL AND @CandidateKeywords <> '""'     
  -- BEGIN         
  --  SET @CandidateKeywords = dbo.Udf_SC_ProperStringforFullTextSearch(@CandidateKeywords);     
  -- END;     
       
  --==========================================================     
  --Candidate Location     
  --==========================================================      
  IF (@CandidateCountryID IS NOT NULL AND @CandidateCountryID > 0)     
   BEGIN     
    print 'country'     
    IF @CandidateStateIDs IS NULL AND @CandidateCityIDs IS NULL AND @CandidateZipCodeIds IS NULL     
     BEGIN        
      print 'state or city or xipcode'       
      INSERT INTO #BasicSearchCandidate     
      SELECT CM.CandidateID     
      FROM CandidateMaster CM WITH (NOLOCK)     
      INNER JOIN #BasicSearchCandidate tmp      
       ON tmp.CandidateID=CM.CandidateID     
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)     
       ON CCT.CandidateID = CM.CandidateID     
      INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)     
       ON CCT.AddressID=AM.AddressID     
      WHERE AM.CountryID=@CandidateCountryID     
     END     
    ELSE     
     BEGIN     
      print 'not any of this state or city or xipcode else part in country for candidate'       
      INSERT INTO #BasicSearchCandidate     
      SELECT CM.CandidateID     
      FROM CandidateMaster CM WITH (NOLOCK)     
      INNER JOIN #BasicSearchCandidate tmp      
       ON tmp.CandidateID=CM.CandidateID     
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)     
       ON CCT.CandidateID = CM.CandidateID     
      INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)     
       ON CCT.AddressID=AM.AddressID     
      INNER JOIN (     
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE ((@CandidateCountryID > 0 AND ZCM.CountryID=@CandidateCountryID) OR (@CandidateCountryID = 0 AND 1=1)) AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateStateIDs, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
        WHERE ((@CandidateCountryID > 0 AND ZCM.CountryID=@CandidateCountryID) OR (@CandidateCountryID = 0 AND 1=1)) AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateCityIDs, ','))     
       UNION      
       SELECT ZIPCodeID     
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)     
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateZipCodeIds, ','))     
      )x on x.ZIPCodeID=AM.ZIPCodeID         
         
     END     
    SET @SCNTCandidate = @SCNTCandidate + 1;     
   END     
  ELSE     
   BEGIN     
   DECLARE @FilterLocation INT=0     
   IF @CandidateStateIDs IS NOT NULL OR  @CandidateCityIDs IS NOT NULL OR @CandidateZipCodeIds IS NOT NULL     
    BEGIN     
     SET @FilterLocation=1     
    END     

	--select * from #BasicSearchCandidate
        
   IF(@FilterLocation=1)     
    BEGIN     
     print 'not any of this state or city or xipcode'       
     INSERT INTO #BasicSearchCandidate(CandidateID)     
     SELECT CM.CandidateID     
     FROM CandidateMaster CM WITH (NOLOCK)     
     INNER JOIN #BasicSearchCandidate tmp      
      ON tmp.CandidateID=CM.CandidateID     
     INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)     
      ON CCT.CandidateID = CM.CandidateID     
     INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)     
      ON CCT.AddressID=AM.AddressID     
     INNER JOIN (     
      SELECT ZIPCodeID     
      FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
       WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateStateIDs, ','))     
      UNION      
      SELECT ZIPCodeID     
      FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)     
       WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateCityIDs, ','))     
      UNION      
      SELECT ZIPCodeID     
      FROM ZIPCodeMaster ZCM WITH(NOLOCK)     
      WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CandidateZipCodeIds, ','))     
     )x on x.ZIPCodeID=AM.ZIPCodeID      
     SET @SCNTCandidate = @SCNTCandidate + 1;     
    END     
   END     
       
  --     	select * from #BasicSearchCandidate
     
  --==========================================================     
  --Candidate Keywords     
  --==========================================================      
  IF @CandidateKeywords IS NOT NULL AND @CandidateKeywords <> '""'     
   BEGIN     
    print 'keywords'     
    INSERT INTO #BasicSearchCandidate     
    SELECT CBD.CandidateID     
    FROM #BasicSearchCandidate tmp     
      INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)     
       ON CBD.CandidateID = tmp.CandidateID     
       AND EXISTS      
      (SELECT value FROM STRING_SPLIT(@CandidateKeywords, ',')                 
      WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%'))     
    SET @SCNTCandidate = @SCNTCandidate + 1     
   END     
       
  --==========================================================     
  --My Assign Candidate     
  --==========================================================       
  IF @AssignedCandidates IS NOT NULL AND @AssignedCandidates = 1     
   BEGIN     
   print 197
    INSERT INTO #BasicSearchCandidate     
     SELECT DISTINCT      
      Cand.CandidateID      
     FROM #BasicSearchCandidate cand     
     INNER JOIN SupportProviderCandidateAssignTxn CATxn WITH (NOLOCK) ON Cand.CandidateID = CATxn.CandidateID            
     WHERE CATxn.UserID = @UserID       
    SET @SCNTCandidate = @SCNTCandidate + 1                  
   END     
       
	   --select  * from #BasicSearchCandidate
  --==========================================================     
  --Restricted to Clients     
  --==========================================================     
  IF @RestrictedToClients IS NOT NULL AND @RestrictedToClients  <> ''     
   BEGIN     
    INSERT INTO #BasicSearchCandidate     
     SELECT DISTINCT      
      Cand.CandidateID      
     FROM #BasicSearchCandidate cand     
     INNER JOIN CandidateMaster CAN WITH (NOLOCK) ON Cand.CandidateID = CAN.CandidateID            
     WHERE CAN.ClientID IN (SELECT data FROM dbo.Udf_SC_Split(@RestrictedToClients,','))      
    SET @SCNTCandidate = @SCNTCandidate + 1                    
   END     
        
  --==========================================================     
  --Job Miles     
  --==========================================================        
  IF @Miles IS NOT NULL AND @Miles> 0 AND @CandidateZipCodeIds IS NOT NULL AND @CandidateZipCodeIds <> ''      
   BEGIN     
    SELECT @StartLatitude = Latitude, @StartLongitude = Longitude FROM ZIPCodeMaster WITH (NOLOCK)     
    WHERE ZIPcodeID IN (SELECT TOP 1 DATA FROM dbo.Udf_SC_Split(@CandidateZipCodeIds, ','));     
         
    SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);     
    SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;     
    SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);     
    SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;     
    SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));     
    SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;     
       
         
    INSERT INTO #BasicSearchCandidate     
    SELECT CM.CandidateID     
    FROM CandidateMaster CM WITH (NOLOCK)     
    INNER JOIN #BasicSearchCandidate tmp      
     ON tmp.CandidateID=CM.CandidateID     
    INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)     
     ON CCT.CandidateID = CM.CandidateID     
    INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)     
     ON CCT.AddressID=AM.AddressID     
     
     WHERE (AM.Longitude BETWEEN @LowLongitude AND @HighLongitude     
     AND AM.Latitude BETWEEN @LowLatitude AND @HighLatitude)     
    SET @SCNTCandidate = @SCNTCandidate + 1      
   END     
       
	--   print 252 
	-- select * from   #BasicSearchCandidate
  --For Candidate     
  ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY CandidateID) RN,CandidateID     
   FROM #BasicSearchCandidate     
  )       
  INSERT INTO #TempCandidateIDs     
   SELECT CTE.CandidateID      
   FROM CTE     
   INNER JOIN CandidateMaster CM WITH(NOLOCK)     
    ON CTE.CandidateID = CM.CandidateID     
   WHERE RN = @SCNTCandidate     
   ORDER BY CM.CreatedDate DESC,CM.CandidateID DESC     
     
  --==========================================================     
  --Candidate Current Status     
  --==========================================================     
  IF @CurrentStatus IS NOT NULL     
   BEGIN     
    INSERT INTO #TempSelectionIDs(SelectionID)     
    SELECT S.SelectionID      
    FROM vw_SC_SupportProvider_Candidate_Status S WITH(NOLOCK)     
    INNER JOIN #TempCandidateIDs T      
     ON  T.CandidateID=S.CandidateID     
    INNER JOIN RequirementMaster RM WITH(NOLOCK)     
     ON RM.RequirementID=S.RequirementID     
    INNER JOIN #AssociateClient AC      
     ON AC.ClientID=RM.ClientID     
    WHERE S.StatusFilter IN (SELECT data FROM dbo.Udf_SC_Split(@CurrentStatus,','))     
   END     
  ELSE     
   BEGIN     
    INSERT INTO #TempSelectionIDs(SelectionID)     
 SELECT S.SelectionID      
    FROM vw_SC_SupportProvider_Candidate_Status S      
    INNER JOIN #TempCandidateIDs T      
     ON  T.CandidateID=S.CandidateID      
    INNER JOIN RequirementMaster RM WITH(NOLOCK)     
     ON RM.RequirementID=S.RequirementID     
    INNER JOIN #AssociateClient AC      
     ON AC.ClientID=RM.ClientID     
    WHERE S.StatusFilter IS NOT NULL     
   END     
     
	 --select * from #TempCandidateIDs
	 --select * from #TempSelectionIDs
       
  DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;     
  SELECT   S.CandidateID     
    ,MS.MultipleSelectionID     
    --,S.ActionID     
    ,Ms.UserID     
    ,S.RequirementID       ,ActionTakenDate=CONVERT(varchar(12),MS.ActionTakenDate,101)      
    ,CandidateName=ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'')     
    ,JTM.JobTitleText      
    ,RLOC.MainAddress AS JobLocation     
    ,ISNULL(ROTM.DisplayCaption, 'On-site') AS RemoteJob     
    ,RM.RequirementDuration     
    ,JType.JobTypeText       
    ,catx.SupportProviderID         
    ,AppliedBy=CASE WHEN OnlineApplied.AppliedByCandidate IS NOT NULL THEN 1      
     WHEN catx.SupportProviderID=@SupportProviderID THEN 2     
     ELSE      
      3     
    END        
   ,COUNT(1) OVER () TotalCount     
   FROM Selection S WITH(NOLOCK)     
   INNER JOIN #TempSelectionIDs TSS      
    ON TSS.SelectionID=S.SelectionID     
   INNER JOIN CandidateMaster CM WITH(NOLOCK)     
    ON CM.CandidateID=S.CandidateID       
   LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK)     
    ON CCT.CandidateID = CM.CandidateID     
   INNER JOIN RequirementMaster RM WITH(NOLOCK)     
    ON RM.RequirementID=S.RequirementID     
   INNER JOIN JobTypeMaster JType WITH(NOLOCK)     
    ON JType.JobTypeID=RM.JobTypeID     
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)     
    ON JTM.JobTitleID=RM.JobTitleID     
   LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
    ON RM.RequirementID = RL.RequirementID     
   LEFT JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)     
    ON RL.AddressID=RLOC.AddressID     
   INNER JOIN SingleSelection SS WITH(NOLOCK)     
    ON SS.SelectionID=S.SelectionID     
   INNER JOIN MultipleSelection MS WITH(NOLOCK)      
    ON MS.SelectionID=S.SelectionID  AND MS.ActionTaken=SS.ActionID      
   LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)     
    ON ISNULL(RM.RemoteOptionTypeID, 2) = ROTM.RemoteOptionTypeID AND ROTM.IsActive = 1     
   LEFT JOIN (SELECT DISTINCT S1.CandidateID,     
      1  AS AppliedByCandidate,      
      S1.SelectionID,     
      MS1.UserID      
     FROM CandidateSelfApplied CSA WITH(NOLOCK)      
     LEFT JOIN MultipleSelection MS1 WITH(NOLOCK)      
      ON MS1.MultipleSelectionID = CSA.MultipleSelectionID     
     INNER JOIN Selection S1 WITH(NOLOCK)      
      ON MS1.SelectionID = S1.SelectionID     
     WHERE MS1.ActionTaken in (2,3)     
    ) AS OnlineApplied      
     ON OnlineApplied.CandidateID = CM.CandidateID      
    AND OnlineApplied.SelectionID = S.SelectionID     
   LEFT JOIN MultipleSelection Assement WITH(NOLOCK)     
    ON Assement.SelectionID=S.SelectionID AND Assement.ActionTaken=2     
      LEFT JOIN  CandidateAppliedBySupportProviderTxn  catx ON  MS.SelectionID = catx.SelectionID   
   ORDER BY MS.ActionTakenDate DESC               
   OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY     
      OPTION(RECOMPILE);     
     
  --drop table      
  DROP TABLE #AssociateClient     
  DROP TABLE #BasicSearchCandidate;       
  DROP TABLE #TempCandidateIDs;     
  DROP Table #TempSelectionIDs     
       
     
 END TRY     
 BEGIN CATCH         
     EXEC uspErrorHandling;     
 END CATCH;     
SET NOCOUNT OFF;     
END

GO

