
  --exec Usp_SC_SupportProvider_Top_JobAlertJob 104562,null,null,null,null

  CREATE PROCEDURE[Usp_SC_SupportProvider_Top_JobAlertJob]         
-- =============================================        
/*        
Author   : Shilpa Kulkarni  
Created date : 12 Aug 2024      
Description  : Get JobAlert Job List        
Parameter  : EXEC [Usp_SC_SupportProvider_Top_JobAlertJob] 90147,null,'','',1,null        
    EXEC [Usp_SC_SupportProvider_Top_JobAlertJob] 2769,null,'','',null,null        
*/        
-- =============================================        
@UserID INT = 0,        
@Keywords NVARCHAR(500) = '""',        
@CityIDs VARCHAR(200) = NULL,        
@StateIDs VARCHAR(200) = NULL,        
@CountryID INT = 0,        
@ZipCodeIds AS NVARCHAR(500) = NULL        
AS        
    BEGIN        
        BEGIN TRY        
            SET NOCOUNT ON;        
        
   IF EXISTS(SELECT 1 FROM SupportProviderJobAlert SPT WITH(NOLOCK) WHERE SPT.UserID=@UserID)        
    BEGIN        
            
    CREATE TABLE #AssociateClient (ClientID INT);        
        
    DECLARE @IsVMP BIT        
    DECLARE @SupportProviderID INT        
    SELECT @IsVMP=ISNULL(IsVMP,0),@SupportProviderID=UM.SupportProviderID        
    FROM SupportProviderMaster SPM WITH(NOLOCK)         
    INNER JOIN UserMAster UM WITH(NOLOCK)         
     ON UM.SupportProviderID=SPM.SupportProviderID        
    WHERE UM.UserID=@UserID        
        
    IF(@IsVMP=1)        
     BEGIN        
      INSERT INTO #AssociateClient(ClientID)        
      SELECT CRT.ClientID        
      FROM ClientReferralTxn CRT WITH (NOLOCK)         
      INNER JOIN ClientMaster C WITH (NOLOCK)        
       ON C.ClientID = CRT.ClientID          
      INNER JOIN SupportProviderMaster SPM WITH (NOLOCK)         
       ON SPM.SupportProviderID = CRT.ReferredByCompanyID          
      INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)         
       ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId                
      WHERE ReferredByCompanyID = 4572        
       AND SPM.IsActive=1 --client Status Active        
       AND CRT.IsActive=1 -- associate employer status active        
       AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved         
     END        
    ELSE        
     BEGIN        
      INSERT INTO #AssociateClient(ClientID)        
      SELECT ClientID FROM ClientMaster SPM WITH(NOLOCK)  WHERE SPM.IsActive=1        
     END        
        
        
    DECLARE @FirstRec INT        
    ,@SCNT INT = 1        
          
    CREATE TABLE #BasicSearchRequirementFilter (RequirementID INT);          
    CREATE TABLE #TempRequirementIDs (RequirementID INT);        
        
    INSERT INTO #BasicSearchRequirementFilter        
    SELECT  DISTINCT  RM.RequirementID        
    FROM RequirementMaster RM WITH (NOLOCK)        
    INNER JOIN ClientMaster SPM WITH (NOLOCK)        
     ON SPM.ClientID = RM.ClientID        
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)        
     ON RST.RequirementID = RM.RequirementID -- and StatusID IN (1, 7)      
    INNER JOIN #AssociateClient client         
     ON client.ClientID=RM.ClientID         
    WHERE StatusID IN (1, 7) -- Open Status/Pipeline        
           
      
    IF @StateIDs =''        
     BEGIN        
      SET @StateIDs=NULL        
     END        
    IF @CityIDs =''        
     BEGIN        
      SET @CityIDs=NULL        
     END        
    IF @ZipCodeIds =''            
     BEGIN        
      SET @ZipCodeIds=NULL        
     END        
        
    IF @Keywords IS NOT NULL AND @Keywords <> '""'        
     BEGIN        
      SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);        
     END;        
    --==========================================================        
    --By Location        
    --==========================================================        
    IF (@CountryID IS NOT NULL AND @CountryID > 0)        
     BEGIN        
      print 'country'        
      IF @StateIDs IS NULL AND @CityIDs IS NULL AND @ZipCodeIds IS NULL        
       BEGIN           
         print 'state or city or xipcode'          
        INSERT INTO #BasicSearchRequirementFilter        
        SELECT RM.RequirementID        
        FROM RequirementMaster RM WITH (NOLOCK)        
        INNER JOIN #BasicSearchRequirementFilter tmp         
         ON tmp.RequirementID=RM.RequirementID        
        INNER JOIN RequirementLocation RL WITH (NOLOCK)        
         ON RM.RequirementID = RL.RequirementID        
        INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)        
         ON RL.AddressID=RLOC.AddressID        
        WHERE RLOC.CountryID=@CountryID        
       END        
      ELSE        
       BEGIN        
        print 'not any of this state or city or xipcode'          
        INSERT INTO #BasicSearchRequirementFilter        
        SELECT RM.RequirementID        
        FROM RequirementMaster RM WITH (NOLOCK)        
        INNER JOIN #BasicSearchRequirementFilter tmp         
         ON tmp.RequirementID=RM.RequirementID        
        INNER JOIN RequirementLocation RL WITH (NOLOCK)        
         ON RM.RequirementID = RL.RequirementID        
        INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)        
         ON RL.AddressID=RLOC.AddressID        
        INNER JOIN (        
         SELECT ZIPCodeID        
         FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)        
          WHERE ZCM.CountryID=@CountryID AND ZCM.StateID IN (SELECT DATA FROM dbo.Udf_SC_Split(@StateIDs, ','))        
         UNION         
         SELECT ZIPCodeID        
         FROM vw_SC_ZIPCodeMasterDetail ZCM WITH(NOLOCK)        
          WHERE ZCM.CountryID=@CountryID AND ZCM.CityID IN (SELECT DATA FROM dbo.Udf_SC_Split(@CityIDs, ','))        
         UNION         
         SELECT ZIPCodeID        
         FROM ZIPCodeMaster ZCM WITH(NOLOCK)        
         WHERE ZCM.ZIPcodeID IN (SELECT DATA FROM dbo.Udf_SC_Split(@ZipCodeIds, ','))        
        )x on x.ZIPCodeID=RLOC.ZIPCodeID            
            
       END        
      SET @SCNT = @SCNT + 1;        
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
         INSERT INTO #BasicSearchRequirementFilter        
         SELECT RM.RequirementID        
         FROM RequirementMaster RM WITH (NOLOCK)        
         INNER JOIN #BasicSearchRequirementFilter tmp         
          ON tmp.RequirementID=RM.RequirementID        
         INNER JOIN RequirementLocation RL WITH (NOLOCK)        
          ON RM.RequirementID = RL.RequirementID        
         INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)        
          ON RL.AddressID=RLOC.AddressID        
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
         )x on x.ZIPCodeID=RLOC.ZIPCodeID         
         SET @SCNT = @SCNT + 1;        
        END        
     END        
          
    IF @Keywords IS NOT NULL AND @Keywords <> '""'        
     BEGIN        
      print 'keywords'          
            
      INSERT INTO #BasicSearchRequirementFilter        
      SELECT DISTINCT RM.RequirementID        
      FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #BasicSearchRequirementFilter tmp         
       ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN JobTitleMASter JT WITH (NOLOCK)        
       ON RM.JobTitleID = JT.JobTitleID        
      WHERE CONTAINS(JT.JobTitleText, @Keywords)        
      UNION        
      SELECT DISTINCT        
       RM.RequirementID        
      FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #BasicSearchRequirementFilter tmp         
       ON tmp.RequirementID=RM.RequirementID        
      WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)        
        
      SET @SCNT = @SCNT + 1        
            
     END        
        
    ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID        
     FROM #BasicSearchRequirementFilter        
    )          
    INSERT INTO #TempRequirementIDs        
SELECT CTE.RequirementID         
    FROM CTE        
    INNER JOIN RequirementMaster RM        
     ON CTE.RequirementID = RM.RequirementID        
    WHERE RN = @SCNT        
    ORDER BY RM.CreatedDate DESC,RM.RequirementID DESC        
        
    print str(@SCNT)        
        
     --select * from #TempRequirementIDs        
        
        
    DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)        
    DECLARE @RequirementFinal TABLE (RequirementID INT)        
            
    DECLARE @Cnt INT = 1        
            
           
        
    CREATE TABLE #BasicSearchRequirement (RequirementID INT);             
    --CREATE TABLE #TempRequirementIDs (RequirementID INT);        
        
            
    --==========================================================        
    INSERT INTO #BasicSearchRequirement        
    SELECT DISTINCT RM.RequirementID        
    FROM RequirementMaster RM WITH (NOLOCK)        
    INNER JOIN ClientMaster SPM WITH (NOLOCK)        
     ON SPM.ClientID = RM.ClientID        
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)        
     ON RST.RequirementID = RM.RequirementID        
    WHERE StatusID IN (1, 7) -- Open Status/Pipeline        
          
        
        
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlert SPT WITH(NOLOCK)        
      WHERE SPT.UserID=@UserID)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #BasicSearchRequirement tmp         
       ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN JobTitleMaster JT WITH (NOLOCK)         
       ON JT.JobTitleID = RM.JobTitleID        
      INNER JOIN SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON  JT.JobTitleText LIKE '%'+ SPT.Keyword +'%'        
      WHERE SPT.UserID=@UserID        
     END        
          
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlertRemoteOptionTypeTxn SRT WITH(NOLOCK)        
     INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
      ON SPT.SupportProviderJobAlertID=SRT.SupportProviderJobAlertID        
     WHERE SPT.UserID=@UserID)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #BasicSearchRequirement tmp         
        ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN SupportProviderJobAlertRemoteOptionTypeTxn SRT WITH(NOLOCK)        
       ON SRT.RemoteOptionTypeID=RM.RemoteOptionTypeID        
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SRT.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID        
     END        
              
    IF EXISTS(select 1 from SupportProviderJobAlertCategoryTxn SRT WITH(NOLOCK)         
     INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
      ON SPT.SupportProviderJobAlertID=SRT.SupportProviderJobAlertID       
     WHERE SPT.UserID=@UserID)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM WITH (NOLOCK)        
      INNER JOIN #BasicSearchRequirement tmp         
        ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN SupportProviderJobAlertCategoryTxn SRT WITH(NOLOCK)        
       ON SRT.CategoryID=RM.CategoryID        
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SRT.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID        
       
     END        
           
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlertLocationTxn SC WITH(NOLOCK)        
     INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
      ON SPT.SupportProviderJobAlertID=SC.SupportProviderJobAlertID        
     WHERE SPT.UserID=@UserID        
      AND CityID IS NOT NULL)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM with (nolock)        
      INNER JOIN #BasicSearchRequirement tmp         
       ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RL.RequirementID = rm.RequirementID        
      INNER JOIN AddressMaster AM WITH (NOLOCK)         
       ON RL.AddressID = AM.AddressID        
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)         
       ON vw_add.AddressID=AM.AddressID        
      INNER JOIN SupportProviderJobAlertLocationTxn SC WITH(NOLOCK)        
       ON SC.CityID=vw_add.CityID         
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SC.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID        
     END        
           
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlertLocationTxn SS WITH(NOLOCK)         
     INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
      ON SPT.SupportProviderJobAlertID=SS.SupportProviderJobAlertID        
     WHERE SPT.UserID=@UserID        
      AND StateID IS NOT NULL)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM with (nolock)        
      INNER JOIN #BasicSearchRequirement tmp         
        ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RL.RequirementID = rm.RequirementID        
      INNER JOIN AddressMaster AM WITH (NOLOCK)         
       ON RL.AddressID = AM.AddressID        
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)         
       ON vw_add.AddressID=AM.AddressID        
      INNER JOIN SupportProviderJobAlertLocationTxn SS WITH(NOLOCK)        
       ON SS.StateID= vw_add.StateID        
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SS.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID        
             
     END        
           
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlertLocationTxn SC WITH(NOLOCK)         
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SC.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID AND CountryID IS NOT NULL)        
     BEGIN        
      SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM with (nolock)        
      INNER JOIN #BasicSearchRequirement tmp         
       ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RL.RequirementID = rm.RequirementID        
      INNER JOIN AddressMaster AM WITH (NOLOCK)         
  ON RL.AddressID = AM.AddressID        
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)         
       ON vw_add.AddressID=AM.AddressID        
      INNER JOIN SupportProviderJobAlertLocationTxn SC WITH(NOLOCK)         
       ON SC.CountryID=vw_add.CountryID        
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SC.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID         
             
     END        
           
    IF EXISTS(SELECT 1 FROM SupportProviderJobAlertLocationTxn SZ WITH(NOLOCK)         
     INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SZ.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID         
       AND ZIPCode IS NOT NULL)        
     BEGIN        
   SET @Cnt=@Cnt+1        
      INSERT INTO #BasicSearchRequirement(RequirementID)        
      SELECT RM.RequirementID        
      FROM RequirementMaster RM with (nolock)        
      INNER JOIN #BasicSearchRequirement tmp         
       ON tmp.RequirementID=RM.RequirementID        
      INNER JOIN RequirementLocation RL WITH (NOLOCK)         
       ON RL.RequirementID = rm.RequirementID        
      INNER JOIN AddressMaster AM WITH (NOLOCK)         
       ON RL.AddressID = AM.AddressID        
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)         
       ON vw_add.AddressID=AM.AddressID        
      INNER JOIN SupportProviderJobAlertLocationTxn SZ WITH(NOLOCK)         
       ON SZ.ZIPCode=vw_add.ZIPCodeID        
      INNER JOIN  SupportProviderJobAlert SPT WITH(NOLOCK)        
       ON SPT.SupportProviderJobAlertID=SZ.SupportProviderJobAlertID        
      WHERE SPT.UserID=@UserID              
     END        
           
      
        
    ;WITH CTE AS (SELECT ROW_NUMBER() OVER (PARTITION BY RequirementID ORDER BY RequirementID) RN,RequirementID        
     FROM #BasicSearchRequirement        
    )          
    INSERT INTO @RequirementFinal (RequirementID)         
       SELECT ttt.RequirementID        
            FROM CTE  ttt         
    INNER JOIN #TempRequirementIDs FRID         
     ON FRID.RequirementID=ttt.RequirementID        
         -- WHERE rn = @Cnt         
        
            
          SELECT TOP 6 JT.JobTitleText        
     ,JTM.JobTypeText        
     ,OTM.DisplayCaption RemoteOptionType        
     ,Rm.RequirementDuration        
     ,Rm.RequirementID        
     ,DM.DepartmentName        
     ,SPM.ClientName        
     ,vw_Add.BaseAddress as Location        
     ,RM.CreatedDate         
     ,SPM.ClientID        
     ,vw_Add.CityName        
     ,vw_Add.StateName        
     ,vw_Add.ZIPCode        
     ,COUNT(0) OVER () AS TotalCount        
     FROM @RequirementFinal RF         
     INNER JOIN  RequirementMaster RM with (nolock)        
      ON RF.RequirementID = RM.RequirementID        
     LEFT JOIN UserRequirementActivityTxn UT with (Nolock)         
      ON UT.RequirementID = RM.RequirementID and UT.UserID = @UserId and UT.JobActivityTypeID = 5         
     LEFT JOIN JobTitleMaster JT with (nolock)         
      ON JT.JobTitleID = RM.JobTitleID        
     LEFT JOIN JobTypeMaster JTM with (nolock)         
      ON JTM.JobTypeID = RM.JobTypeID        
     LEFT JOIN RemoteOptionTypeMaster OTM with (nolock)         
      ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID        
     LEFT JOIN DepartmentMaster DM with (nolock)         
      ON DM.DepartmentID = RM.DepartmentID        
     LEFT OUTER JOIN ClientMaster SPM WITH (NOLOCK)         
        ON SPM.ClientID = RM.ClientID        
     LEFT JOIN RequirementLocation RL WITH (NOLOCK)         
        ON RL.RequirementID = rm.RequirementID        
     LEFT JOIN AddressMaster AM WITH (NOLOCK)         
        ON RL.AddressID = AM.AddressID        
     LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)         
      ON vw_add.AddressID=AM.AddressID        
       ORDER BY rm.RequirementID DESC        
        
       drop table #BasicSearchRequirement        
   END        
    END TRY        
        BEGIN CATCH        
            EXEC uspErrorHandling;        
        END CATCH;        
    END;

GO

