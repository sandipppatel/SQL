      
CREATE PROCEDURE  [dbo].[usp_Service_InsertEmailReceiveFromSvc_New]          
-- =============================================          
-- Author: Haresh Kyada          
-- Create date: 28-12-2015          
-- Description: Insert EmailReceiveFromSvc Related table data          
-- Parameters: Exec [usp_Service_InsertEmailReceiveFromSvc_New]           
          
--Update By : Haresh Kyada          
--Date  : 03/21/2022          
--DESC  : added onboarding communication set flag           
        
--Update By : Haresh Kyada          
--Date  : 02/12/2025          
--DESC  : added compnayID condition based on email receive     
    
--Update By : Drashti Patel          
--Date  : 05/27/2025          
--DESC  :  to store data according to Persnal email - 61 folder ID     
-- =============================================          
 -- Add the parameters for the stored procedure here            
    @EmailTo VARCHAR(max)          
   ,@EmailFrom VARCHAR(255)          
   ,@EmailSubject VARCHAR(500)          
   ,@EmailBody NVARCHAR(max)          
   ,@BodyType BIT = 1          
   ,@EmailReceiveDate DATETIME = NULL          
   ,@EmailFolderName VARCHAR(500)           
   ,@CCTo NVARCHAR(MAX) = NULL          
   ,@BCCTo NVARCHAR(MAX) = NULL          
   ,@RequirementCode VARCHAR(100) = NULL                  
   ,@EmailToCandidateTxnID INT = 0          
   ,@RequirementID INT = 0           
   ,@ATTACH EmailToCandidateAttachmentType READONLY       
   ,@CompanyID INT=0      
AS          
BEGIN          
 BEGIN TRY          
 -- SET NOCOUNT ON added to prevent extra result sets from            
  SET NOCOUNT ON;          
  DECLARE @emailFolderID INT=0          
    ,@FromEmailID INT = NULL          
    ,@EmailReceiveFromSvcID INT = 0          
    ,@ProcessFlag BIT = 0              
    ,@CandidateID INT = 0          
    ,@VendorID INT = 0          
    ,@ProFileCreationFlag INT = 0          
    ,@portalID int=NULL          
    --,@CompanyID TINYINT = 1           
    ,@ClientJobCode VARCHAR(100) =NULL          
          
         
 -- Check if @EmailTo contains 'SourceAbled'        
 IF CHARINDEX('SourceAbled', @EmailTo) > 0  AND @CompanyID=0      
  BEGIN        
   SELECT @CompanyId=KeyValue from Appconfig WITH(NOLOCK)          
   where keytext='RCI.Company.SourceAbled'        
         
  END        
 ELSE  IF(@CompanyID=0)      
  BEGIN        
   SELECT @CompanyId=KeyValue from Appconfig WITH(NOLOCK) where keytext='RCI.ParentCompany'        
  END        
        
      
        
            
    SELECT @portalID=CASE WHEN  @EmailFrom='noreply@glassdoor.com' THEN 20          
    WHEN @EmailFrom='routeresume@dice.com' THEN 3           
    WHEN @EmailTo='s.p@rangam.com' AND           
        Lower(@EmailSubject)='candidate profile from google' THEN 9           
    WHEN @EmailTo='s.p@rangam.com' AND            
        Lower(@EmailSubject)= 'candidate profile from ziprecruiter' THEN 7           
    WHEN @EmailFrom='support@ziprecruiter.com' THEN 7          
    WHEN @EmailTo='s.p@rangam.com' AND            
        Lower(@EmailSubject)= 'candidate profile from RangamChatBot' THEN 27           
    WHEN @EmailFrom='CBSearchSupport@sites.careerbuilder.com' THEN 2 -- Added by Sweta          
    WHEN @EmailTo='s.p@rangam.com' and Lower(@EmailSubject)='Profile from Handshake-Rutgers Career Fair' THEN 35 -- Added Sweta & Deepali  -- 29 Nov 2022 -- Change done for the profiles from Karl          
    WHEN Lower(@EmailBody) like '%jobs-listings@linkedin.com%' THEN 13-- Added Shailesh Desai  -- 21 JAN 2025      
 WHEN @EmailFrom='no-reply@recruiters.reed.co.uk' THEN 69 -- Added By Shailesh Desai  -- 18 FEB 2025      
   END          
          
          
  SELECT @FromEmailID = FromEmailID           
  FROM FromEmailMaster WITH(NOLOCK)          
  WHERE LOWER(Email) = LOWER(@EmailTo) and IsActive=1            
          
  SELECT @emailFolderID = EmailFolderID          
  FROM EmailReceiveFromSvcFolderFilter WITH(NOLOCK)          
  WHERE @EmailFrom like '%'+FolderFilterText+'%'          
   OR @EmailSubject like '%'+FolderFilterText+'%'          
   OR @EmailFolderName like '%'+FolderFilterText+'%'            
          
      IF @EmailSubject IS NOT NULL          
    BEGIN          
    SET @ClientJobCode = SubString(@EmailSubject,Charindex('MSIJP',@EmailSubject,0),13)          
    END          
              
  IF @RequirementID IS NULL OR @RequirementID=0          
     BEGIN          
    SELECT Top 1 @RequirementID = RequirementID           
     FROM RequirementMaster WITH(NOLOCK)          
      WHERE UPPER(RequirementCode) = UPPER(@RequirementCode)          
     END          
          
          
  IF PATINDEX('%CANDIDATE REPRESENTATION AGREEMENT FORM%',@EmailSubject) >= 1 OR PATINDEX('%Pfizer RTR%',@EmailSubject) >= 1  OR PATINDEX('%'+@ClientJobCode+'%',@EmailSubject) >= 1             
    BEGIN          
          
     IF ((@RequirementID = 0 OR @RequirementID IS NULL) AND (@RequirementCode IS NULL OR LTRIM(@RequirementCode)  = '') AND PATINDEX('%Pfizer RTR%',@EmailSubject) >= 1)          
     BEGIN          
        SELECT TOP 1 @RequirementID = RequirementMaster.REQUIREMENTID, @RequirementCode = RequirementMaster.RequirementCode           
         FROM dbo.RequirementMaster  WITH(NOLOCK)          
        WHERE RequirementMaster.ClientID = 106 AND RequirementMaster.ClientJobCode IS NOT NULL AND CHARINDEX(RequirementMaster.ClientJobCode, @EmailSubject) >= 1          
     END          
    ELSE  IF ((@RequirementID = 0 OR @RequirementID IS NULL) AND (@RequirementCode IS NULL OR LTRIM(@RequirementCode)  = '') AND PATINDEX('%'+@ClientJobCode+'%',@EmailSubject) >= 1)             
     BEGIN          
         SELECT TOP 1 @RequirementID = RequirementMaster.REQUIREMENTID, @RequirementCode = RequirementMaster.RequirementCode           
         FROM dbo.RequirementMaster  WITH(NOLOCK)          
        WHERE RequirementMaster.ClientID = 217 AND RequirementMaster.ClientJobCode IS NOT NULL AND CHARINDEX(RequirementMaster.ClientJobCode, @EmailSubject) >= 1          
     END          
          
    IF @EmailFrom = 'staffing@sourcepros.com' OR @EmailFrom = 'staffing@rangam.com' OR @EmailFrom = 'UAT.rangamgroup@rangam.com'          
    BEGIN          
        IF (@CCTo IS NOT NULL and @CCTo!='')          
        BEGIN          
        SET @EmailFrom = @CCTo          
        END          
    END           
    END          
             
             
          
  IF @RequirementID IS NULL OR @RequirementID=0          
   BEGIN          
    SET @emailFolderID = 48 --Miscellaneous          
   END          
    ELSE           
    BEGIN          
    Select @CompanyID= CompanyID from RequirementMaster WITH(NOLOCK) Where RequirementID = @RequirementID           
    END          
               
  IF CHARINDEX('Undeliverable',@EmailSubject) > 0          
   OR 'MAILER-DAEMON@monster.com' = @EmailFrom          
   BEGIN          
    SET @emailFolderID = 21          
   END          
  IF LTRIM(RTRIM(@EmailFrom)) = 'MicrosoftExchange329e71ec88ae4615bbc36ab6ce41109e@rangam.com'          
   BEGIN          
    SET @emailFolderID = 21          
   END          
  IF Patindex('%rangamcares@rangam.com%',@EmailTo) >=  1          
   BEGIN          
    SET @emailFolderID = 52          
   END          
          
  IF @emailFolderID IS NULL OR @emailFolderID = 0          
   BEGIN          
    SET @emailFolderID = 48 --Miscellaneous          
   END    
       
  --Look for personal email, if email From is same as UserName from UserMaster and IsEmailSync flag is on then it should map to personal email folder    
  IF(@FromEmailID IS NOT NULL AND @FromEmailID > 0)    
  BEGIN    
  DECLARE @PersonalEmailFolderID INT = 0;    
  SELECT @PersonalEmailFolderID=KeyValue FROM AppConfig WHERE KeyText='PersonalEmailFolderID';    
      
  DECLARE @IsPersonalEmail BIT = 0;    
  SELECT @IsPersonalEmail = 1 FROM FromEmailMaster WITH (NOLOCK) WHERE FromEmailID = @FromEmailID AND IsPersonalEmail = 1    
  IF(@IsPersonalEmail = 1)    
  BEGIN     
   SET @emailFolderID = @PersonalEmailFolderID --Personal Emails    
  END;    
  END --End DD    
                 
   IF ((@FromEmailID IS NOT NULL AND @FromEmailID > 0) AND @emailFolderID=48)          
   BEGIN          
    SET @emailFolderID = 43 --Inbox          
   END          
  IF Patindex('%hetalcovid@rangam.com%',@EmailTo) >=  1          
   BEGIN          
    SET @emailFolderID = 53          
   END          
  IF Patindex('%2021 Health Benefits Open Enrollment Notice%',@EmailSubject) > 0          
   BEGIN          
    SET @emailFolderID = 55          
   END          
          
  --client wise varibale set for onboarding communication           
  IF EXISTS( SELECT 1 FROM ClientFromEmailTxn CT WITH(NOLOCK)           
    INNER JOIN FromEmailMaster FM WITH(NOLOCK)          
     ON CT.FromEmailID=FM.FromEmailID          
     WHERE LOWER(Email)=LOWER(@EmailTo))            
   BEGIN          
    SET @emailFolderID = 61          
    SELECT @FromEmailID = FM.FromEmailID           
    FROM FromEmailMaster FM WITH(NOLOCK)          
    INNER JOIN ClientFromEmailTxn CFT WITH(NOLOCK)          
     ON CFT.FromEmailID=FM.FromEmailID          
    WHERE LOWER(Email) = LOWER(@EmailTo)          
   END          
  --end of client wise varibale set          
          
  INSERT INTO EmailReceiveFromSvcMaster           
  (           
  EmailTo,           
  EmailFrom,          
  EmailSubject,          
  EmailBody,          
  BodyType,          
  EmailActualDate,          
  EmailReceiveDate,                
  EmailFolderID,          
  FromEmailID,          
  CompanyID          
  )          
  VALUES            
  (          
  @EmailTo,          
  @EmailFrom,          
  @EmailSubject,          
  @EmailBody,          
  @BodyType,          
  GETDATE(),          
  CONVERT(DATETIME, @EmailReceiveDate, 101),                
  @emailFolderID,          
  @FromEmailID,          
  @CompanyID          
  )          
  SET @EmailReceiveFromSvcID = IDENT_CURRENT('EmailReceiveFromSvcMaster')          
          
  IF(@EmailReceiveFromSvcID<>0)          
   BEGIN               
    --CC          
    IF(@CCTo IS NOT NULL and @CCTo!='')          
     BEGIN          
      INSERT INTO [dbo].[EmailReceiveFromSvcCC]          
      (           
      [EmailReceiveFromSvcID]          
      ,[CCTo]          
      ,CompanyID          
      )            
      VALUES           
        (                      
      @EmailReceiveFromSvcID           
      ,@CCTo          
      ,@CompanyID          
        )               
 END          
             
    --BCC          
    IF(@BCCTo IS NOT NULL and @BCCTo!='')          
     BEGIN          
      INSERT INTO [dbo].[EmailReceiveFromSvcBCC]          
      (           
      [EmailReceiveFromSvcID]          
      ,[BCCTo]          
      ,CompanyID          
      )            
      VALUES           
      (                      
      @EmailReceiveFromSvcID           
      ,@BCCTo          
      ,@CompanyID          
      )           
     END          
             
    --ProcessFlag          
    --Process flag - relates to reply(Re: or RE:) of candidate. Whether candidate has replied or not.          
                --If replied save record in process flag table.          
    IF(@EmailSubject IS NOT NULL and @EmailSubject!='')          
     BEGIN          
      IF(Upper(@EmailSubject) like '%RE:%')          
       BEGIN          
        SET @ProcessFlag=1          
       END          
          
      IF(@ProcessFlag<>0)          
       BEGIN          
        INSERT INTO [dbo].[EmailReceiveFromSvcProcessFlag]          
        (           
        [EmailReceiveFromSvcID]          
        ,[ProcessFlag]          
        ,CompanyID          
        )            
        VALUES           
        (                      
        @EmailReceiveFromSvcID           
        ,@ProcessFlag          
        ,@CompanyID          
        )           
       END             
     END          
             
    --Requirement          
          
    IF @RequirementID IS NOT NULL AND @RequirementID <> 0          
     BEGIN          
      INSERT INTO [dbo].[EmailReceiveFromSvcRequirement]          
       (           
        [EmailReceiveFromSvcID]          
        ,[RequirementID]          
        ,CompanyID          
       )            
      VALUES           
       (                      
        @EmailReceiveFromSvcID           
        ,@RequirementID          
        ,@CompanyID          
       )           
     END          
              
    --Candidate and Vendor           
    IF(@EmailFrom IS NOT NULL and @EmailFrom!='')          
     BEGIN              
      SELECT Top 1 @CandidateID = CandidateID           
      FROM CandidateMaster WITH(NOLOCK)          
      WHERE lower(Email) = lower(@EmailFrom)           
 and Email not in ('staffing@rangam.com', 'spstaffing@rangam.com','staffing@sourcepros.com','UAT.rangamgroup@rangam.com')             
      and lower(@EmailFrom) Not Like '%@rangam.com%'  -- Added By Shailesh Desai for Candidate With Rangam email Address not Set for Candidate.          
      --Candidate          
      IF(@CandidateID<>0)          
       BEGIN          
        INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]          
        (           
        [EmailReceiveFromSvcID]          
        ,[CandidateID]          
        ,CompanyID          
        )            
        VALUES           
        (                      
        @EmailReceiveFromSvcID           
        ,@CandidateID          
        ,@CompanyID          
        )           
          
        UPDATE CandidateMaster SET VerifiedByEmail = 1 where CandidateID = @CandidateID           
          
       END          
      ELSE          
       BEGIN              
        SELECT Top 1 @VendorID = VendorID           
        FROM VendorMaster          
        WHERE lower(Email) = lower(@EmailFrom)           
        --Vendor          
        IF(@VendorID<>0)          
         BEGIN          
          INSERT INTO [dbo].[EmailReceiveFromSvcVendor]          
          (           
          [EmailReceiveFromSvcID]          
          ,[VendorID]          
          ,CompanyID          
          )            
          VALUES           
          (                      
           @EmailReceiveFromSvcID           
          ,@VendorID          
          ,@CompanyID          
          )           
         END          
       END           
     END            
             
    --EmailSendReceiveTxn always status=Re:          
    IF ( NOT EXISTS (Select 1 from EmailToCandidateTxn WITH(NOLOCK) WHERE EmailToCandidateTxnID = @EmailToCandidateTxnID) )           
    BEGIN          
      SET @EmailToCandidateTxnID = null          
    END          
          
          
    IF (@EmailToCandidateTxnID > 0 OR @EmailToCandidateTxnID is null)           
     BEGIN          
      INSERT INTO [dbo].[EmailSendReceiveTxn]          
      (           
       [EmailReceiveFromSvcID]          
      ,[EmailToCandidateTxnID]          
      ,[EmailStatusID]          
      ,[EmailSendRcvTxnDate]          
      ,CompanyID          
      )            
      VALUES           
      (                      
       @EmailReceiveFromSvcID           
      ,@EmailToCandidateTxnID          
      ,1          
      ,GETDATE()          
      ,@CompanyID          
      )           
     END          
          
    --Ack flag will be false while receiving email from service          
                --Update Ack flag as true when user will read email from SourcePros Email Inbox.          
    INSERT INTO EmailReceiveFromSvcACKFlag          
    (          
  EmailReceiveFromSvcID,          
     AcknowledgeFlag,          
     CompanyID          
    )          
    VALUES          
    (          
     @EmailReceiveFromSvcID,          
     0,          
     @CompanyID          
    )          
          
    --ProfileCreation          
    --if EmailFrom contains @EmailFromTab(Field:email)           
    --and EmailBody contains @EmailFromTab(Field:bodytag)           
    --(Enter data in profile creation)          
    IF(@EmailFrom IS NOT NULL and @EmailFrom!='')          
     BEGIN          
      DECLARE @EmailFromTab table          
      (          
      email  varchar(100),          
      bodytag varchar(100)          
      )          
      INSERT INTO @EmailFromTab             
      VALUES          
       ('hotjobs-admin@yahoo-inc.com','Forwarded Resume')          
       ,('staffing@rangam.com','jobcircle.com')          
       ,('route@monster.com',null)          
       --,('routeresume@dice.com',null)          
       ,('ForwardResume@Site.Careerbuilder.com',null)          
       ,('ForwardResume@Site.Careerbuilder.co.in',null)          
       ,('CBSearchSupport@sites.careerbuilder.com',null)--added by sweta CBSearchSupport@sites.careerbuilder.com 10 oct 2022          
        ,('UAT.rangamgroup@rangam.com',null)  
                 
          
      SELECT @ProFileCreationFlag = count(0)           
      FROM @EmailFromTab           
      WHERE @EmailFrom IN (email)           
       AND (bodytag IS NULL OR (bodytag IS NOT NULL       
            AND @EmailBody like '%'+bodytag+'%')          
       )          
          
      IF(@ProFileCreationFlag>0          
      AND NOT EXISTS (SELECT 1 FROM @ATTACH) -- Added By Sweta           
      )          
       BEGIN          
        INSERT INTO [dbo].[ProfileCreationFromEmailRcvSvr]          
        (           
        [EmailReceiveFromSvcID],          
        [IsProfileCreated],          
        CompanyID          
        )            
        VALUES           
        (                      
        @EmailReceiveFromSvcID ,          
        0,          
        @CompanyID          
        )           
       END          
       --added by sweta CBSearchSupport@sites.careerbuilder.com 10 oct 2022          
      ELSE IF(@EmailFrom='noreply@glassdoor.com' OR @EmailFrom='routeresume@dice.com' OR  @EmailFrom = 'support@ziprecruiter.com' OR          
      @EmailFrom='CBSearchSupport@sites.careerbuilder.com' OR @EmailFrom='route@monster.com' OR @EmailFrom = 'ForwardResume@Site.Careerbuilder.com' OR -- added By sweta email from route@monster.com has attachment now          
      @EmailFrom = 'no-reply@recruiters.reed.co.uk' OR -- Added By Shailesh Desai For Read Reed Portal Email ON 18 FEB 2025      
      (@EmailTo='s.p@rangam.com' AND Lower(@EmailSubject)='candidate profile from google')          
      OR  (@EmailTo='s.p@rangam.com' AND Lower(@EmailSubject)= 'candidate profile from ziprecruiter')          
      OR  (@EmailTo='s.p@rangam.com' AND Lower(@EmailSubject)= 'candidate profile from RangamChatBot')          
      OR ( @EmailTo='s.p@rangam.com' and Lower(@EmailSubject)='Profile from Handshake-Rutgers Career Fair' ) -- Added Sweta & Deepali  -- 29 Nov 2022 -- Change done for the profiles from Karl          
   OR ( @EmailTo='staffing@rangam.com' and Lower(@EmailBody) like '%jobs-listings@linkedin.com%')      
      OR (@EmailTo='UAT.rangamgroup@Rangam.com' and Lower(@EmailSubject) like '%test%')     
      OR (@EmailTo='staffing@rangam.com' and @EmailFrom like '%@indeedemail.com'and Lower(@EmailBody) like '%By replying or using anindeedemail.com address%' and @EmailSubject like '% New application for%')  --Added by Drashti on 25th Feb 2025 to pass data for Indeed to Profile Creation      
     ) AND  EXISTS(Select 1 from @ATTACH)          
       BEGIN          
        INSERT INTO ProfileCreationFromAttachmentEmailRcvSvr          
         (EmailReceiveFromSvcID,IsProfileCreated,PortalNameID, CompanyID)          
         SELECT @EmailReceiveFromSvcID,0,@portalID, @CompanyID          
                  
       END         
          
      --====== Kenexa test result email mapping with candidate ==========--          
               
      ELSE IF(@EmailFrom='Proveitresults@Kenexa.com')          
       BEGIN          
        --Extarct Phone          
        DECLARE @Pattern varchar(250)          
        SET @Pattern = '\b[0-9]{10}'           
                  
        DECLARE @Table TABLE (ranks int,phone varchar(50))          
                  
        INSERT INTO @Table                  SELECT RANK() OVER (ORDER BY [index]) AS Ranks,            
        value FROM           
         dbo.Regexpmatches(isnull(@EmailBody,''), @Pattern)          
               
        --Email Extract          
        DECLARE @CandidateEmail VARCHAR(255)          
        DECLARE @EmailBodyExtract NVARCHAR(MAX)           
        SELECT @EmailBodyExtract=dbo.udf_StripHTML(@EmailBody)            
        IF(CHARINDEX('@', @EmailBodyExtract))>0          
         BEGIN          
          SELECT @CandidateEmail= STUFF(SUBSTRING(@EmailBodyExtract,1,CHARINDEX(' ',@EmailBodyExtract,CHARINDEX('@', @EmailBodyExtract))-1),1,           
          CHARINDEX('@', @EmailBodyExtract) - CHARINDEX(' ',          
          REVERSE(SUBSTRING(@EmailBodyExtract,1,CHARINDEX('@', @EmailBodyExtract)-1))),'')          
          
          IF(@CandidateEmail IS NOT NULL and @CandidateEmail!='')          
           BEGIN          
            SELECT @CandidateID=CandidateID from CandidateMaster WITH(NOLOCK)          
            WHERE Email=@CandidateEmail                      
            IF(@CandidateID>0 AND           
             NOT EXISTS(SELECT 1 FROM EmailReceiveFromSvcCandidate WITH(NOLOCK)          
          WHERE [EmailReceiveFromSvcID]=@EmailReceiveFromSvcID AND CandidateID=@CandidateID           
             ))          
             BEGIN           
              INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]          
                 (           
                 [EmailReceiveFromSvcID]          
                 ,[CandidateID]          
                 ,[IsTestResultEmail]          
                 ,CompanyID          
                 )            
                VALUES           
                 (                      
                 @EmailReceiveFromSvcID           
                 ,@CandidateID          
                 ,0          
                 ,@CompanyID          
                 )          
              INSERT INTO CandidateTestResult(TestResult,Rating,Comment,CandidateID,CompanyID)          
              VALUES(@EmailBody,NULL,NULL,@CandidateID,@CompanyID)           
             END          
           END          
         END          
        ELSE          
         BEGIN          
          IF (SELECT COUNT(0) FROM  @Table)>0          
           BEGIN          
            DECLARE @Mobile VARCHAR(20)          
            DECLARE @Home VARCHAR(20)          
          
            SELECT @Mobile=phone FROM @Table WHERE ranks=2          
            IF (@Mobile IS NOT NULL AND @Mobile!='')          
             BEGIN          
              SELECT  @CandidateID =candidateID FROM CandidateMaster WITH(NOLOCK)          
               WHERE Mobile=@Mobile          
              IF(@CandidateID>0 AND           
               NOT EXISTS(SELECT 1 FROM EmailReceiveFromSvcCandidate WITH(NOLOCK)          
                WHERE [EmailReceiveFromSvcID]=@EmailReceiveFromSvcID AND CandidateID=@CandidateID           
               ))          
               BEGIN           
                INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]          
                 (           
                 [EmailReceiveFromSvcID]          
                 ,[CandidateID]          
                 ,[IsTestResultEmail]          
                 ,CompanyID          
                 )            
                VALUES           
                 (                      
                 @EmailReceiveFromSvcID           
                 ,@CandidateID          
                 ,0          
                 ,@CompanyID          
                 )           
                --INSERT INTO CandidateTestResult(TestResult,Rating,Comment,CandidateID)          
                --VALUES(@EmailBody,NULL,NULL,@CandidateID)          
               END          
             END          
           END          
         END          
          
       END          
          
          
    --====== End of Kenexa Test result mapping          
     END          
    --Remove below 2 tables from database. We are not using.          
    --EmailReceiveFromSvcTextBody          
    --EmailReceiveFromSvcTitle          
          
    IF PATINDEX('%2021 Health Benefits Open Enrollment Notice%',@EmailSubject) >= 1          
        BEGIN          
        IF EXISTS (Select 1 from @ATTACH)          
        BEGIN          
          
        select  @CandidateID = LEFT(AttachmentName,CHARINDEX('.',AttachmentName)-1)  from @ATTACH          
        Where Exists(select 1 from vw_HiredCandidateList cm WITH(NOLOCK)           
            Where Convert(varchar, CM.CandidateID ) =  Convert(varchar, LEFT(AttachmentName,CHARINDEX('.',AttachmentName)-1)))          
              
          
        IF(@CandidateID <> 0)          
           BEGIN          
            INSERT INTO [dbo].[EmailReceiveFromSvcCandidate]          
            (           
            [EmailReceiveFromSvcID]          
            ,[CandidateID]          
            ,CompanyID          
            )            
            VALUES           
            (                      
            @EmailReceiveFromSvcID           
            ,@CandidateID          
            ,@CompanyID          
            )           
        END          
          
        END          
        END             
          
    INSERT INTO [dbo].[EmailReceiveFromSvcAttachment]          
     (           
     [EmailReceiveFromSvcID]          
     ,[AttachmentName]       
     ,[AttachedDocument]          
     ,[DocumentExtension]          
     ,[DocumentType]          
     ,[CreatedModifiedDate]          
     ,CompanyID          
     )            
     SELECT @EmailReceiveFromSvcID          
     ,RTRIM(LTRIM(A.AttachmentName))          
     ,A.AttachedDocument          
     ,RTRIM(LTRIM(A.DocumentExtension))          
     ,RTRIM(LTRIM(A.DocumentType))          
     ,GETDATE()          
     ,@CompanyID          
    FROM  @ATTACH A;          
               
                
  END          
  SELECT @EmailReceiveFromSvcID           
 END TRY                 
    BEGIN CATCH          
    EXEC dbo.uspErrorHandling           
  END CATCH;          
END

GO

