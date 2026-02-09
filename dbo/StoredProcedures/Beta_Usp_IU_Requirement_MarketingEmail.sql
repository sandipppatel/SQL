                  
 CREATE PROCEDURE [dbo].[Beta_Usp_IU_Requirement_MarketingEmail]                      
-- =============================================                      
-- Author  : Ravisha Joshi                                
-- Create date : 14-Dec-2025                         
-- Description : Insert EmailToCandidate from Email button on Requirement related pages                     
--  Parameters : Exec [Beta_Usp_IU_Requirement_MarketingEmail]                     
/*                      
    EXEC [dbo].[Beta_usp_IU_EmailToCandidate]                      
     @FromEmailID = 245,                      
     @EmailTo = N'anveshit87@gmail.com; swetarana@rangam.com',                      
     @EmailSubject = N'Fwd:Ready to Submit Notification For RCI-ABT-66476',                      
     @EmailBody = N'<p style=''font-size: 12px; font-family: Arial; color: #000000; border-spacing: 0px;''><br /><br /><br />Regards,<br />Sweta Rana<br/>Rangam Consultants Inc. | Somerset, NJ 08873<br /> Phone:908-704-8843 - Ext: | Fax: 908-253-6550<br /
  
    
      
        
>Email: <a style=''color: #000000;'' href=''mailto:s.p@rangam.com ''>s.p@rangam.com</a><br/>Message Id : 16974<br/></p><hr style=''display: inline-block; width: 98%;'' data-mce-style=''display: inline-block; width: 98%;'' data-mce-tabindex=''-1''><!DOCTYP
  
    
      
        
          
            
              
E html><html><head>',                      
     @EmailSentTypeID = 1,                      
     @CandidateID = 0,                      
     @RequirementID = 46052,                      
     @UserID = 2374,                      
     @EmailReceiveFromSvcID = 1662994,                      
     @EmailStatusID = 2,                      
     @IsInstantMail = 0,                      
     @CompanyID = 1;                      
*/                      
-- =============================================                      
                      
@FromEmailID INT                      
,@EmailTo VARCHAR(MAX)=NULL                      
,@EmailSubject VARCHAR(MAX)=NULL                      
,@EmailBody NVARCHAR(MAX)=NULL                      
,@EmailSentTypeID INT                      
,@CandidateID INT=NULL                      
,@CandidateIDs VARCHAR(max) = NULL                      
,@RequirementID INT                      
,@UserID INT                      
,@CCTo VARCHAR(MAX)=NULL                      
,@BCCTo VARCHAR(MAX)=NULL                      
,@EmailReceiveFromSvcID INT=NULL                      
,@EmailStatusID INT=NULL                      
,@IsInstantMail BIT=0                      
,@CompanyID TINYINT=0                      
,@ATTACH Beta_AttachmentType READONLY                      
,@InteviewTemplateAttchmentIDs VARCHAR(500)=NULL                      
,@DocumentType INT=0                      
AS                      
BEGIN                      
 BEGIN TRY                      
 -- SET NOCOUNT ON added to prevent extra result sets from                      
                       
 SET NOCOUNT ON;                      
 DECLARE @ID INT =0                      
 DECLARE @EmailToCandidateTxnID INT =0                      
 DECLARE @CandidateEmail varchar(250)                      
 DECLARE @RangamCareerSiteUrl VARCHAR(500), @EmailBodyNew NVARCHAR(MAX)=NULL;             
               
  SELECT @RangamCareerSiteUrl = KeyValue                                                      
 FROM AppConfig WITH (NOLOCK)                                                      
 WHERE KeyText = 'SiteURL.CRA.Rangam';                
              
 CREATE TABLE #TempDataTable(SrNo int NOT NULL,                       
 CEmail varchar(250) NOT NULL )                      
                      
  --Removing flagged candidate emails                    
  IF(@EmailTo IS NOT NULL)                    
  BEGIN                     
 Select @EmailTo = dbo.Beta_udf_RemoveFlaggedEmails(@EmailTo);                     
  END                     
     DECLARE @SrNo INT, @CEmail VARCHAR(500)              
 IF(@EmailTo IS NOT NULL)    
 BEGIN                       
  INSERT INTO #TempDataTable(SrNo,CEmail )                      
  SELECT ID, DATA FROM Split(@EmailTo,';')                      
OPTION(MAXRECURSION 0)                      
 END                
               
 IF @EmailSentTypeID=0                      
 BEGIN                      
  SET @EmailSentTypeID = NULL                      
 END                
               
 WHILE EXISTS (SELECT 1 FROM #TempDataTable)              
 BEGIN              
   SELECT TOP 1               
           @SrNo = SrNo,              
           @CEmail = CEmail              
  FROM #TempDataTable              
  ORDER BY SrNo              
   select @CandidateID =  CandidateID from CandidateMaster WITH(NOLOCK) where email = @CEmail               
   IF (@CandidateID IS NULL OR @CandidateID = 0)              
   BEGIN              
 SET @EmailBodyNew = @EmailBody;          
   -- Remove TrackLinkClick wrapper (pattern-based)              
   WHILE CHARINDEX(@RangamCareerSiteUrl + 'Home/TrackLinkClick?', @EmailBodyNew) > 0              
   BEGIN              
    DECLARE @Start INT;              
    DECLARE @End   INT;              
              
    SET @Start = CHARINDEX(              
     @RangamCareerSiteUrl + 'Home/TrackLinkClick?',              
     @EmailBodyNew              
    );              
              
    SET @End = CHARINDEX(              
     'redirectUrl=',              
     @EmailBodyNew,              
     @Start              
    );              
              
    IF @Start > 0 AND @End > @Start              
    BEGIN              
     SET @EmailBodyNew = STUFF(              
      @EmailBodyNew,              
      @Start,              
      (@End + LEN('redirectUrl=')) - @Start,              
      ''              
     );              
    END              
              
              
   END              
              
   -- Remove URL encoding for https://              
   SET @EmailBodyNew = REPLACE(@EmailBodyNew, 'https%3a%2f%2f', 'https://');              
   SET @EmailBodyNew = REPLACE(@EmailBodyNew, '%2f', '/');              
              
              
   -- Remove CandidateID token if present              
   SET @EmailBodyNew = REPLACE(@EmailBodyNew, 'cID=#CandidateID#', '');              
   SET @EmailBodyNew = REPLACE(@EmailBodyNew, ' #CandidateName#', '');              
            
   IF (CHARINDEX('#ScheduleUrl#', @EmailBodyNew) > 0)              
   BEGIN              
    SET @EmailBodyNew = REPLACE(@EmailBodyNew, '#ScheduleUrl#', '!#');              
   END          
             
 INSERT INTO [dbo].[EmailToCandidate](                       
      FromEmailID                      
  ,EmailTo                      
  ,EmailSubject                      
  ,EmailBody                      
  ,EmailSentDate                      
  ,EmailSentTypeID                      
  ,RequirementID                      
  ,UserID                      
  ,CompanyID                      
     )                        
   VALUES                       
     (@FromEmailID                       
    ,RTRIM(LTRIM(@CEmail))                      
    ,RTRIM(LTRIM(@EmailSubject))                      
    ,RTRIM(LTRIM(@EmailBodyNew))                      
    ,GETDATE()                      
    ,@EmailSentTypeID                       
    ,(CASE WHEN @RequirementID=0 THEN NULL ELSE @RequirementID END)                      
    ,@UserID                      
    ,@CompanyID                      
     )         
          
   Set  @ID =  IDENT_CURRENT('EmailToCandidate')           
   END             
   ELSE          
   BEGIN          
        
 INSERT INTO [dbo].[EmailToCandidate](                       
      FromEmailID                      
  ,EmailTo                      
  ,EmailSubject                      
  ,EmailBody                      
  ,EmailSentDate                      
  ,EmailSentTypeID                      
  ,RequirementID                      
  ,UserID                      
  ,CompanyID                      
     )                        
   VALUES          
     (@FromEmailID                       
    ,RTRIM(LTRIM(@CEmail))                      
    ,RTRIM(LTRIM(@EmailSubject))                      
    ,RTRIM(LTRIM(@EmailBody))                      
    ,GETDATE()                      
    ,@EmailSentTypeID                       
    ,(CASE WHEN @RequirementID=0 THEN NULL ELSE @RequirementID END)                      
    ,@UserID                      
    ,@CompanyID                      
     )                       
   Set  @ID =  IDENT_CURRENT('EmailToCandidate')           
     INSERT INTO EmailToCandidateTxn (EmailToCandidateID,CandidateID)                      
    SELECT @ID,@CandidateID           
   END                   
                     
                        
  IF (@ID<>0 or @ID IS NOT NULL)                      
   BEGIN                       
   --========CCTO insert========--                         
   IF(@CCTo IS NOT NULL AND @CCTo<>'')                      
    BEGIN                      
  Select @CCTo = dbo.Beta_udf_RemoveFlaggedEmails(@CCTo);                     
                    
     INSERT INTO [dbo].[EmailToCandidateCC](EmailToCandidateID,CCTo,CompanyID)                      
     VALUES(@ID,RTRIM(LTRIM(@CCTo)),@CompanyID)                      
    END                      
   --========================================                      
                      
   --========BCCTO Insert========--                      
   IF(@BCCTo IS NOT NULL AND @BCCTo<>'')                      
    BEGIN                      
     INSERT INTO [dbo].[EmailToCandidateBCC](EmailToCandidateID,BCCTo,CompanyID)                        
     VALUES(@ID,RTRIM(LTRIM(@BCCTo)),@CompanyID)                      
    END                         
                         
   --========================================                      
                      
   --========Attachemnt Insert========--                      
   IF((SELECT COUNT(0) FROM  @ATTACH) >0)                      
    BEGIN                      
     INSERT INTO [dbo].[EmailToCandidateAttachment](                      
       EmailToCandidateID                      
      ,AttachmentName                      
      ,AttachedDocument                      
      ,DocumentExtension                      
      ,DocumentType                      
      ,CreatedModifiedDate)                        
       SELECT @ID                      
       ,RTRIM(LTRIM(A.AttachmentName))                      
       ,A.AttachedDocument                      
       ,RTRIM(LTRIM(A.DocumentExtension))                      
       ,RTRIM(LTRIM(A.DocumentType))                      
       ,GETDATE()                      
      FROM  @ATTACH A;                      
    END                        
                     
      IF @EmailReceiveFromSvcID <> 0 AND @EmailStatusID = 2 and @ID <> 0 --forward                      
       BEGIN                      
        INSERT INTO [dbo].[EmailToCandidateAttachment]                      
         (EmailToCandidateID,                      
         AttachmentName,                      
         AttachedDocument,                      
         DocumentExtension,                      
         DocumentType,                      
         CreatedModifiedDate)                      
        SELECT @ID,                      
        RTRIM(LTRIM(AttachmentName)),                      
        AttachedDocument,                      
        RTRIM(LTRIM(DocumentExtension)),                      
        RTRIM(LTRIM(DocumentType)),                      
        getdate()                      
        FROM EmailReceiveFromSvcAttachment WHERE EmailReceiveFromSvcID=@EmailReceiveFromSvcID                        
       END                        
                   
   IF(@IsInstantMail=0)                      
    BEGIN                      
      EXEC Beta_usp_IU_Replica_EmailToCandidate @ID                      
    END                      
  END                    
                
 SET @CandidateID = NULL;         
              
  DELETE FROM #TempDataTable              
  WHERE SrNo = @SrNo              
    END                
  DROP TABLE #TempDataTable                
 SELECT  @ID AS EmailToCandidateID                      
                           
 END TRY                             
    BEGIN CATCH                      
    EXEC dbo.uspErrorHandling                       
  END CATCH;                      
END

GO

