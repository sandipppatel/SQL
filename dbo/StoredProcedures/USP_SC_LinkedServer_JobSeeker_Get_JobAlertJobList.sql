
CREATE PROCEDURE[USP_SC_LinkedServer_JobSeeker_Get_JobAlertJobList]     
-- =============================================    
/*    
Author   : Haresh Kyada   
Created date : 08 FEB 2024  
Description  : get rocommeneded job list    
Parameter  : EXEC [USP_SC_LinkedServer_JobSeeker_Get_JobAlertJobList] 'B99AA412-A46C-4A87-97EF-145F3F74F5EA',5  
============================================= */   
@LinkID VARCHAR(36)=NULL  
,@Keyword VARCHAR(1000)=NULL  
,@JobType VARCHAR(100)=NULL  
,@RemoteOption VARCHAR(1000)=NULL  
,@Category VARCHAR(1000)=NULL  
,@City VARCHAR(1000)=NULL  
,@State VARCHAR(1000)=NULL  
,@Country VARCHAR(1000)=NULL  
,@Zipcode VARCHAR(1000)=NULL  
AS    
    BEGIN    
        BEGIN TRY    
            SET NOCOUNT ON;    
  
   CREATE TABLE #BasicTemp(  
    JobTitleText varchar(150)   
    ,JobTypeText varchar(150)  
    ,RemoteOptionType varchar(150)   
    ,RequirementDuration varchar(150)  
    ,RequirementID int  
    ,DepartmentName varchar(150)  
    ,ClientName varchar(150)  
    ,Location varchar(150)  
    ,CreatedDate datetime  
    ,ClientID int  
    ,TotalCount int  
    ,ViewDate datetime  
    ,TalentChannelID int)  
  
  
   CREATE TABLE #BasicSearchRequirement (RequirementID INT);      
   CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);      
     
   CREATE TABLE #BasicRemoteRequirement (RequirementID INT);  
   CREATE TABLE #BasicCategoryRequirement (RequirementID INT);  
   CREATE TABLE #BasicCityRequirement (RequirementID INT);      
   CREATE TABLE #BasicStateRequirement (RequirementID INT);      
   CREATE TABLE #BasicZipcodeRequirement (RequirementID INT);      
   CREATE TABLE #BasicCountryRequirement (RequirementID INT);      
   ---==================================================  
   --SourcePros  
   --===================================================  
   DECLARE @CandidateID INT  
  
   SELECT @CandidateID=CandidateID FROM CandidateMaster with(nolock) Where LinkID=@LinkID  
  
   DECLARE @JobTypeID INT=0  
   SELECT @JobTypeID=JobTypeID FROM JobTypeMaster with(nolock) where JobTypeText=@JobType  
  
   Insert into #BasicSearchRequirement(RequirementID)    
   SELECT RM.RequirementID    
   FROM RequirementStatusTxn CTE WITH(NOLOCK)    
    INNER JOIN RequirementMaster RM WITH(NOLOCK)   
     ON RM.RequirementID=CTE.RequirementID  
    INNER JOIN JobTypeMaster JTM WITH(NOLOCK)   
     ON JTM.JobTypeID=RM.JobTypeID  
   WHERE StatusID = 1 AND((ISNULL(@JobTypeID,0)>0 AND RM.JobTypeID=@JobTypeID) OR (ISNULL(@JobTypeID,0)=0 AND 1=1))  
     
  
   IF(@Keyword IS NOT NULL AND @Keyword<>'' AND @Keyword<>'""')  
    BEGIN  
     INSERT INTO #BasicKeywordsRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
      INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID  
         INNER JOIN JobTitleMaster JT with (nolock)   
       ON JT.JobTitleID = RM.JobTitleID  
        WHERE JT.JobTitleText like '%'+@Keyword+'%'   
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicKeywordsRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
   IF(@RemoteOption IS NOT NULL AND @RemoteOption<>'' AND @RemoteOption<>'""')  
     BEGIN  
      INSERT INTO #BasicRemoteRequirement(RequirementID)  
      SELECT RM.RequirementID  
      FROM RequirementMaster RM with (nolock)  
       INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID  
      WHERE RM.RemoteOptionTypeID IN ( SELECT RTM.RemoteOptionTypeID FROM RemoteOptionTypeMaster RTM WITH(nolock)  
        WHERE RTM.DisplayCaption IN(select data from  dbo.Split(@RemoteOption,'#')))  
     END  
    ELSE  
     BEGIN  
      INSERT INTO #BasicRemoteRequirement(RequirementID)  
      SELECT RequirementID  
      FROM #BasicSearchRequirement   
     END  
   IF(@Category IS NOT NULL AND @Category<>'' AND @Category<>'""')  
    BEGIN  
     INSERT INTO #BasicCategoryRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
      INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID  
     WHERE  RM.CategoryID IN ( SELECT RTM.CategoryID FROM CategoryMaster RTM WITH(nolock)  
        WHERE RTM.CategoryName IN(select data from  dbo.Split(@Category,'#')))  
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicCategoryRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
  
   IF(@City IS NOT NULL AND @City<>'' AND @City<>'""')  
    BEGIN  
     INSERT INTO #BasicCityRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
     INNER JOIN RequirementLocation RL WITH (NOLOCK)   
      ON RL.RequirementID = rm.RequirementID  
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
      ON vw_add.AddressID=RL.AddressID  
     WHERE  vw_add.CityID IN ( select data from  dbo.Split(@City,'#'))  
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicCityRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
   IF(@State IS NOT NULL AND @State<>'' AND @State<>'""')  
    BEGIN  
     INSERT INTO #BasicStateRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
     INNER JOIN RequirementLocation RL WITH (NOLOCK)   
      ON RL.RequirementID = rm.RequirementID  
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
      ON vw_add.AddressID=RL.AddressID  
     WHERE  vw_add.StateID IN (select data from  dbo.Split(@State,'#'))  
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicStateRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
  
   IF(@Country IS NOT NULL AND @Country<>'' AND @Country<>'""')  
    BEGIN  
     INSERT INTO #BasicCountryRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
     INNER JOIN RequirementLocation RL WITH (NOLOCK)   
      ON RL.RequirementID = rm.RequirementID  
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
      ON vw_add.AddressID=RL.AddressID  
     WHERE  vw_add.CountryID IN (select data from  dbo.Split(@Country,'#'))  
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicCountryRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
   IF(@Zipcode IS NOT NULL AND @Zipcode<>'' AND @Zipcode<>'""')  
    BEGIN  
     INSERT INTO #BasicZipcodeRequirement(RequirementID)  
     SELECT RM.RequirementID  
     FROM RequirementMaster RM with (nolock)  
     INNER JOIN RequirementLocation RL WITH (NOLOCK)   
      ON RL.RequirementID = rm.RequirementID  
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
      ON vw_add.AddressID=RL.AddressID  
     WHERE  vw_add.ZIPCodeID IN (select data from  dbo.Split(@Zipcode,'#'))  
    END  
   ELSE  
    BEGIN  
     INSERT INTO #BasicZipcodeRequirement(RequirementID)  
     SELECT RequirementID  
     FROM #BasicSearchRequirement   
    END  
  
   INSERT INTO #BasicTemp(JobTitleText  
     ,JobTypeText  
     ,RemoteOptionType  
     ,RequirementDuration  
     ,RequirementID  
     ,DepartmentName  
        ,ClientName  
        ,Location  
        ,CreatedDate   
        ,ClientID  
     ,TotalCount  
     ,ViewDate  
     ,TalentChannelID)  
        select  
          JT.JobTitleText  
             ,JTM.JobTypeText  
          ,OTM.DisplayCaption RemoteOptionType  
          ,Rm.RequirementDuration  
          ,Rm.RequirementID  
          ,DM.DepartmentName  
          ,CM.ClientName  
          ,vw_Add.BaseAddress as Location  
          ,RM.CreatedDate   
          ,CM.ClientID  
       ,0 as  TotalCount  
          ,(select top 1 JobActivityDate   
              from CandidateRequirementActivityTxn RA   
             where RA.CandidateID = @CandidateId   
           and RA.RequirementID = RM.RequirementID  
             order by JobActivityDate desc) ViewDate  
     ,TalentChannelID=3  
                from  #BasicSearchRequirement k  
    INNER JOIN #BasicKeywordsRequirement keyw  
     ON keyw.RequirementID=k.RequirementID   
     INNER JOIN #BasicRemoteRequirement remo     
     ON remo.RequirementID=k.RequirementID      
    INNER JOIN #BasicCategoryRequirement tcat     
     ON tcat.RequirementID=k.RequirementID     
    INNER JOIN #BasicCityRequirement c     
     ON c.RequirementID=k.RequirementID    
    INNER JOIN #BasicStateRequirement tstate     
     ON tstate.RequirementID=k.RequirementID  
    INNER JOIN #BasicZipcodeRequirement tzip     
     ON tzip.RequirementID=k.RequirementID   
    INNER JOIN #BasicCountryRequirement tcoun    
     ON tcoun.RequirementID=k.RequirementID   
  
     INNER JOIN RequirementMaster RM WITH (NOLOCK)     
     ON k.RequirementID = RM.RequirementID      
       LEFT JOIN JobTitleMaster JT with (nolock)   
             on JT.JobTitleID = RM.JobTitleID  
       LEFT JOIN JobTypeMaster JTM with (nolock)   
             on JTM.JobTypeID = RM.JobTypeID  
       LEFT JOIN RemoteOptionTypeMaster OTM with (nolock)   
             on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID  
       LEFT JOIN DepartmentMaster DM with (nolock)   
             on DM.DepartmentID = RM.DepartmentID  
       LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)   
             ON CM.ClientID = RM.ClientID  
       LEFT JOIN RequirementLocation RL WITH (NOLOCK)   
             ON RL.RequirementID = rm.RequirementID  
       LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)   
             ON vw_add.AddressID=RL.AddressID  
  
   --END OF SourcePros  
   --==========================  
  
   DELETE FROM  #BasicSearchRequirement ;      
   DELETE FROM  #BasicKeywordsRequirement ;     
  
   DELETE FROM  #BasicRemoteRequirement  
   DELETE FROM  #BasicCategoryRequirement  
   DELETE FROM  #BasicCityRequirement       
   DELETE FROM  #BasicStateRequirement       
   DELETE FROM  #BasicZipcodeRequirement       
   DELETE FROM  #BasicCountryRequirement     
  
  SELECT * from #BasicTemp  
  ORDER BY CreatedDate DESC    
    
  DROP TABLE  #BasicSearchRequirement ;      
  DROP TABLE  #BasicKeywordsRequirement ;     
  DROP TABLE  #BasicRemoteRequirement  
  DROP TABLE  #BasicCategoryRequirement  
  DROP TABLE  #BasicCityRequirement       
  DROP TABLE  #BasicStateRequirement       
  DROP TABLE  #BasicZipcodeRequirement       
  DROP TABLE  #BasicCountryRequirement     
  
  DROP TABLE #BasicTemp  
      END TRY    
        BEGIN CATCH    
            EXEC uspErrorHandling;    
        END CATCH;    
    END;

GO

