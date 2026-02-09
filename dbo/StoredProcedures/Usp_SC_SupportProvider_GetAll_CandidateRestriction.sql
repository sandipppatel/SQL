
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_CandidateRestriction]   
-- =============================================   
-- Author:  Shilpa Kulkarni   
-- Create date: 12-Aug-2024  
-- Description: Get all location with count for candidate   
-- EXEC Usp_SC_SupportProvider_GetAll_CandidateRestriction 4572,1,Null,null,null,null   
-- =============================================   
@SupportProviderID AS INT = 0,   
@CountryID INT = 0,   
@FreeTextSearch  VARCHAR(200) = NULL,   
@CityIDs AS VARCHAR(2000) = NULL,   
@StateNames AS VARCHAR(2000) = NULL,   
@ZipcodeNames AS VARCHAR(2000) = NULL   
AS   
BEGIN   
 BEGIN TRY   
   SET NOCOUNT ON;   
       
    DECLARE @Cnt int=1   
     
  CREATE TABLE #CandidateSearch (CandidateID INT);   
  CREATE TABLE #FinalCandidateSearch(CandidateID INT,RowNum INT);   
   
  INSERT INTO #CandidateSearch   
   SELECT   
    Cand.CandidateID          
    FROM  SupportProviderCandidateConnection Cand  WITH (NOLOCK)   
       LEFT JOIN Candidatemaster CM WITH (NOLOCK)   
      ON CM.CandidateID = Cand.CandidateID   
    WHERE Cand.SupportProviderID = 4572  AND (StatusID in (2,5))   
      AND CM.ClientID IS NOT NULL AND CM.OtherClientJobRestrictTime > GETDATE()   
   
   IF @FreeTextSearch != '""'    
     BEGIN    
      SET @Cnt=@Cnt+1     
      INSERT INTO #CandidateSearch     
      SELECT DISTINCT    
        CBD.CandidateID    
      FROM #CandidateSearch cand   
      INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)   
       ON CBD.CandidateID = Cand.CandidateID   
       AND EXISTS    
      (SELECT value FROM STRING_SPLIT(@FreeTextSearch, ',')               
      WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  )    
         
     END   
            
   IF @CountryID IS NOT NULL AND @CountryID > 0   
   BEGIN    
    SET @Cnt=@Cnt+1        
    INSERT INTO #CandidateSearch   
     SELECT DISTINCT    
      Cand.CandidateID    
     FROM #CandidateSearch Cand WITH (NOLOCK)   
     LEFT JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)   
       ON CCM.CandidateID = cand.CandidateID   
      LEFT JOIN CandidateMaster CM WITH (NOLOCK)   
       ON CM.CandidateID = cand.CandidateID   
     WHERE CM.CountryID =  @CountryID             
    END   
      
   IF @CityIDs IS NOT NULL AND @CityIDs IS NOT NULL   
     BEGIN   
      SET @Cnt=@Cnt+1   
      INSERT INTO #CandidateSearch   
       SELECT DISTINCT    
        Cand.CandidateID    
       FROM #CandidateSearch Cand WITH (NOLOCK)   
        INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
         ON CCT.CandidateID = cand.CandidateID   
        INNER JOIN AddressMASter AM WITH (NOLOCK)   
         ON AM.AddressID = CCT.AddressID   
        INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)   
         ON AM.ZIPCodeID = ZCM.ZIPCodeID   
        INNER JOIN CityMaster CM WITH (NOLOCK)   
         ON CM.CityID = ZCM.CityID           
        WHERE     
        (ZCM.CityID IN (SELECT data FROM dbo.Udf_SC_Split(@CityIDs,',')))     
                 
     END        
      
   IF @StateNames IS NOT NULL AND @StateNames IS NOT NULL   
     BEGIN   
      SET @Cnt=@Cnt+1   
      INSERT INTO #CandidateSearch   
       SELECT DISTINCT    
        Cand.CandidateID    
       FROM #CandidateSearch Cand WITH (NOLOCK)   
        INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
         ON CCT.CandidateID = cand.CandidateID   
        INNER JOIN AddressMASter AM WITH (NOLOCK)   
         ON AM.AddressID = CCT.AddressID   
        INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)   
         ON AM.ZIPCodeID = ZCM.ZIPCodeID   
        INNER JOIN CityMaster CM WITH (NOLOCK)   
         ON CM.CityID = ZCM.CityID     
        LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)   
         ON SM.StateID = CM.StateID   
        WHERE SM.StateID IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))         
                    
     END   
   
    IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames IS NOT NULL   
     BEGIN   
      SET @Cnt=@Cnt+1   
      INSERT INTO #CandidateSearch   
       SELECT DISTINCT    
        Cand.CandidateID    
       FROM #CandidateSearch Cand WITH (NOLOCK)   
        INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)   
         ON CCT.CandidateID = cand.CandidateID   
        INNER JOIN AddressMASter AM WITH (NOLOCK)   
         ON AM.AddressID = CCT.AddressID   
        INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)   
         ON AM.ZIPCodeID = ZCM.ZIPCodeID   
        INNER JOIN CityMaster CM WITH (NOLOCK)   
         ON CM.CityID = ZCM.CityID     
        LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)   
         ON SM.StateID = CM.StateID   
       WHERE ZCM.ZIPCodeID IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))             
     END   
   
   
 INSERT INTO #FinalCandidateSearch(CandidateID,RowNum)     
    SELECT  CandidateID,Row_Number() Over(partition by candidateID Order by CandidateID DESC) RowNum    
    FROM #CandidateSearch;    
    DELETE FROM #FinalCandidateSearch WHERE rownum<>@cnt   
   
      
   
    ;with result as( SELECT DISTINCT CandidateID   
         FROM #FinalCandidateSearch   WITH (NOLOCK)               
         )   
   
            
  SELECT     
   VCA.ClientID AS Id,     
    Count(temp.CandidateID)  AS [Count],CM.ClientName AS Label   
   FROM CandidateMaster VCA   
  INNER JOIN result As temp WITH (NOLOCK)    
   ON temp.CandidateID = VCA.CandidateID    
  INNER JOIN ClientMaster CM ON CM.ClientID = VCA.ClientID   
  WHERE  VCA.ClientID IS NOT NULL    
   Group BY VCA.CandidateID, CM.ClientName,VCA.ClientID ORDER BY Count(VCA.CandidateID) DESC   
   
   
   
Drop TABLE #CandidateSearch    
Drop TABLE #FinalCandidateSearch    
     
   SET NOCOUNT OFF;   
 END TRY   
 BEGIN CATCH   
  EXEC uspErrorHandling;   
    END CATCH;   
END

GO

