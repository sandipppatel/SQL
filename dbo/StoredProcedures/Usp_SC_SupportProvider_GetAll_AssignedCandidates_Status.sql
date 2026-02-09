 
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_AssignedCandidates_Status]   
-- =============================================   
-- Author:  Shilpa K  
-- Create date: 08 AUG 2024  
-- Description: Get all assigned candidates to the user with count for candidate   
-- EXEC Usp_SC_SupportProvider_GetAll_AssignedCandidates_Status 32,12245,1,'Hare'   
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         06-Jun-2025           	Ravisha                    Changes for Linked server
----------------------------------------------------------------------------------------------------
*/
--DECLARE
@SupportProvideID AS INT = 3,   
@UserID AS INT = 59,   
@CountryID INT = 0,   
@FreeTextSearch  VARCHAR(200) = NULL,   
@CityIDs AS VARCHAR(2000) = NULL,   
@StateIDS AS VARCHAR(2000) = '3',   
@ZipcodeIDs AS VARCHAR(2000) = NULL   
AS   
BEGIN   
 BEGIN TRY   
   SET NOCOUNT ON;   
   
   DECLARE @SCNT INT = 1   
  CREATE TABLE #BasicSearchCandidate (CandidateID INT);   
  CREATE TABLE #FinalCandidateSearch(CandidateID INT,RowNum INT);   
  CREATE TABLE #AssociateClient (ClientID INT);   
  DECLARE @IsVMP BIT   
  SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderID=@SupportProvideID   
   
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
    WHERE CM.SupportProviderID = @SupportProvideID   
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
  INNER JOIN SupportProviderCandidateAssignTxn CAT WITH (NOLOCK)    
   ON CAT.CandidateID = CCM.CandidateID    
  WHERE CCM.SupportProviderID=@SupportProvideID    
   AND CCM.StatusID IN (2,5)   
   AND CAT.UserID = @UserID    
   --AND CCM.IsActive = 1   
     
  IF @FreeTextSearch != '""' AND @FreeTextSearch IS NOT NULL   
   BEGIN    
    SET @SCNT=@SCNT+1     
    INSERT INTO #BasicSearchCandidate     
    SELECT DISTINCT    
      CBD.CandidateID    
    FROM #BasicSearchCandidate cand   
    INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)   
     ON CBD.CandidateID = Cand.CandidateID   
     AND EXISTS    
    (SELECT value FROM STRING_SPLIT(@FreeTextSearch, ',')               
    WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  )    
       
   END   
            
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
   
   INSERT INTO #FinalCandidateSearch(CandidateID,RowNum)     
    SELECT  CandidateID,Row_Number() Over(partition by candidateID Order by CandidateID DESC) RowNum    
    FROM #BasicSearchCandidate;    
   DELETE FROM #FinalCandidateSearch WHERE rownum<>@SCNT   
      	
	--=============================================================================================
	--Getting data from kinked server
	DECLARE @Min INT = 0    
  DECLARE @Max INT = 0,@ClientID INT=0    
    
  SELECT    
   ROW_NUMBER() OVER (ORDER BY LinkedServerID) RowNum    
     ,LinkedServerID INTO #tmpChannel    
  FROM LinkedServerMaster WITH (NOLOCK);    
    
  SELECT    
   @Min = MIN(RowNum)    
     ,@Max = MAX(RowNum)    
  FROM #tmpChannel    
    
    
  DECLARE @CountryName VARCHAR(150) = 'United States'    
  SELECT    
   @CountryName = CM.CountryName    
  FROM CountryMaster CM WITH (NOLOCK)    
  WHERE CM.CountryID = @CountryID    
  IF (@CountryID = 0)    
  BEGIN    
   SET @CountryName = NULL    
  END    
  CREATE TABLE #BasicTemp (    
   CandidateID INT    
  );    
    
  WHILE (@Min <= @Max)    
  BEGIN    
    
  DECLARE @LinkedServerID INT = 0    
  SELECT    
   @LinkedServerID = LinkedServerID    
  FROM #tmpChannel    
  WHERE rownum = @Min;   
    
  DECLARE @LinkedServerName VARCHAR(100)    
      ,@DatabaseName VARCHAR(100)    
      ,@IsLinkedServer BIT = 0    
      ,@IsActive BIT = 0    
      ,@IsLinked BIT = 0    
      ,@CompanyID INT=0    
    
  SELECT    
   @LinkedServerName = LinkedServerName    
     ,@DatabaseName = DatabaseName    
     ,@IsLinkedServer = IsLinkedServer    
     ,@IsActive = IsActive    
     ,@CompanyID=CompanyID    
  FROM LinkedServerMaster WITH (NOLOCK)    
  WHERE LinkedServerID = @LinkedServerID    
           
  DECLARE @query NVARCHAR(MAX);    
    
  DECLARE @Result INT = 0    
  DECLARE @ViewName VARCHAR(150) = 'vw_SC_SupportProvider_Candidate_Status'    
    
  IF (@IsActive = 1)    
  BEGIN    
   DECLARE @SqlQuery NVARCHAR(MAX) = 'IF EXISTS (            
        SELECT 1 
		FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].sys.views        
        WHERE name = ''' + @ViewName + '''            
       )            
       SET @Result = 1            
       ELSE            
       SET @Result = 0'    
   -- Execute the dynamic query using sp_executesql            
   EXEC sp_executesql @SqlQuery    
         ,N'@Result INT OUTPUT'    
         ,@Result OUTPUT    
    
   IF (@IsLinkedServer = 1    
    AND @Result = 1)    
   BEGIN    
    IF EXISTS (SELECT    
       1    
      FROM sys.servers    
      WHERE name = @LinkedServerName    
      AND is_linked = 1)    
    BEGIN    
     SET @IsLinked = 1    
    END    

    DECLARE @LinkCandidateIDs NVARCHAR(MAX)

    IF (@IsLinked = 1)    
    BEGIN    
		SELECT @LinkCandidateIDs = STRING_AGG(CAST(CM.LinkID AS NVARCHAR(36)), ',')
		FROM #FinalCandidateSearch fcs
		INNER JOIN CandidateMaster CM WITH (NOLOCK)
			ON fcs.CandidateID = CM.CandidateID
			
		SET @query = '
		SELECT distinct vw.CandidateID 
		FROM [' + @LinkedServerName + '].' + @DatabaseName + '.[dbo].[vw_SC_SupportProvider_Candidate_Status] vw
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = vw.CandidateID
		WHERE CM.LinkID IN (' + @LinkCandidateIDs + ') AND StatusFilter IS NOT NULL';
		   print @query       
     INSERT INTO #BasicTemp (CandidateID)    
     EXEC sp_executesql @query;    
    END    
   END    
   ELSE    
   BEGIN    
    IF (@Result = 1)    
    BEGIN      

		SELECT @LinkCandidateIDs = STRING_AGG(CAST(CM.LinkID AS NVARCHAR(36)), ',')
		FROM #FinalCandidateSearch fcs
		INNER JOIN CandidateMaster CM WITH (NOLOCK)
			ON fcs.CandidateID = CM.CandidateID

		SET @query = '
		SELECT distinct vw.CandidateID 
		FROM [' + @LinkedServerName + '].' + @DatabaseName + '.[dbo].[vw_SC_SupportProvider_Candidate_Status] vw
		INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = vw.CandidateID
		WHERE CM.LinkID IN (' + @LinkCandidateIDs + ') AND StatusFilter IS NOT NULL';
          
     INSERT INTO #BasicTemp (CandidateID)    
     EXEC sp_executesql @query;    
    END    
   END    
  END    
    
  SET @Min = @Min + 1    
  END    	  
  
	--=============================================================================================
   
   ;with result as( SELECT DISTINCT CandidateID   
    FROM #BasicTemp   WITH (NOLOCK)               
   )   
   
   SELECT [Count]=Count(0)    
   FROM   result R    
   -- ON R.CandidateID=S.CandidateID   
   --INNER JOIN RequirementMaster RM WITH(NOLOCK)   
   --  ON RM.RequirementID=S.RequirementID   
   -- INNER JOIN #AssociateClient AC    
   --  ON AC.ClientID=RM.ClientID   
   --WHERE StatusFilter IS NOT NULL   
   
   
  DROP TABLE #AssociateClient    
  DROP TABLE #BasicSearchCandidate    
  DROP TABLE #FinalCandidateSearch   
     DROP TABLE #BasicTemp    
  DROP TABLE #tmpChannel  
   SET NOCOUNT OFF;   
 END TRY   
 BEGIN CATCH   
  EXEC uspErrorHandling;   
    END CATCH;   
END

GO

