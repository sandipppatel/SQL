
  CREATE PROCEDURE [dbo].[Beta_usp_IU_EmailToCandidate]    
-- =============================================    
-- Author  : Haresh Kyada    
-- Create date : 27-09-2018    
-- Description : Insert EmailToCandidate generate EMAILTOCANDIDATE    
--  Parameters : Exec [Beta_usp_IU_EmailToCandidate]     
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
    
 CREATE TABLE #TempDataTable(SrNo int NOT NULL,     
 CEmail varchar(250) NOT NULL )    
    
  --Removing flagged candidate emails  
  IF(@EmailTo IS NOT NULL)  
  BEGIN   
  Select @EmailTo = dbo.Beta_udf_RemoveFlaggedEmails(@EmailTo);   
  END   
   
   
 IF @EmailSentTypeID=0    
  BEGIN    
   SET @EmailSentTypeID = NULL    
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
      ,RTRIM(LTRIM(@EmailTo))    
      ,RTRIM(LTRIM(@EmailSubject))    
      ,RTRIM(LTRIM(@EmailBody))    
      ,GETDATE()    
      ,@EmailSentTypeID     
      ,(CASE WHEN @RequirementID=0 THEN NULL ELSE @RequirementID END)    
      ,@UserID    
   ,@CompanyID    
          )     
    
 Set  @ID =  IDENT_CURRENT('EmailToCandidate')     
      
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
        
    --Interview template default attchment    
    IF(@InteviewTemplateAttchmentIDs IS NOT NULL)    
     BEGIN    
      IF(LEN(@InteviewTemplateAttchmentIDs)>0)    
       BEGIN    
        DECLARE @ClientID INT=0    
        SELECT @ClientID=ClientID FROM RequirementMaster WITH(NOLOCK)    
         WHERE RequirementID=@RequirementID AND CompanyID=@CompanyID    
        INSERT INTO [dbo].[EmailToCandidateAttachment](    
          EmailToCandidateID    
         ,AttachmentName    
         ,AttachedDocument    
         ,DocumentExtension    
         ,DocumentType    
         ,CreatedModifiedDate)      
         SELECT @ID    
         ,RTRIM(LTRIM(CGD.FileName))    
         ,CGD.FileDocument    
         ,RTRIM(LTRIM(CGD.FileExtension))    
         ,RTRIM(LTRIM(CGD.FileType))    
         ,GETDATE()    
         FROM  ClientGeneralDocument CGD WITH(NOLOCK)    
         WHERE ClientID=@ClientID AND CompanyID=@CompanyID AND DocumentType=@DocumentType --4 for Interview template documents,     
         AND CGD.ClientGeneralDocumentID IN(select Data from Split(@InteviewTemplateAttchmentIDs,','))    
       END    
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
   --========================================     
       
   ----======Insert into Email To Candidate and Replica Table.--=========    
   IF (@CandidateID<>0 AND @CandidateID IS NOT NULL)    
    BEGIN    
     INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID,CompanyID)      
     VALUES (@ID,@CandidateID,@CompanyID)     
    
     SET @EmailToCandidateTxnID=IDENT_CURRENT('EmailToCandidateTxn')    
     IF (EXISTS(SELECT 1 FROM EmailReceiveFromSvcMaster WITH(NOLOCK) WHERE      
     EmailReceiveFromSvcID=@EmailReceiveFromSvcID AND CompanyID=@CompanyID)    
      AND (@EmailStatusID<>0 AND @EmailStatusID IS NOT NULL))    
     BEGIN    
      INSERT INTO [dbo].[EmailSendReceiveTxn](EmailReceiveFromSvcID    
       ,EmailToCandidateTxnID    
       ,EmailStatusID    
       ,EmailSendRcvTxnDate    
       ,CompanyID    
       )    
      VALUES(@EmailReceiveFromSvcID     
       ,@EmailToCandidateTxnID     
       ,@EmailStatusID     
       ,GETDATE()    
       ,@CompanyID    
       )    
     END    
    END    
   ELSE    
    BEGIN    
    IF(@EmailTo IS NOT NULL)     
        BEGIN     
       INSERT INTO #TempDataTable(SrNo,CEmail )    
       SELECT ID, DATA FROM Split(@EmailTo,';')    
       OPTION(MAXRECURSION 0)    
        END    
    
     -- =-======== CandidateIDs NOT NULL Multiple Entry in EmailtoCandidateTxn =================== ----    
     DECLARE @tblCandidate     
      TABLE (  rowId INT    
        ,CandidateID INT    
         )      
     Declare @cndID INT    
    
     IF @CandidateIDs is null OR @CandidateIDs =''    
     BEGIN    
    
        ;WITH ASD AS(    
        Select ROW_NUMBER() OVER(PARTITION BY M.CandidateID ORDER BY ISNULL(M.ModifiedDate, M.CreatedDate) DESC) as SrNo, M.CandidateID     
        from CandidateMaster M WITH(NOLOCK) inner join #TempDataTable T ON LTRIM(RTRIM(T.CEmail)) = LTRIM(RTRIM(M.Email))    
        )    
        INSERT INTO @tblCandidate(rowId, CandidateID)    
      Select 1,CandidateID from ASD Where SrNo = 1    
      OPTION(MAXRECURSION 0)    
    
     END    
     ELSE     
     BEGIN    
    
     INSERT INTO @tblCandidate    
     SELECT * FROM DelimitedSplit8K(@CandidateIDs, ';') where Item<>0    
     OPTION(MAXRECURSION 0)    
     END    
    
     INSERT INTO EmailToCandidateTxn (EmailToCandidateID,CandidateID)    
     SELECT @ID,CandidateID FROM @tblCandidate    
    
     DROP TABLE #TempDataTable    
    END    
   --========================================     
       
       
   IF(@IsInstantMail=0)    
    BEGIN    
      EXEC Beta_usp_IU_Replica_EmailToCandidate @ID    
    END    
  END    
    
 SELECT  @ID AS EmailToCandidateID    
         
 END TRY           
    BEGIN CATCH    
    EXEC dbo.uspErrorHandling     
  END CATCH;    
END

GO

