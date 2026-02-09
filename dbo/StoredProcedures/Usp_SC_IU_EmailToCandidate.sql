      
CREATE PROCEDURE [dbo].[Usp_SC_IU_EmailToCandidate]      
-- =============================================      
-- Author  : Haresh Kyada      
-- Create date : 06/21/2022      
-- Description : Insert EmailToCandidate generate EMAILTOCANDIDATE      
-- Parameters : Exec [usp_IU_EmailToCandidate]       
-- Change History       
-- No  Date  Author   Desc      
-- 1  06/03/2024 Haresh Kyada add record check exists conditions    
-- 2  07/08/2025 Vaibhavi Raval	- if FromEmailID is null set to default 1
-- =============================================      
@FromEmailID           INT,      
@EmailTo               VARCHAR(MAX)                   = NULL,      
@EmailSubject          VARCHAR(MAX)                   = NULL,      
@EmailBody             VARCHAR(MAX)                   = NULL,      
@EmailSentTypeID       INT,      
@CandidateID           INT                            = NULL,      
@RequirementID         INT,      
@UserID                INT,      
@CCTo                  VARCHAR(MAX)                   = NULL,      
@BCCTo                 VARCHAR(MAX)                   = NULL,      
@EmailReceiveFromSvcID INT                            = NULL,      
@EmailStatusID         INT                            = NULL,      
@IsInstantMail         BIT                            = 0,      
@CompanyID             INT                            = 1,      
@UserTypeID            TINYINT                        = 2,      
@IsSecureEmail         BIT                            = 0,      
@SecureEmailValidity   INT                            = 0,      
@ClientID              INT                            = 0,      
@ClientUserID          INT                            = 0,      
@ATTACH                TT_SC_EmailToCandidateAttachmentType READONLY,      
@IsOutputNeeded        BIT  = 1       
AS      
     BEGIN      
         BEGIN TRY      
             -- SET NOCOUNT ON added to prevent extra result sets from         
             SET NOCOUNT ON;      
             DECLARE @ID INT= 0;     
        
             DECLARE @EmailToCandidateTxnID INT= 0, @EmailToClientTxnID INT= 0;      
             IF @EmailSentTypeID = 0      
                 BEGIN      
                     SET @EmailSentTypeID = NULL;      
                 END;      
              IF @FromEmailID = 0 OR NOT EXISTS (SELECT 1 FROM FromEmailMaster WITH(NOLOCK) WHERE FromEmailID=@FromEmailID)      
                 BEGIN      
                     SET @FromEmailID = 1;      
                 END;      
             IF @RequirementID = 0 OR NOT EXISTS (SELECT 1 FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID)      
                 BEGIN      
                     SET @RequirementID = NULL;      
                 END;      
             IF(@UserTypeID IS NULL      
                OR @UserTypeID = 0)      
                 BEGIN      
                     SET @UserTypeID = 2;      
                 END;      
			 IF(@UserID IS NULL OR NOT EXISTS(select 1 from usermaster WITH(NOLOCK) where userID=@UserID))      
                 BEGIN      
                     SET @UserID = 55;      
                 END;      
         
             ---------------   Insert into Email To Candidate and Replica Table.      
             -- set @EmailBody= @EmailBody +'<input type="hidden" id="EmailToCandidateID" value="#EmailToCandidateID#" />'      
             INSERT INTO [dbo].[EmailToCandidate]      
     ([FromEmailID],      
      [EmailTo],      
      [EmailSubject],      
      [EmailBody],      
      [EmailSentDate],      
      [EmailSentTypeID],      
      [RequirementID],      
      [UserID],      
      [CompanyID],      
      [UserTypeID],      
      [IsSecureEmail]      
     )      
             VALUES      
     (@FromEmailID,      
      RTRIM(LTRIM(@EmailTo)),      
      RTRIM(LTRIM(@EmailSubject)),      
      RTRIM(LTRIM(@EmailBody)),      
      GETDATE(),      
      @EmailSentTypeID,      
      @RequirementID,      
      @UserID,      
      @CompanyID,      
      @UserTypeID,      
      CASE      
       WHEN @IsSecureEmail > 0      
       THEN 1      
       ELSE 0      
      END      
     );      
             SET @ID = IDENT_CURRENT('EmailToCandidate');       
              
             IF(@ID <> 0 OR @ID IS NOT NULL)      
    BEGIN         
      
                     EXEC Usp_SC_IU_EmailToCandidateCCANDBCC      
                          @ID,      
                         @CCTo,      
                          @BCCTo;      
                     EXEC Usp_SC_IU_EmailToCandidateAttachment      
                          @ATTACH,      
                          @EmailReceiveFromSvcID,      
                          @EmailStatusID,      
                          @ID;      
   ---------------   Insert into Email To Candidate and Replica Table.      
     IF(@CandidateID > 0 AND @CandidateID IS NOT NULL)      
                         BEGIN      
        INSERT INTO [dbo].[EmailToCandidateTxn]      
        (EmailToCandidateID,      
         CandidateID,      
         EmailToClientTxnID      
        )      
                             VALUES      
        (@ID,      
         @CandidateID,      
         @EmailToClientTxnID      
        );      
                             SET @EmailToCandidateTxnID = IDENT_CURRENT('EmailToCandidateTxn');      
                                   
        IF((@EmailReceiveFromSvcID <> 0 AND @EmailReceiveFromSvcID IS NOT NULL)      
                                AND (@EmailStatusID <> 0 AND @EmailStatusID IS NOT NULL))      
                                 BEGIN      
                                     EXEC Usp_SC_IU_EmailSendReceiveTxn      
                                          @EmailReceiveFromSvcID,      
                                          @EmailToCandidateTxnID,      
                                          @EmailStatusID,      
                                          @CompanyID,      
                                          @UserTypeID,      
            @EmailToClientTxnID;      
                                 END;      
                         END;      
                     IF @UserTypeID = 4      
                         BEGIN      
       IF(@ClientID>0 AND @ClientID IS NOT NULL AND @ClientUserID>0)      
       BEGIN      
                             INSERT INTO [dbo].[EmailToClientTxn]      
         (EmailToCandidateID,      
          ClientID,      
          UserID      
         )      
                             VALUES      
         (@ID,      
          @ClientID,      
          @ClientUserID      
         );      
                             SET @EmailToClientTxnID = IDENT_CURRENT('EmailToClientTxn');      
                                   
              
                             IF((@EmailReceiveFromSvcID <> 0 AND @EmailReceiveFromSvcID IS NOT NULL)      
        AND (@EmailStatusID <> 0 AND @EmailStatusID IS NOT NULL))      
                                 BEGIN      
                                     EXEC Usp_SC_IU_EmailSendReceiveTxn      
                                          @EmailReceiveFromSvcID,      
                                          @EmailToCandidateTxnID,      
                                          @EmailStatusID,      
                                          @CompanyID,      
                                          @UserTypeID,      
            @EmailToClientTxnID;      
                                 END;      
       END;      
                         END;      
      
                     IF(@IsInstantMail = 0 AND @IsSecureEmail = 0)       
      BEGIN       
        EXEC Usp_SC_IU_Replica_EmailToCandidate  @ID;      
                        END;      
                     ELSE      
                        BEGIN      
                             DECLARE @FE VARCHAR(255)=      
                             (      
                                 SELECT TOP 1 Email      
                                 FROM FromEmailMaster WITH (NOLOCK)      
                                 WHERE FromEmailID = @FromEmailID      
                                 ORDER BY 1 DESC      
                             );      
                             IF(CHARINDEX(';', @EmailTo) > 0)      
                                 BEGIN      
                                     DECLARE @S VARCHAR(1000)= @EmailTo;      
                                     WHILE LEN(@S) > 0      
                                         BEGIN      
                                             DECLARE @SNm VARCHAR(100)= LEFT(@S, CHARINDEX(';', @S+';')-1);      
                                             IF @SNm IS NOT NULL      
                                                AND @SNm <> ''      
                                                 BEGIN      
                                                     EXEC Usp_SC_I_EmailSentMaster      
                                                          @ID,      
                                                          NULL,      
                                                          @SecureEmailValidity,      
                                                          @SNm,      
                                               @EmailSubject,      
                                                          @FE;      
                                                 END;      
                                             SET @S = STUFF(@S, 1, CHARINDEX(';', @S+';'), '');      
                                         END;      
                                 END;      
                             ELSE      
                                 BEGIN      
                                     EXEC Usp_SC_I_EmailSentMaster      
                                          @ID,      
                                          NULL,      
                                          @SecureEmailValidity,      
                                          @EmailTo,      
                                          @EmailSubject,      
                                          @FE;      
                                 END;      
                         END;      
                 END;      
      
                 IF @IsOutputNeeded = 1      
      BEGIN      
      SELECT @ID AS EmailToCandidateID, @EmailToCandidateTxnID AS EmailToCandidateTxnID, @EmailToClientTxnID AS EmailToClientTxnID;      
      END      
                   
         END TRY      
         BEGIN CATCH      
             EXEC dbo.uspErrorHandling;      
         END CATCH;      
     END;

GO

