

CREATE PROCEDURE [Usp_SC_JobSeeker_GetAll_RequirementOrder_RemoteType]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 08 NOV 2022  
-- Description : Get all remote type with count for my job order in candidate   
-- EXEC Usp_SC_JobSeeker_GetAll_RequirementOrder_RemoteType   'Developer',1,null,'35',NULL  
-- =============================================  
  
@Keywords NVARCHAR(500) = '""'  
,@CountryID INT = 1  
,@CityIDs VARCHAR(500) = NULL  
,@StateIDs VARCHAR(500) = NULL  
,@ZipCodeIds AS NVARCHAR(500) = NULL  
AS  
BEGIN  
 BEGIN TRY  
     SET NOCOUNT ON;  
       DECLARE @SCNT INT = 1  
  
    
  CREATE TABLE #BasicSearchRequirement (RequirementID INT, SCNT INT);  
  
  INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)  
  SELECT RM.RequirementID,@SCNT  
  FROM RequirementMaster RM WITH (NOLOCK)  
  INNER JOIN ClientMaster CM WITH (NOLOCK)  
   ON CM.ClientID = RM.ClientID  
  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)  
   ON RST.RequirementID = RM.RequirementID  
  WHERE StatusID IN (1, 7)  
  
    
  --==========================================================  
  --By Location  
  --==========================================================  
  IF (@CountryID IS NOT NULL AND @CountryID > 0)  
   BEGIN  
    SET @SCNT = @SCNT + 1   
    IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL  
     BEGIN  
      INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)  
      SELECT RM.RequirementID,@SCNT  
      FROM RequirementMaster RM WITH (NOLOCK)  
      INNER JOIN #BasicSearchRequirement tmp   
       ON tmp.RequirementID=RM.RequirementID  
      INNER JOIN RequirementLocation RL WITH (NOLOCK)  
       ON RM.RequirementID = RL.RequirementID  
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)  
       ON RL.AddressID=RLOC.AddressID  
      WHERE RLOC.CountryID=@CountryID  
     END  
    ELSE  
     BEGIN  
        
      INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)  
      SELECT RM.RequirementID,@SCNT  
      FROM RequirementMaster RM WITH (NOLOCK)  
      INNER JOIN #BasicSearchRequirement tmp   
       ON tmp.RequirementID=RM.RequirementID  
      INNER JOIN RequirementLocation RL WITH (NOLOCK)  
       ON RM.RequirementID = RL.RequirementID  
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)  
       ON RL.AddressID=RLOC.AddressID  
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
      )x on x.ZIPCodeID=RLOC.ZIPCodeID          
     END      
   END  
  --==========================================================  
  --By Jobtitle and Keywords  
  --==========================================================  
  IF @Keywords != '""'  
   BEGIN  
    SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);  
   END;  
  IF @Keywords IS NOT NULL AND @Keywords <> '""'  
   BEGIN  
    SET @SCNT = @SCNT + 1    
    INSERT INTO #BasicSearchRequirement(RequirementID,SCNT)  
    SELECT DISTINCT RM.RequirementID,@SCNT  
    FROM RequirementMaster RM WITH (NOLOCK)  
    INNER JOIN #BasicSearchRequirement tmp   
     ON tmp.RequirementID=RM.RequirementID  
    LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK)  
     ON RM.JobTitleID = JT.JobTitleID  
    WHERE CONTAINS(JT.JobTitleText, @Keywords)  
    UNION  
    SELECT DISTINCT  
     RM.RequirementID,@SCNT  
    FROM RequirementMaster RM WITH (NOLOCK)  
    INNER JOIN #BasicSearchRequirement tmp   
     ON tmp.RequirementID=RM.RequirementID  
    WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)  
   END  
  
    
  IF EXISTS (SELECT 1 FROM #BasicSearchRequirement)  
   BEGIN      
    ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID  
     FROM #BasicSearchRequirement  
    )    
      
    SELECT CTE.RequirementID   
    into #TempReqID FROM CTE      
    WHERE RN = @SCNT  
      
    SELECT ISNULL(ROTM.DisplayCaption,'Others') AS Label,   
     COUNT(RM.RequirementId) AS [Count]  
    FROM RemoteOptionTypeMaster ROTM   
    INNER JOIN (SELECT RM.RequirementID,RM.RemoteOptionTypeID  
     FROM  RequirementMaster RM WITH (NOLOCK)    
     INNER JOIN #TempReqID BR  
      ON BR.RequirementID=RM.RequirementID  
    )RM  ON RM.RemoteOptionTypeID=ROTM.RemoteOptionTypeID   
    GROUP BY ROTM.RemoteOptionTypeID, ROTM.DisplayCaption   
    ORDER BY COUNT(RM.RequirementID) DESC   
    DROP TABLE #TempReqID  
   END  
  ELSE  
   BEGIN  
      
    SELECT ISNULL(ROTM.DisplayCaption,'Others') AS Label,   
     COUNT(RM.RequirementId) AS [Count]  
    FROM RemoteOptionTypeMaster ROTM WITH (NOLOCK)    
     INNER JOIN RequirementMaster  RM WITH (NOLOCK)   
      ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID  
     WHERE RM.RemoteOptionTypeID IS NOT NULL      
     GROUP BY ROTM.RemoteOptionTypeID, ROTM.DisplayCaption   
     ORDER BY COUNT(RM.RequirementID) DESC   
   END  
    
  DROP TABLE #BasicSearchRequirement  
  SET NOCOUNT OFF;  
    
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
    END CATCH;  
END

GO

