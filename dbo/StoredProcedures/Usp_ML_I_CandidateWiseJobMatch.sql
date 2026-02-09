
 CREATE PROCEDURE [dbo].[Usp_ML_I_CandidateWiseJobMatch]   
 -- =============================================   
 -- Author: Sandip Patel   
 -- Create date: 07/05/2020   
 -- Description: Save Candidate wise Mached job to table for  notification mail.   
 -- EXEC [dbo].[Usp_ML_I_CandidateWiseJobMatch] @CandidateJobAlertID = 1, @RequirementIDs = '123820',@Score = '25.0000'  
  -- =============================================   
--Cahnge History   
--Sr.No        Name             Date                Reason                      Cahnge   
-- 1)     Sunil Jadhav        09 June 2025         CAB -11581              Replaced JobAlertMAsterID with CandidateJobAlertID  
-- 2)     Sunil Jadhav        31 DEC 2025          Added RequirementSourceID in JobAlertTxn table -- 
 -- =============================================   
 @CandidateJobAlertID INT = 0,    
 @RequirementIDs Varchar(max) = null,   
 @Score VARCHAR(max) = '',   
 @RequirementSourceID Varchar(500) = NULL  
 AS   
      BEGIN   
          BEGIN TRY   
              SET NOCOUNT ON;   
                
      IF OBJECT_ID('tempdb..#ReqIDs') IS NOT NULL   
      BEGIN   
     DROP TABLE #ReqIDs   
      END   
      Create TABLE #ReqIDs (ID INT, RequirementID INT)   
      INSERT INTO #ReqIDs(ID, RequirementID)   
      Select ID, Data from dbo.Split(@RequirementIDs, ',')   
   
      IF OBJECT_ID('tempdb..#Scores') IS NOT NULL   
     BEGIN   
     DROP TABLE #Scores   
     END   
      SELECT ID, DATA INTO #Scores FROM Split(@Score,',');   
   IF OBJECT_ID('tempdb..#Source') IS NOT NULL DROP TABLE #Source;  
        CREATE TABLE #Source (ID INT IDENTITY (1,1), Data VARCHAR(50));
 
        INSERT INTO #Source (Data)
        SELECT 
               value
        FROM STRING_SPLIT(@RequirementSourceID, ',');

	IF EXISTS (SELECT 1 FROM CandidateJobAlert WITH (NOLOCK) WHERE CandidateJobAlertID=@CandidateJobAlertID) 
	BEGIN
        UPDATE [JobAlertTxn]
        SET SCore = Cast(S.Data AS DECIMAL(5,2))    
        FROM #ReqIDs R
        INNER JOIN #Scores S ON R.Id = S.ID
        INNER JOIN #Source SR ON SR.Id = R.ID
        WHERE [JobAlertTxn].CandidateJobAlertID = @CandidateJobAlertID  
          AND [JobAlertTxn].RequirementID = R.RequirementID  
          AND RequirementSourceID = SR.Data;  
       
        INSERT INTO [dbo].[JobAlertTxn]
        (CandidateJobAlertID, RequirementID, SCore, CreatedDate, RequirementSourceID)  
        SELECT @CandidateJobAlertID,
               R.RequirementID,
               Cast(S.Data AS DECIMAL(5,2)),
               Getdate(),
               SR.Data    
        FROM #ReqIDs R
        INNER JOIN #Scores S ON R.Id = S.ID  
        INNER JOIN #Source SR ON SR.Id = R.ID
        WHERE NOT EXISTS (
            SELECT 1
            FROM [JobAlertTxn] JAT WITH(NOLOCK)    
            WHERE JAT.CandidateJobAlertID = @CandidateJobAlertID  
              AND JAT.RequirementID = R.RequirementID  
              AND RequirementSourceID = SR.Data
        );  
     END   
   
   
      EXEC Usp_ML_SendEmail_CandidateWiseJobMatch @CandidateJobAlertID  
   
-- /*        
-- DECLARE @min int = 1, @mx int , @EmailBodyOrg varchar(Max) = ''   
   
-- Select @EmailBodyOrg = ViewContent from ViewMaster Where ViewID = 0   
   
-- Select @mx = Max(srno)  from #CandList   
   
-- While @min <= @mx   
-- BEGIN   
   
   
--     DECLARE @ID INT =0,     
--     @CandidateID INT  = 0,    
--     @EmailBody varchar(Max) = '',    
--     @CandEmail varchar(150) = '',    
--     @EmailToCandidateTxnID INT  = 0,   
--     @CandidateName VARCHAR(150) = '', @FName VARCHAR(50) = '', @ClientName VARCHAR(150) = '',   
--     @Subject varchar(120) = '';    
   
   
--     ---SET @Subject   = REPLACE(@Subject,'#FirstName#',@FName);   
   
   
--     Select @CandidateID = CandidateID,    
--     @CandEmail = Email,   
--     @CandidateName  = CandidateName,   
--     @FName = ISNULL(firstName ,' ')   
--     ----,@ClientName = ISNULL(ClientName, ' ')    
--     from #CandList Where srno = @min   
   
--     Select @EmailBody = @EmailBodyOrg ---REPLACE(REPLACE(@EmailBodyOrg,'#CandidateName#',ISNULL(@FName,'')) , '#ClientName#', @ClientName);   
   
       
   
--     --Select @EmailBody   
--      INSERT INTO [dbo].[EmailToCandidate]   
--       (    
--       [FromEmailID]   
--         ,[EmailTo]   
--         ,[EmailSubject]   
--         ,[EmailBody]   
--         ,[EmailSentDate]   
--         ,[EmailSentTypeID]   
--         ,[RequirementID]   
--         ,[UserID]    
--       )     
--      VALUES    
--       (               
--        440    
--       ,RTRIM(LTRIM(@CandEmail))   
--       ,@Subject   
--       ,RTRIM(LTRIM(@EmailBody))   
--       ,GETDATE()   
--       ,1    
--       ,null    
--       ,30   
--       )    
--       Set  @ID =  IDENT_CURRENT('EmailToCandidate')    
     
--       INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID)     
--          VALUES (@ID,@CandidateID)    
   
--     /*   
--         Insert into EmailToCandidateAttachment (EmailToCandidateID,   
--         AttachmentName,   
--         AttachedDocument,   
--         DocumentExtension,   
--         DocumentType,   
--         CreatedModifiedDate,   
--         CompanyID)   
--         select @ID,   
--         AttachmentName,   
--         AttachedDocument,   
--         DocumentExtension,   
--         DocumentType,   
--         Getdate(),   
--         CompanyID from EmailToCandidateAttachment WITH(NOLOCK) where EmailToCandidateID = 3750224   
--         */   
--         ----------SET @EmailToCandidateTxnID= IDENT_CURRENT('EmailToCandidateTxn')    
       
--         ----------UPDATE [EmailToCandidate] set [EmailBody] = REPLACE([EmailBody], '#EmailToCandidateTxnID#', LTRIM(RTRIM(STR(@EmailToCandidateTxnID))))    
--         ----------where EmailToCandidateID = @ID   
   
--         SET IDENTITY_INSERT Replica_EmailToCandidate ON   
--         INSERT INTO [dbo].[Replica_EmailToCandidate]   
--           (  EmailToCandidateID   
--           ,[FromEmailID]   
--           ,[EmailTo]   
--           ,[EmailSubject]   
--           ,[EmailBody]   
--           ,[EmailSentDate]   
--           ,[EmailSentTypeID]   
--           ,[RequirementID]   
--           ,[UserID]    
--          )   
      
--         SELECT    
--          EmailToCandidateID   
--          ,FromEmailID   
--          ,EmailTo   
--          ,EmailSubject   
--          ,EmailBody   
--          ,EmailSentDate   
--          ,EmailSentTypeID   
--          ,RequirementID   
--          ,UserID   
--         FROM EmailToCandidate WITH(NOLOCK) WHERE EmailToCandidateID=@ID   
--       SET IDENTITY_INSERT Replica_EmailToCandidate OFF   
   
--       SET IDENTITY_INSERT Replica_EmailToCandidateTxn ON   
--       INSERT INTO Replica_EmailToCandidateTxn(EmailToCandidateTxnID,EmailToCandidateID, CandidateID)   
--          SELECT EmailToCandidateTxnID,EmailToCandidateID,CandidateID FROM EmailToCandidateTxn WITH(NOLOCK) WHERE EmailToCandidateID=@ID   
   
--       SET IDENTITY_INSERT Replica_EmailToCandidateTxn OFF   
   
-- /*   
--       SET IDENTITY_INSERT Replica_EmailToCandidateAttachment ON   
--        Insert into Replica_EmailToCandidateAttachment (EmailToCandidateAttachmentID, EmailToCandidateID,   
--         AttachmentName,   
--         AttachedDocument,   
--         DocumentExtension,   
--         DocumentType,   
--         CreatedModifiedDate,   
--         CompanyID)   
--         select EmailToCandidateAttachmentID, EmailToCandidateID,   
--         AttachmentName,   
--         AttachedDocument,   
--         DocumentExtension,   
--         DocumentType,   
--         CreatedModifiedDate,   
--         CompanyID from EmailToCandidateAttachment WITH(NOLOCK) where EmailToCandidateID = @ID   
--       SET IDENTITY_INSERT Replica_EmailToCandidateAttachment OFF   
--       */   
-- SET @min = @min + 1   
   
-- END   
-- */   
        
        
        
         
              SET NOCOUNT OFF;   
          END TRY   
          BEGIN CATCH   
              EXEC dbo.uspErrorHandling;   
          END CATCH;   
      END;

GO

