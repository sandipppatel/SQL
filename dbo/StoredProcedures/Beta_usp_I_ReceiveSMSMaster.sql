  
CREATE PROCEDURE [Beta_usp_I_ReceiveSMSMaster]       
--Author  : Haresh Kyada      
--Created date : 09/19/2019      
--Description : Manipulation of SMSMaster Table.       
      
--Updated By :Sweta Rana      
--Date Modified : 11/17/2021      
--    
    
--SrNo  UpdatedOn  Updated by  Desc    
-- 1  11/17/2021  Sweta Rana  Added Condition @SMSNumber<>'1' ,  when SMSNumber =1 Then SMS Stops Sending      
-- 2  11/04/2024  Sandip Patel If @SMSRequirementID is zero then make as null value.   
-- 3  31-Jan-2025   Shailesh Desai  To add countrycode dynamic when inserted in SMSMaster and replace '+,(,),' ',-' with blank when sending  and checking Candidate is not UnSubscribe for SMS.  
--4.    03 April 2025     Srishti Gaur      Replace Carrer URL to TA     
    
@Flag INT=5      
,@SMSID INT = 0      
,@SMSStatus INT = 0      
,@SentDateTime DATETIME = NULL      
,@SMSBody VARCHAR(350) = ''      
,@SMSNumber VARCHAR(15) = ''      
,@SMSCandidateID INT = 0      
,@SMSRequirementID INT = 0      
,@SMSUserID INT = 0      
,@ActionID INT = 0      
,@CompanyID TINYINT=0      
AS      
BEGIN      
 BEGIN TRY        
  SET NOCOUNT ON       
    
  
  IF @SMSCandidateID = 0      
   BEGIN           
    IF  @SMSNumber <> '' AND @SMSNumber IS NOT NULL AND @SMSNumber<>'1' -- Sweta Rana 11/17/2021      
     BEGIN      
      DECLARE @SMSNumber_ VARCHAR(15) = ''            
   SET @SMSNumber_ = Replace(Replace(Replace(Replace(Replace(@SMSNumber, ' ' ,''),'(',''),')',''),'+',''),'-','')  
      SET @SMSNumber_ = CASE WHEN LEN(@SMSNumber_) = 11 THEN SUBSTRING(@SMSNumber_,2,11) ELSE @SMSNumber_ END      
      SELECT TOP 1 @SMSCandidateID=candidateId,@CompanyID=CompanyID       
       from CandidateMaster cand WITH (NOLOCK)          
       WHERE Mobile= @SMSNumber_  OR Home = @SMSNumber_ OR Work= @SMSNumber_      
            
     END       
   END      
    
  SET @SMSNumber = Replace(Replace(Replace(Replace(Replace(@SMSNumber, ' ' ,''),'(',''),')',''),'+',''),'-','')  
    
 IF (@CompanyID IS NULL OR @CompanyID=0)      
   BEGIN      
    SET @CompanyID=1      
   END      
    
 IF (@SMSCandidateID = 0 )    
 BEGIN    
 SET @SMSCandidateID = null    
 END    
    
 --IF(LEN(@SMSNumber_)=10)-- Sweta Rana 11/17/2021      
 --BEGIN      
  INSERT INTO [SMSMaster] (      
   SMSBody,SMSNumber,SMSDateTime,SMSStatus,IsSMSReceiveOrSend      
   ,CandidateID,RequirementID,UserID,ActionID,CompanyID)      
  VALUES (@SMSBody,@SMSNumber,GETDATE(),@SMSStatus,0      
   ,@SMSCandidateID,ISNULL((SELECT TOP 1 RequirementID FROM SMSMASTER      
    WHERE IsSMSReceiveOrSend = 1 and CandidateID = @SMSCandidateID      
    ORDER BY SMSID DESC),0)      
   ,@SMSUserID      
   ,ISNULL((SELECT TOP 1 ActionID FROM SMSMASTER      
    WHERE IsSMSReceiveOrSend = 1 and CandidateID = @SMSCandidateID      
    ORDER BY SMSID DESC),0)      
   ,@CompanyID       
   )      
  IF UPPER(@SMSBody) = 'STOP'       
   BEGIN      
    INSERT INTO CandidateFlag(CandidateID,FlagID,Comment,CompanyID)      
    VALUES(@SMSCandidateID,2,'Candidate has Unsubscribe SMS',@CompanyID)      
   END      
      
  IF UPPER(@SMSBody) = 'START'       
   BEGIN      
    DELETE FROM CandidateFlag       
    WHERE CandidateID = @SMSCandidateID AND FlagID = 2            
   END      
      
  Declare @CountryCode INT = 1;     
  SET @CountryCode = (SELECT ISNULL(C.CountryCode,1) FROM CountryMaster C WITH(NOLOCK)        
        JOIN CandidateMaster CM WITH(NOLOCK) ON C.CountryID = CM.CountryID         
        WHERE CM.CandidateID = @SMSCandidateID AND C.CountryID = CM.CountryID);   
      
  IF CHARINDEX('TEXT JOBS',@SMSBody) > 0        
   BEGIN           
     SET @SMSBody = 'Thanks for your interest. Visit https://talentarbor.uatrangamgroup.com/job-seeker to apply.'      
      
 IF NOT EXISTS (      
        SELECT 1      
        FROM Beta_vw_Candidate_Flags WITH (NOLOCK)      
        WHERE CandidateID = @SMSCandidateID      
          AND UnSubscribedSMS = 1      
    )  
 BEGIN  
     INSERT INTO [SMSMaster] (      
       SMSBody      
       ,SMSNumber      
       ,SMSDateTime      
       ,SMSStatus      
       ,IsSMSReceiveOrSend      
       ,CandidateID      
       ,RequirementID      
       ,UserID      
       ,ActionID      
       ,CompanyID      
       )      
      VALUES (      
       @SMSBody      
       ,CONCAT(@CountryCode,@SMSNumber)      
       ,GETDATE()      
       ,0--Sms is pending for send to candidate      
       ,1-- one for send and 0 for receive       
       ,@SMSCandidateID -- if candidate is exist then candidateID       
       ,0 --IF requirement is existe      
       ,@SMSUserID --auto generate user id      
       ,0 -- action status ie. sub,short,interview      
       ,@CompanyID--      
      )      
 END  
   END       
  ELSE IF CHARINDEX('TEXT',@SMSBody) > 0      
   BEGIN      
          
    Declare @RequirementID INT = 0;      
    Declare @Code Varchar(50) = null,@JobTitle Varchar(500) = null,@SiteUrl VARCHAR(500) = null;      
    DECLARE @RangamCareerSiteUrl VARCHAR(500);      
      
    SELECT @RangamCareerSiteUrl = KeyValue      
     FROM AppConfig WITH (NOLOCK)      
     WHERE CompanyID = 1     
        AND KeyText = 'TalentArbor.SiteUrl';      
      
    SET @Code = SUBSTRING(@SMSBody, CHARINDEX(' ', @SMSBody) + 1, LEN(@SMSBody));      
      
    SELECT top 1 @RequirementID = RequirementID      
       ,@JobTitle = JTM.JobTitleText       
    FROM RequirementMaster RM WITH(NOLOCK)       
     Inner Join JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID       
    WHERE RM.RequirementID LIKE '%' + @Code + '%'              
          
      
    IF(@RequirementID > 0)      
      BEGIN      
       --SET @SiteUrl = '<a target="_blank" href="'+@RangamCareerSiteUrl+'/jobs/jobdetails/'+LTRIM(STR(@RequirementID))+'"><b>'+@JobTitle+'</b></a>';      
      
       SET @SiteUrl = @RangamCareerSiteUrl+'job/details/'+LTRIM(STR(@RequirementID));      
      
       SET @SMSBody = 'Thanks for your interest in the position of ' + @JobTitle +'. Visit '+ @SiteUrl + 'to apply.'      
         
     IF NOT EXISTS (      
   SELECT 1      
   FROM Beta_vw_Candidate_Flags WITH (NOLOCK)      
   WHERE CandidateID = @SMSCandidateID      
     AND UnSubscribedSMS = 1      
   )     
  BEGIN  
     INSERT INTO [SMSMaster] (      
   SMSBody      
   ,SMSNumber      
   ,SMSDateTime      
   ,SMSStatus      
   ,IsSMSReceiveOrSend      
   ,CandidateID      
   ,RequirementID      
   ,UserID      
   ,ActionID      
   ,CompanyID      
   )      
     VALUES (      
   @SMSBody      
   ,CONCAT(@CountryCode,@SMSNumber)      
   ,GETDATE()      
   ,0      
   ,1      
   ,@SMSCandidateID      
   ,@RequirementID      
   ,@SMSUserID      
   ,0      
   ,@CompanyID      
     )   
     END  
      END       
     ELSE      
      BEGIN             
       --SET @SMSBody = 'Sorry, we couldn’t find any jobs! Please double-check the “job code” that you have entered. To see all of our available jobs, visit: https://www.rangam.com/jobs.'      
       SET @SMSBody = 'Sorry, we couldn’t find any jobs! Please check the “job code” that you have entered. To see available jobs, visit: https://talentarbor.uatrangamgroup.com/job-seeker.'      
    IF NOT EXISTS (      
   SELECT 1      
   FROM Beta_vw_Candidate_Flags WITH (NOLOCK)      
   WHERE CandidateID = @SMSCandidateID      
     AND UnSubscribedSMS = 1      
   )  
   BEGIN  
      INSERT INTO [SMSMaster] (      
     SMSBody      
     ,SMSNumber      
     ,SMSDateTime      
     ,SMSStatus      
     ,IsSMSReceiveOrSend      
     ,CandidateID      
     ,RequirementID      
     ,UserID      
     ,ActionID      
     ,CompanyID      
     )      
    VALUES (      
     @SMSBody      
     ,CONCAT(@CountryCode,@SMSNumber)      
     ,GETDATE()      
     ,0      
     ,1      
     ,@SMSCandidateID      
     ,0      
     ,@SMSUserID      
     ,0      
     ,@CompanyID      
    )    
   END  
      END      
   END      
      
    DECLARE @Time DATETIME= GETDATE();      
      INSERT INTO [dbo].CloudNotification      
       (IsSend,      
        UserID,      
        CandidateID,      
        CandidateName,      
        RequirementID,      
        RequirementCode,      
        NotificationRequestDateTime,      
        NotificationID      
       )      
      SELECT TOP 1 0 AS IsSend,      
       UserId = (SELECT TOP 1 UserId FROM SMSMASTER      
          WHERE IsSMSReceiveOrSend = 1 and CandidateID = @SMSCandidateID      
          ORDER BY SMSID DESC),      
       @SMSCandidateID,      
       isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,      
       RM.RequirementID,      
       RM.RequirementCode,      
       @Time,      
       9 AS NotificationID      
        FROM [dbo].SMSMaster SMS WITH (NOLOCK)      
         INNER JOIN CandidateMaster CM WITH (NOLOCK) ON SMS.CandidateID = CM.CandidateID      
         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON SMS.RequirementID = RM.RequirementID                               
      WHERE SMS.CandidateID = @SMSCandidateID      
      ORDER BY SMS.SMSID DESC      
 --END      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

