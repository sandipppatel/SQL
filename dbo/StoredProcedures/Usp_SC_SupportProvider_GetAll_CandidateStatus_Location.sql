
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_CandidateStatus_Location]   
-- =============================================   
-- Author  : Shilpa Kulkarni  
-- Create date : 28-07-2024   
-- Description : Get all location with count for Candidate status page   
-- EXEC Usp_SC_SupportProvider_GetAll_CandidateStatus_Location NULL,1,null,NULL,null,4572   
-- =============================================   
   
@Keywords NVARCHAR(500) = '""'   
,@CountryID INT = 1   
,@CityIDs VARCHAR(500) = NULL   
,@StateIDs VARCHAR(500) = NULL   
,@ZipCodeIds AS NVARCHAR(500) = NULL   
,@SupportProviderID INT=0   
 AS   
 BEGIN   
    BEGIN TRY   
  SET NOCOUNT ON;                
   
  DECLARE @SCNT INT = 1   
  IF @Keywords != '""'   
   BEGIN   
    SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);   
   END;   
     
  CREATE TABLE #TempCandidateIDs (CandidateID INT);   
  CREATE TABLE #BasicSearchCandidate (CandidateID INT);    
  CREATE TABLE #AssociateClient (ClientID INT);   
   
  DECLARE @IsVMP BIT   
  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID   
   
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
      
 -- select * from #BasicSearchCandidate   
  --==========================================================   
  --By Location   
  --==========================================================   
  IF (@CountryID IS NOT NULL AND @CountryID > 0)   
   BEGIN   
    SET @SCNT = @SCNT + 1    
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL   
     BEGIN   
      INSERT INTO #BasicSearchCandidate(CandidateID)   
      SELECT CM.CandidateID   
      FROM CandidateMaster CM WITH (NOLOCK)   
      INNER JOIN #BasicSearchCandidate tmp    
       ON tmp.CandidateID=CM.CandidateID   
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
       ON CCT.CandidateID = CM.CandidateID   
      INNER JOIN vw_SC_AddressDetail AM WITH(NOLOCK)   
       ON CCT.AddressID=AM.AddressID   
      WHERE AM.CountryID=@CountryID   
     END   
    ELSE   
     BEGIN         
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
       FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
        WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))   
       UNION    
       SELECT ZIPCodeID   
       FROM vw_SC_AddressDetail ZCM WITH(NOLOCK)   
        WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))   
       UNION    
       SELECT ZIPCodeID   
       FROM ZIPCodeMaster ZCM WITH(NOLOCK)   
       WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))   
      )x on x.ZIPCodeID=AM.ZIPCodeID           
     END       
   END   
  ELSE   
   BEGIN   
     DECLARE @FilterLocation INT=0   
     IF @StateIDs IS NOT NULL OR  @CityIDs IS NOT NULL OR @ZipCodeIds IS NOT NULL   
      BEGIN   
       SET @FilterLocation=1   
      END   
        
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
         WHERE ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))   
        UNION    
        SELECT ZIPCodeID   
        FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)   
         WHERE  ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))   
        UNION    
        SELECT ZIPCodeID   
        FROM ZIPCodeMaster ZCM WITH(NOLOCK)   
        WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))   
       )x on x.ZIPCodeID=AM.ZIPCodeID    
       SET @SCNT = @SCNT + 1;   
      END   
   END   
     
  --==========================================================   
  --By Jobtitle and Keywords   
  --==========================================================   
  IF @Keywords IS NOT NULL AND @Keywords <> '""'   
   BEGIN   
    SET @SCNT = @SCNT + 1     
    INSERT INTO #BasicSearchCandidate   
    SELECT CBD.CandidateID   
    FROM #BasicSearchCandidate tmp   
    INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)   
     ON CBD.CandidateID = tmp.CandidateID   
    AND EXISTS (SELECT value FROM STRING_SPLIT(@Keywords, ',')               
     WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%'))   
   END     
   
    
  --SELECT *,@SCNT   FROM #BasicSearchRequirement order by SCNT desc   
  IF EXISTS (SELECT 1 FROM #BasicSearchCandidate)    
   BEGIN       
    ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY CandidateID) RN,CandidateID   
     FROM #BasicSearchCandidate   
    )     
    INSERT INTO #TempCandidateIDs(CandidateID)   
    SELECT CTE.CandidateID    
    FROM CTE   
    INNER JOIN CandidateMaster CM WITH(NOLOCK)   
     ON CTE.CandidateID = CM.CandidateID   
    WHERE RN = @SCNT   
    ORDER BY CM.CreatedDate DESC,CM.CandidateID DESC   
   
    SELECT    
     ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '') AS Label,    
     COUNT(S.CandidateID)  AS [Count],   
     AM.CityID AS Id   
    FROM vw_SC_SupportProvider_Candidate_Status S   
    INNER JOIN #TempCandidateIDs BR    
     ON BR.CandidateID=S.CandidateID   
    INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
     ON CCT.CandidateID = S.CandidateID   
    INNER JOIN vw_SC_AddressDetail AM WITH (NOLOCK)    
     ON AM.AddressID = CCT.AddressID   
    INNER JOIN RequirementMaster RM WITH(NOLOCK)   
     ON RM.RequirementID=S.RequirementID   
    INNER JOIN #AssociateClient AC    
     ON AC.ClientID=RM.ClientID   
    WHERE S.StatusFilter is not null   
    GROUP BY AM.CityID, ISNULL(AM.CityName, '') + ', ' + ISNULL(AM.StateName, '')    
    ORDER BY COUNT(S.CandidateID) DESC        
   
   END   
      
   DROP TABLE #BasicSearchCandidate   
   DROP TABLE #TempCandidateIDs   
   
   SET NOCOUNT OFF;   
  END TRY   
 BEGIN CATCH   
  EXEC uspErrorHandling;   
    END CATCH;   
END

GO

