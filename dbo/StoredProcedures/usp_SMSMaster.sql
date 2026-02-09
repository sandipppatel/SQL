
CREATE PROCEDURE [dbo].[usp_SMSMaster]             
/*            
     Author: Nehal and Haresh AND Shailesh Desai             
  Created date: 28th Aug 2015 // Updated By : Shailesh Desai            
   Description: Manipulation of SMSMaster Table.            
    Parameters: -------------            
--  SrNo Updated Date  Updated By    Desc            
-- 1  07-March-2024  Shailesh Desai   For taking SMSNumber only with Valid mobile number            
-- 2  18-Apr-2024   Sandip Desai   For taking SMSNumber only with Valid mobile number            
-- 3  24-Jan-2025   Drashti Patel  For SMS service for UK and Ireland and germony.         
-- 4  25-Jan-2025   Vaibhavi Raval  To add countrycode dynamic when inserted in SMSMaster and replace '+,(,),' ',-' with blank when sending  
-- 5  29-Jan-2025   Vaibhavi Raval  Replace '+,(,),' ',-' with blank when sending  
*/            
            
            
 @Flag INT = 3            
 ,@SMSID INT = 0            
 ,@SMSStatus INT = 0            
 ,@SentDateTime DATETIME = NULL            
 ,@SMSBody VARCHAR(350) = ''            
 ,@SMSNumber VARCHAR(15) = ''            
 ,@SMSCandidateID INT = 0            
 ,@SMSRequirementID INT = 0            
 ,@SMSUserID INT = 0            
 ,@ActionID INT = 0            
AS            
BEGIN            
 BEGIN TRY              
  SET NOCOUNT ON            
  
  SET @SMSNumber = Replace(Replace(Replace(Replace(Replace(@SMSNumber, ' ' ,''),'(',''),')',''),'+',''),'-','')        
            
  IF @Flag = 1              
  BEGIN            
  Declare @CountryCode INT = (SELECT ISNULL(C.CountryCode,1) FROM CountryMaster C WITH(NOLOCK)      
  JOIN CandidateMaster CM WITH(NOLOCK) ON C.CountryID = CM.CountryID       
  WHERE CM.CandidateID = @SMSCandidateID AND C.CountryID = CM.CountryID);            
  --If @SMSUserID in (1081,1341,1340)            
      --BEGIN            
 IF NOT EXISTS (    
        SELECT 1    
        FROM Beta_vw_Candidate_Flags WITH (NOLOCK)    
        WHERE CandidateID = @SMSCandidateID    
          AND UnSubscribedSMS = 1    
    )    
    BEGIN    
        -- Candidate is not unsubscribed from SMS    
        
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
        )            
       VALUES (            
        @SMSBody            
        ,CONCAT(@CountryCode,@SMSNumber)            
        ,GETDATE()            
        ,@SMSStatus            
        ,1            
        ,@SMSCandidateID            
        ,@SMSRequirementID            
        ,@SMSUserID            
  ,@ActionID            
        )        
 END  
    --END            
  END            
  ELSE IF @Flag = 2            
  BEGIN            
   UPDATE [SMSMaster]            
   SET [SMSStatus] = @SMSStatus            
   WHERE [SMSID] = @SMSID            
  END            
  ELSE IF @Flag = 3            
  BEGIN            
   /*SELECT SMSID            
    ,SMSBody            
    ,SMSNumber = Replace(Replace(Replace(SMSNumber, ' ' ,''),'(',''),')','')            
    ,SMSDateTime            
    ,SMSStatus            
    ,IsSMSReceiveOrSend            
    ,SMSActualStatus            
    ,CandidateID            
    ,RequirementID            
    ,UserID            
    ,ActionID            
    ,SMSUniqueID            
    ,SMSDeliveryStatus            
    ,CompanyID            
   FROM [SMSMaster] WITH(NOLOCK)            
   WHERE [SMSStatus] = 0            
    AND IsSMSReceiveOrSend = 1            
    AND LEN(SMSNumber) >= 10                
    -- 1 = Send , 0 = Receive SMS  */          
 SELECT top(10) SMSID            
    ,SM.SMSBody            
    ,SMSNumber = Replace(Replace(Replace(Replace(Replace(SM.SMSNumber, ' ' ,''),'(',''),')',''),'+',''),'-','')          
    ,SM.SMSDateTime            
    ,SM.SMSStatus            
    ,SM.IsSMSReceiveOrSend            
    ,SM.SMSActualStatus            
    ,SM.CandidateID            
    ,SM.RequirementID            
    ,SM.UserID            
    ,SM.ActionID            
    ,SM.SMSUniqueID            
    ,SM.SMSDeliveryStatus            
    ,SM.CompanyID           
 ,CM.CountryID      
 ,CountryCode = (SELECT ISNULL(CountryCode,1) FROM CountryMaster WITH(NOLOCK) WHERE CountryID = CM.CountryID)      
   FROM [SMSMaster] SM WITH(NOLOCK)          
 INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SM.CandidateID          
   WHERE SM.[SMSStatus] = 0            
    AND SM.IsSMSReceiveOrSend = 1            
    AND LEN(SM.SMSNumber) >= 10            
  END            ELSE IF @Flag = 4            
  BEGIN            
   DECLARE @CandidateID INT            
            
   SELECT TOP 1 @CandidateID = CandidateID FROM CandidateMaster WHERE Mobile = @SMSNumber            
            
   IF NOT EXISTS ( SELECT * FROM CandidateFlag WHERE CandidateID IN ( SELECT CandidateID FROM CandidateMaster WHERE Mobile = @SMSNumber) AND FlagID = 2)            
   BEGIN       
    INSERT INTO CandidateFlag (            
     CandidateID            
     ,Comment            
     ,FlagID            
     )            
    VALUES (            
     @CandidateID            
     ,NULL            
     ,2            
     ) --2 for SMS flag for unsubscribe            
   END            
     --SET @SMSID=0            
     -- SELECT @SMSID=ISNULL((MAX(SendSMS_ID) + 1),0) FROM SMS_Send            
     -- SELECT @ReqCode=ISNULL(Req_Code,''),            
     -- @JTitleID=Job_Title_ID,            
     -- @Location=Location FROM Mst_Requirement WHERE Req_ID=@Req_ID            
     -- SELECT @JobTitle= j.Job_Title FROM Mst_Job_Title j WHERE j.Job_Title_ID=@JTitleID            
     -- SET @SMSBody='New position @ Rangam ' + @ReqCode + ': ' + RTRIM(LTRIM(replace(@JobTitle, char(9), '')))            
     --  + ' at ' + RTRIM(LTRIM(replace(@JobTitle, char(9), '')))             
     --  + ' http://www.hrteamplus.com/user/RequirementDisplay.aspx?rangam=' + @strDetails             
     --  --split the string from             
     -- declare @min as int            
     -- declare @max as int            
     -- DECLARE @Temp TABLE             
     -- (ID int,Number int)            
     -- insert into @Temp            
     --  select row_number()over(order by items asc)as rowNumber,Items            
     --   from dbo.DelimitedSplit8K(@candidateNumber,',')            
     --  select @min=MIN(ID),@max=MAX(ID) from @Temp            
     --  while(@min<=@max)            
     --  begin            
     --   SET @SMSID=0            
     --   SELECT @SMSID=ISNULL((MAX(SendSMS_ID) + 1),0) FROM SMS_Send            
     --   select @SMSNumber=Number from @Temp where ID=@min            
     --   ;with qr as            
     --    (            
     --     select Candidate_ID from mst_candidate             
     --     where home_phone like '%'+@SMSNumber+'%' or  Mobile_Phone like '%'+@SMSNumber+'%'            
     --    )            
     --    select  @Candidate_ID = Candidate_ID from qr where candidate_id = (select top 1 Candidate_ID from qr order by Candidate_ID             
     --    desc)            
     --    select @Candidate_ID = isnull(@Candidate_ID,0)             
     --    INSERT INTO SMS_Send (SendSMS_ID, Candidate_ID, Req_ID, SMSStatus,SentDateTime, SMSBody,SMSNumber, SMSFrom, Sent_By)            
     --    VALUES (@SMSID, @Candidate_ID, @Req_ID,0,GETDATE(),@SMSBody, @SMSNumber, @SMSFrom,@Sent_By)            
     --   set @min=@min+1            
     --  end            
  END            
  ELSE IF @Flag = 5            
  BEGIN            
    IF @SMSCandidateID = 0            
      BEGIN            
                 
      IF  @SMSNumber <>'' AND @SMSNumber IS NOT NULL             
       BEGIN            
            DECLARE @SMSNumber_ VARCHAR(15) = ''            
        SET @SMSNumber_ = Replace(@SMSNumber,'-','')            
        SET @SMSNumber_ = CASE WHEN LEN(@SMSNumber_) = 11 THEN SUBSTRING(@SMSNumber_,2,11) ELSE @SMSNumber_ END            
        Set @SMSCandidateID = (            
            SELECT TOP 1 CandidateID from CandidateMaster cand With (Nolock)                
            WHERE Mobile= @SMSNumber_  OR Home= @SMSNumber_ OR Work= @SMSNumber_            
              )            
        END              
    END            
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
    )            
   VALUES (            
    @SMSBody            
    ,Replace(@SMSNumber,'-','')            
    ,GETDATE()            
    ,@SMSStatus            
    ,0            
    ,@SMSCandidateID            
    ,ISNULL((SELECT TOP 1 RequirementID FROM SMSMASTER            
     WHERE IsSMSReceiveOrSend = 1 and CandidateID = @SMSCandidateID            
     ORDER BY SMSID DESC),0)            
    ,@SMSUserID            
    ,ISNULL((SELECT TOP 1 ActionID FROM SMSMASTER            
     WHERE IsSMSReceiveOrSend = 1 and CandidateID = @SMSCandidateID            
     ORDER BY SMSID DESC),0)            
    )            
                
    IF UPPER(@SMSBody) = 'STOP'             
     BEGIN            
      INSERT INTO CandidateFlag            
       (            
         CandidateID,            
         FlagID,            
         Comment            
       )            
     VALUES(@SMSCandidateID,2,'Candidate has Unsubscribe SMS')            
     END            
            
    IF UPPER(@SMSBody) = 'START'             
     BEGIN            
      Delete From CandidateFlag             
      Where CandidateID = @SMSCandidateID             
        AND FlagID = 2                  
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
  END            
            
  SET NOCOUNT OFF            
 END TRY            
            
 BEGIN CATCH            
  EXEC uspErrorHandling            
 END CATCH;            
END

GO

