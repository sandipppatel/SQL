
CREATE PROCEDURE[USP_SC_SupportProvider_Get_JobAlertJobList_SP]     
-- =============================================    
/*    
Author   :  Shilpa Kulkarni    
Created date : 5th Sept 2024
Description  : Get JobAlert Job List    
Parameter  : EXEC [USP_SC_SupportProvider_Get_JobAlertJobList] 1,10,51,12245    
*/    
-- =============================================    
@PageNo INT= 1,    
@PageSize INT= 10,    
@JobAlertId Int = 0,    
@UserId INT = 0,    
@SupportProviderID INT = 0    
AS    
    BEGIN    
        BEGIN TRY    
            SET NOCOUNT ON;    
    DECLARE  @FirstRecord int     
           SET @FirstRecord = (@PageNo - 1) * @PageSize;    
    
                   
    CREATE TABLE #AssociateClient (ClientID INT);    
    CREATE TABLE #BasicSearchRequirement (RequirementID INT);    
    CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);    
    CREATE TABLE #BasicRemoteRequirement (RequirementID INT);    
    CREATE TABLE #BasicCategoryRequirement (RequirementID INT);    
    CREATE TABLE #BasicCityRequirement (RequirementID INT);    
    CREATE TABLE #BasicStateRequirement (RequirementID INT);    
    CREATE TABLE #BasicCountryRequirement (RequirementID INT);    
    CREATE TABLE #BasicZipcodeRequirement (RequirementID INT);    
    
          DECLARE @IsVMP BIT    
          SELECT @IsVMP=ISNULL(IsVMP,0) FROM SupportProviderMaster WITH(NOLOCK) WHERE SupportProviderId=@SupportProviderID    
              
          IF(@IsVMP=1)    
     BEGIN    
      INSERT INTO #AssociateClient(ClientID)    
      SELECT CRT.ClientID    
      FROM ClientReferralTxn CRT WITH (NOLOCK)     
      INNER JOIN ClientMaster C WITH (NOLOCK)    
       ON C.ClientID = CRT.ClientID      
      INNER JOIN SupportProviderMaster CM WITH (NOLOCK)     
       ON CM.SupportProviderId = CRT.ReferredByCompanyID      
      INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)     
       ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId            
            WHERE ReferredByCompanyID = @SupportProviderID    
              AND CM.IsActive=1 --client Status Active    
              AND CRT.IsActive=1 -- associate employer status active    
                AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved     
           END    
          ELSE    
     BEGIN    
      INSERT INTO #AssociateClient(ClientID)    
      SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1    
     END    
        
    --=========================================    
    --intial jobs open and pipline    
    --=========================================    
    INSERT INTO #BasicSearchRequirement    
    SELECT DISTINCT RM.RequirementID    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN #AssociateClient AC     
     ON AC.ClientID=RM.ClientID    
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)    
     ON RST.RequirementID = RM.RequirementID    
    INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)    
     ON RUT.RequirementID=RM.RequirementID    
    WHERE StatusID IN (1,7) -- Open Status/Pipeline    
     AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today    
     AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead    
    
    
    DECLARE @Keyword VARCHAR(100) =NULL;    
    DECLARE @JobTypeID INT = 0;    
    DECLARE @Cnt INT=0    
        
    SELECT @Keyword = Keyword ,@JobTypeID = JobTypeID FROM SupportProviderJobAlert WITH(NOLOCK)    
    WHERE SupportProviderJobAlertID = @JobAlertId    
    
    IF @Keyword IS NOT NULL AND @Keyword <> '""'    
     BEGIN    
      print 'keywords'     
      SET @Keyword = dbo.Udf_SC_ProperStringforFullTextSearch(@Keyword);      
      INSERT INTO #BasicKeywordsRequirement    
      SELECT DISTINCT RM.RequirementID    
      FROM RequirementMaster RM WITH (NOLOCK)    
      INNER JOIN #BasicSearchRequirement tmp     
       ON tmp.RequirementID=RM.RequirementID    
      INNER JOIN JobTitleMASter JT WITH (NOLOCK)    
       ON RM.JobTitleID = JT.JobTitleID    
 WHERE CONTAINS(JT.JobTitleText, @Keyword)           
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicKeywordsRequirement    
      SELECT RequirementID    
       FROM #BasicSearchRequirement tmp          
     END    
    
    
    IF EXISTS(select 1 from SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId)    
     BEGIN    
      print 'remote type'    
      INSERT INTO #BasicRemoteRequirement    
      SELECT RM.RequirementID    
      FROM RequirementMaster RM WITH (NOLOCK)    
      INNER JOIN #BasicSearchRequirement tmp     
       ON tmp.RequirementID=RM.RequirementID    
      LEFT JOIN RemoteOptionTypeMaster ROTM WITH(NOLOCK)    
       ON ROTM.RemoteOptionTypeID=RM.RemoteOptionTypeID    
      WHERE   RM.RemoteOptionTypeID IN ( select RemoteOptionTypeID FROM SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK)    
        WHERE SupportProviderJobAlertID = @JobAlertId)           
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicRemoteRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
    
    IF EXISTS(select 1 from SupportProviderJobAlertCategoryTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId)    
     BEGIN    
      INSERT INTO #BasicCategoryRequirement    
       SELECT RM.RequirementID    
       FROM RequirementMaster RM WITH (NOLOCK)    
       INNER JOIN #BasicSearchRequirement tmp     
        ON tmp.RequirementID=RM.RequirementID    
       Inner join Categorymaster cat WITH(NOLOCK)    
        ON cat.CategoryID=RM.CategoryID    
       WHERE  RM.CategoryID IN ( select CategoryID FROM SupportProviderJobAlertCategoryTxn WITH(NOLOCK)    
        WHERE SupportProviderJobAlertID = @JobAlertId)    
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicCategoryRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
       
    
    
    IF EXISTS(select 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertId AND CityID IS NOT NULL)    
     BEGIN    
      print 'not any of this state or city or xipcode'      
      INSERT INTO #BasicCityRequirement    
      SELECT RM.RequirementID    
      FROM RequirementMaster RM WITH (NOLOCK)    
      INNER JOIN #BasicSearchRequirement tmp     
       ON tmp.RequirementID=RM.RequirementID    
      INNER JOIN RequirementLocation RL WITH (NOLOCK)    
       ON RM.RequirementID = RL.RequirementID    
      INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)    
       ON RL.AddressID=RLOC.AddressID    
      WHERE  RLOC.CityID IN ( select CityID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertId)    
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicCityRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
        
        
    IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND StateID IS NOT NULL)    
     BEGIN    
       INSERT INTO #BasicStateRequirement    
       SELECT RM.RequirementID    
       FROM RequirementMaster RM WITH (NOLOCK)    
       INNER JOIN #BasicSearchRequirement tmp     
        ON tmp.RequirementID=RM.RequirementID    
       INNER JOIN RequirementLocation RL WITH (NOLOCK)    
        ON RM.RequirementID = RL.RequirementID    
       INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)    
        ON RL.AddressID=RLOC.AddressID          
       WHERE  RLOC.StateID IN ( SELECT StateID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
        WHERE SupportProviderJobAlertID = @JobAlertId)    
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicStateRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
       
       
    IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND CountryID IS NOT NULL)    
     BEGIN    
       INSERT INTO #BasicCountryRequirement    
       SELECT RM.RequirementID    
       FROM RequirementMaster RM WITH (NOLOCK)    
       INNER JOIN #BasicSearchRequirement tmp     
        ON tmp.RequirementID=RM.RequirementID    
       INNER JOIN RequirementLocation RL WITH (NOLOCK)    
        ON RM.RequirementID = RL.RequirementID    
       INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)    
        ON RL.AddressID=RLOC.AddressID          
       WHERE  RLOC.CountryID IN( SELECT CountryID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
        WHERE SupportProviderJobAlertID = @JobAlertId)    
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicCountryRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
    
    IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertId AND ZIPCode IS NOT NULL)    
     BEGIN    
       INSERT INTO #BasicZipcodeRequirement    
       SELECT RM.RequirementID    
       FROM RequirementMaster RM WITH (NOLOCK)    
       INNER JOIN #BasicSearchRequirement tmp     
        ON tmp.RequirementID=RM.RequirementID    
       INNER JOIN RequirementLocation RL WITH (NOLOCK)    
        ON RM.RequirementID = RL.RequirementID    
       INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)    
        ON RL.AddressID=RLOC.AddressID          
       WHERE  RLOC.ZIPCodeID IN( SELECT ZIPCode FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
        WHERE SupportProviderJobAlertID = @JobAlertId)    
     END    
    ELSE    
     BEGIN    
      INSERT INTO #BasicZipcodeRequirement    
      SELECT RequirementID    
      FROM #BasicSearchRequirement tmp     
     END    
      
        
         
    SELECT JT.JobTitleText    
          ,JTM.JobTypeText    
       ,OTM.DisplayCaption RemoteOptionType    
       ,Rm.RequirementDuration    
       ,Rm.RequirementID    
       ,Rm.RequirementJobDescription    
       ,RequirementJobDescriptionText=REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', '')    
       ,DM.DepartmentName    
       ,CM.ClientName    
       ,vw_Add.BaseAddress as Location    
       ,RM.CreatedDate     
       ,CM.ClientID    
       ,ClientReferralTxn.ReferralClientID    
       ,COUNT(0) OVER () AS TotalCount    
       ,COALESCE (UT.UserRequirementActivityTxnID,0) as UserRequirementActivityTxnID,    
        (select top 1 JobActivityDate from UserRequirementActivityTxn RA where RA.UserID = @UserId and RA.RequirementID = RM.RequirementID    
        order by JobActivityDate desc) ViewDate,    
        (Select     
           Count (1) from Selection S with (Nolock)     
              inner join  MultipleSelection M with (Nolock)    
        on S.SelectionID = M.SelectionID     
            where M.ActionTaken = 3    
        and S.RequirementID = RM.RequirementID    
        and M.UserID = @UserId     
        And M.CompanyID IS NOT NULL and M.CompanyID > 1) CandidateAppliedCount    
    FROM #BasicKeywordsRequirement k    
    INNER JOIN #BasicCountryRequirement c ON c.RequirementID=k.RequirementID    
    INNER JOIN #BasicRemoteRequirement rmt ON rmt.RequirementID=k.RequirementID    
    INNER JOIN #BasicCategoryRequirement cat ON cat.RequirementID=k.RequirementID    
    INNER JOIN #BasicCityRequirement emp ON emp.RequirementID=k.RequirementID    
    INNER JOIN #BasicStateRequirement rad ON rad.RequirementID=k.RequirementID    
    INNER JOIN #BasicZipcodeRequirement zip ON zip.RequirementID=k.RequirementID    
    INNER JOIN #BasicCountryRequirement county ON county.RequirementID=k.RequirementID    
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON k.RequirementID = RM.RequirementID                 
    LEFT JOIN UserRequirementActivityTxn UT WITH (NOLOCK)     
     ON UT.RequirementID = RM.RequirementID and UT.UserID = @UserId and UT.JobActivityTypeID = 2     
    LEFT JOIN ClientMaster Client WITH(NOLOCK)     
     ON Client.ClientID=RM.ClientID    
    LEFT JOIN JobTitleMaster JT WITH (NOLOCK)      
     ON JT.JobTitleID = RM.JobTitleID    
    LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)      
     ON JTM.JobTypeID = RM.JobTypeID    
    LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK)     
     ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID    
    LEFT JOIN DepartmentMaster DM WITH (NOLOCK)     
     ON DM.DepartmentID = RM.DepartmentID    
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)     
     ON CM.ClientID = RM.ClientID and CM.IsActive = 1    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
     ON RL.RequirementID = rm.RequirementID    
    LEFT JOIN AddressMaster AM WITH (NOLOCK)     
     ON RL.AddressID = AM.AddressID    
    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
     ON vw_add.AddressID=AM.AddressID    
    LEFT JOIN (    
     SELECT  MAX(ClientID) as ReferralClientID     
      FROM ClientReferralTxn CRT WITH(NOLOCK)    
      INNER JOIN ClientReferralStatusTxn CRST WITH(NOLOCK)    
       ON CRT.ClientReferralTxnId=CRST.ClientReferralTxnId    
      WHERE CRT.ReferredByCompanyID=@SupportProviderID             AND CRT.IsActive=1 -- associate employer status active             AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved    
      GROUP BY ClientID    
        )ClientReferralTxn ON ClientReferralTxn.ReferralClientID =RM.ClientID    
       order by rm.CreatedDate     
    Offset @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY     
    
   DROP TABLE #AssociateClient     
   DROP TABLE #BasicSearchRequirement;    
   DROP TABLE #BasicKeywordsRequirement     
   DROP TABLE #BasicRemoteRequirement     
   DROP TABLE #BasicCategoryRequirement     
   DROP TABLE #BasicCityRequirement     
   DROP TABLE #BasicStateRequirement     
   DROP TABLE #BasicCountryRequirement     
   DROP TABLE #BasicZipcodeRequirement    
    END TRY    
    BEGIN CATCH    
  EXEC uspErrorHandling;    
    END CATCH;    
END;

GO

