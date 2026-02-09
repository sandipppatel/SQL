CREATE PROCEDURE [dbo].[Beta_usp_IU_Interview]      
      
-- =============================================      
-- Author  : Haresh Kyada      
-- Create date : 12/11/2018      
-- Description : insert or update Record of dbo.interview details log      
      
--Updated By Sweta Rana (21-10-2019)      
-- Added New Fields To insert in InterviewDetail      
-- ,@GoogleMapsURL VARCHAR(1000)  = NULL      
-- ,@EntrancePhotoFile VARBINARY(MAX)=NULL      
-- ,@EntrancePhotoName VARCHAR(300)=NULL      
-- ,@EntrancePhotoType VARCHAR(255)=NULL      
      
--Updated On : 15-11-2019      
-- Added new Parameter @PointOfContractUserID TO Insert in InterviewDetail      
      
--Updated By sweta       
--Updated Date : 20-12-2019      
--Desc : Insert Client entrance phot if photo is not available in client master at first      
    
--Change History                     
--SR.No     Name             Date                 Changes            Reason                    
--1   Shailesh Desai   28-July-2025         parameter size changes for InterviewThankyouNotes  Same value as per Interview workspace.    
-- =============================================      
      
@InterviewID INT=0      
,@ClientHiringManagerID INT=NULL      
,@InterviewAppeal INT=0      
,@InterviewType INT=0      
,@InterviewDateTime DATETIME=NULL      
,@InterviewResultID INT=0      
,@DressCode VARCHAR(100)=NULL      
,@InterviewComment VARCHAR(8000) = NULL      
,@Notes VARCHAR(MAX)=NULL      
,@CandidateFeedbackDescription VARCHAR(MAX)=NULL      
,@ClientFeedbackDescription VARCHAR(MAX)=NULL      
,@PhoneNumber VARCHAR(15)=NULL      
,@PhoneTypeID INT=0      
,@RefDocumentID INT=0      
,@RefDocumentFile VARBINARY(MAX)=NULL      
,@RefDocumentName VARCHAR(300)=NULL      
,@RefDocumentType VARCHAR(255)=NULL      
,@IsFileUpdate BIT=0      
,@InterviewDetailID INT=0      
,@UserID INT=0      
,@SelectionID INT=0      
,@CandidateID INT=0      
,@IsSurveyMail BIT=0      
,@IsScheduleMail BIT=0      
,@IsRejectedMail BIT=0      
,@ClientAccountTypeID INT=0      
,@VideoLinks VARCHAR(500)=NULL      
,@IsCandidateCalling BIT=NULL      
,@ManagerPhone VARCHAR(100)=NULL      
,@CompanyID TINYINT=0      
,@GoogleMapsURL VARCHAR(1000)  = NULL      
,@EntrancePhotoFile VARBINARY(MAX)=NULL      
,@EntrancePhotoName VARCHAR(300)=NULL      
,@EntrancePhotoType VARCHAR(255)=NULL      
,@PointOfContractUserID INT = NULL      
,@ClientFollowup VARCHAR(8000)  = NULL      
,@CandidateThankYouNote VARCHAR(MAX)  = NULL      
AS      
     BEGIN      
         BEGIN TRY      
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED      
   SET NOCOUNT ON;      
            DECLARE @ID INT= 0      
   DECLARE @IntID INT = @InterviewID;      
            DECLARE @MultipleSelectionID INT= 0;      
            --BEGIN TRAN;      
    DECLARE @AID INT = 0;      
     SELECT @AID=ActionID FROM SingleSelection WITH(NOLOCK)       
    WHERE SelectionID=@SelectionID AND CompanyID=@CompanyID      
           
    IF (@AID = 5 AND @IntID > 0) OR (@AID < 5 AND @IntID = 0)           
      BEGIN      
      EXEC [dbo].[Beta_usp_IU_MultipleSelection]      
       0,      
       5, -- Interview Action Id      
       @UserID,      
       @SelectionID,      
       @CompanyID,      
       @MultipleSelectionID OUTPUT;      
     END      
    ELSE       
        BEGIN      
        Select @MultipleSelectionID = MultipleSelectionID FROM MultipleSelection WITH(NOLOCK)       
        WHERE ActionTaken = @AID and SelectionID = @SelectionID AND CompanyID = @CompanyID      
        END      
   IF @ClientHiringManagerID=0      
    BEGIN      
     SET @ClientHiringManagerID=NULL      
    END      
             IF((@InterviewDateTime IS NOT NULL AND @InterviewDateTime <> 0)      
                AND (@InterviewResultID IS NOT NULL AND @InterviewResultID <> 0))      
                 BEGIN      
                    IF NOT EXISTS(SELECT 1 FROM InterviewTXN WITH (NOLOCK)      
                         WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID)      
      BEGIN    
                             IF(NOT EXISTS(SELECT 1 FROM dbo.InterviewMaster       
        WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID))      
         BEGIN      
          INSERT INTO [dbo].InterviewMaster      
           (ClientHiringManagerID,      
           InterviewAppeal,      
           InterviewType,      
           InterviewDateTime,      
           InterviewResultID,      
           InterviewComment,      
           VideoLinks,      
           IsCandidateCalling,      
           ManagerPhone,      
           CompanyID      
           )      
          VALUES      
           (@ClientHiringManagerID,      
            @InterviewAppeal,      
            @InterviewType,      
            @InterviewDateTime,      
      
            @InterviewResultID,      
            @InterviewComment,      
            @VideoLinks,      
            @IsCandidateCalling,      
            @ManagerPhone,      
            @CompanyID      
           );      
          SET @ID = IDENT_CURRENT('InterviewMaster');      
          IF(@ID <> 0)      
           BEGIN      
            INSERT INTO [dbo].InterviewTxn      
            (MultipleSelectionID,      
            InterviewID,      
            CompanyID      
            )      
            VALUES      
            (@MultipleSelectionID,      
            @ID,      
            @CompanyID      
            );      
           END;      
         END;      
                        END;      
                    ELSE      
                        BEGIN      
                             SELECT @InterviewID = InterviewID      
                             FROM InterviewTXN WITH (NOLOCK)      
                             WHERE MultipleSelectionID = @MultipleSelectionID;      
                             UPDATE [dbo].InterviewMaster      
                               SET      
                                   ClientHiringManagerID = @ClientHiringManagerID,      
                                   InterviewAppeal = @InterviewAppeal,      
                                   InterviewType = @InterviewType,      
                                   InterviewDateTime = @InterviewDateTime,      
                                   InterviewResultID = @InterviewResultID,      
           InterviewComment=@InterviewComment,      
           VideoLinks=@VideoLinks,      
           IsCandidateCalling=@IsCandidateCalling,      
           ManagerPhone=@ManagerPhone      
                             WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID      
                             SET @ID = @InterviewID;      
                         END;      
                 END;      
      
   --transaction Table entry      
   IF(@ID <> 0)      
    BEGIN      
     SET @InterviewID= @ID;      
     --dress code           
                    IF(NOT EXISTS(SELECT 1 FROM [dbo].InterviewDressCode WITH (NOLOCK)      
                           WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID      
                       ))      
                        BEGIN      
                            IF(@DressCode IS NOT NULL)      
                                BEGIN      
                                    INSERT INTO [dbo].InterviewDressCode(DressCode,InterviewID,CompanyID)      
                                    VALUES(@DressCode,@ID,@CompanyID);      
                                END;      
                        END;      
                    ELSE      
                        BEGIN      
                            UPDATE [dbo].InterviewDressCode      
                              SET      
                                  DressCode = @DressCode,      
                                  InterviewID = @ID      
                            WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                        END;      
                    --end of dress code      
           
     -- intervie notes      
     IF(NOT EXISTS(SELECT 1 FROM [dbo].InterviewNotes WITH (NOLOCK)      
                           WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID))      
      BEGIN      
       IF(@Notes IS NOT NULL)      
        BEGIN      
         INSERT INTO [dbo].InterviewNotes(Notes,InterviewID,CompanyID)      
                                     VALUES(@Notes,@ID,@CompanyID);      
                                END;      
                        END;      
                    ELSE      
      BEGIN      
       UPDATE [dbo].InterviewNotes      
                            SET Notes = @Notes,      
                                InterviewID = @ID      
                             WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                         END;      
     --end of interview notes      
      
     --interview feed from candidate      
                    IF(NOT EXISTS ( SELECT 1 FROM [dbo].FeedbackFromCandidate WITH (NOLOCK)      
                       WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID))      
      BEGIN      
       IF(@CandidateFeedbackDescription IS NOT NULL)      
        BEGIN      
                                     INSERT INTO [dbo].FeedbackFromCandidate(CandidateFeedbackDescription,InterviewID,CompanyID)      
                                     VALUES(@CandidateFeedbackDescription,@ID,@CompanyID);      
                                END;      
                        END;      
                    ELSE      
      BEGIN      
       UPDATE [dbo].FeedbackFromCandidate      
       SET CandidateFeedbackDescription = @CandidateFeedbackDescription,      
                                InterviewID = @ID      
                            WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                         END;      
     --end of candidate feedback      
      
     --feed from client      
     IF(NOT EXISTS( SELECT 1FROM [dbo].FeedbackFromClient WITH (NOLOCK)      
                           WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID      
                       ))      
      BEGIN      
       IF(@ClientFeedbackDescription IS NOT NULL)      
        BEGIN      
         INSERT INTO [dbo].FeedbackFromClient(ClientFeedbackDescription,InterviewID,CompanyID)      
                                    VALUES(@ClientFeedbackDescription,@ID,@CompanyID)                                           
                                END;      
                        END;      
                    ELSE      
      BEGIN      
       UPDATE [dbo].FeedbackFromClient      
                            SET ClientFeedbackDescription = @ClientFeedbackDescription,      
                                   InterviewID = @ID      
                             WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                         END;      
                    --end of feedback from client      
           
     --check interview type is phone      
     IF(@InterviewType = 2 AND @IsCandidateCalling=1)      
      BEGIN      
       IF @PhoneTypeID=0      
        BEGIN      
         DECLARE @Phone VARCHAR(20)=REPLACE(@PhoneNumber,'-','')      
         SELECT @PhoneTypeID=case when HOME=@Phone then 1       
          WHEN MOBILE=@Phone THEN 2       
          WHEN Work=@Phone THEN 3      
          ELSE 1 end      
         FROM CandidateMaster WHERE CandidateID=@CandidateID      
         AND (Home=@Phone OR Mobile=@Phone OR Work=@Phone)      
         AND CompanyID=@CompanyID       
        END      
              
       IF(NOT EXISTS (SELECT 1 FROM [dbo].InterviewPhoneTxn WITH (NOLOCK)      
                                   WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID      
                               ))      
                                BEGIN      
         IF(@PhoneNumber IS NOT NULL)      
          BEGIN                 
           INSERT INTO [dbo].InterviewPhoneTxn      
                                            (InterviewID,      
                                             PhoneNumber,      
                                             PhoneTypeID,      
            CompanyID   
                                             )      
                                             VALUES      
                                             (@ID,      
                                              @PhoneNumber,      
                                              @PhoneTypeID,      
             @CompanyID      
                                             );      
                                        END;      
                                END;      
       ELSE      
        BEGIN      
                                    UPDATE [dbo].InterviewPhoneTXN      
         SET InterviewID = @ID,      
                                        PhoneNumber = @PhoneNumber,      
                                        PhoneTypeID = @PhoneTypeID                
                                     WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                                 END;      
                         END;      
                    ELSE      
                        BEGIN      
       IF(@InterviewType = 2 AND @IsCandidateCalling=0)      
        BEGIN      
         DELETE FROM [dbo].InterviewPhoneTxn      
                                    WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
                                END;      
                        END;      
                    --end of phone on interview      
      
     --interview location of clienthiring manager      
     DECLARE @AddressID INT      
     SELECT @AddressID=AddressID FROM ClientHiringManagerContactTxn      
     WHERE ClientHiringManagerID=@ClientHiringManagerID AND CompanyID=@CompanyID      
     IF(@AddressID <> 0)      
      BEGIN      
       IF(NOT EXISTS(SELECT 1 FROM [dbo].InterviewLocation WITH (NOLOCK)      
        WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID))      
        BEGIN      
         INSERT INTO [dbo].InterviewLocation      
                                    (AddressID,      
                                     InterviewID,      
          CompanyID      
                                    )      
                                    VALUES      
                                    (@AddressID,      
                                     @ID,      
          @CompanyID      
                                    );      
                                END;            
       ELSE      
        BEGIN      
         UPDATE [dbo].InterviewLocation      
         SET AddressID = @AddressID,      
         InterviewID = @ID      
         WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID;      
        END;      
                         END;      
     --END of client location      
      
      
                    IF(NOT EXISTS(SELECT 1 FROM [dbo].InterviewReferenceDocument WITH (NOLOCK)      
                           WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID      
                       ))      
      BEGIN      
                            IF(@RefDocumentName IS NOT NULL AND @RefDocumentName <> '')      
                                BEGIN      
                                    INSERT INTO [dbo].InterviewReferenceDocument      
                                    (InterviewID,      
                                     RefDocumentFile,      
                                     RefDocumentName,      
                                     RefDocumentType,      
          CompanyID      
                                     )      
                                     VALUES      
                                     (@ID,      
                                     @RefDocumentFile,      
                                     @RefDocumentName,      
                                     @RefDocumentType,      
          @CompanyID      
                                     );      
                                END;      
      END;      
                    ELSE      
      BEGIN      
                            IF(@IsFileUpdate=1)      
                                BEGIN      
           UPDATE [dbo].InterviewReferenceDocument      
                                      SET RefDocumentFile = @RefDocumentFile,      
                                          RefDocumentName = @RefDocumentName,      
                                          RefDocumentType = @RefDocumentType      
                                     WHERE InterviewID = @InterviewID AND CompanyID=@CompanyID ;      
                                 END;      
                        END;      
                    EXEC Beta_usp_IU_InterviewDetail      
                          @InterviewDetailID,      
                          @ID,      
                          @ClientHiringManagerID,      
                          @InterviewAppeal,      
              @InterviewType,      
                          @InterviewDateTime,      
                          @InterviewResultID,      
                          @DressCode,      
        @InterviewComment,      
                          @Notes,      
                          @CandidateFeedbackDescription,      
                          @ClientFeedbackDescription,      
                          @PhoneNumber,      
                          @PhoneTypeID,      
                          @AddressID,      
                          @RefDocumentFile,      
                          @RefDocumentName,      
                          @RefDocumentType,      
        @UserID,      
        @VideoLinks,      
        @IsCandidateCalling,      
        @ManagerPhone,      
        @CompanyID,      
        @GoogleMapsURL,      
        @EntrancePhotoFile,      
        @EntrancePhotoName,      
        @EntrancePhotoType,      
        @PointOfContractUserID,      
        @ClientFollowup,      
        @CandidateThankYouNote,      
        @SelectionID ;      
      
                 END;      
      IF (@AID < 5 OR @IntID = 0)         
      
     BEGIN      
     EXEC [dbo].[Beta_usp_IU_SingleSelection]      
     5, -- Interview Action Id      
     @SelectionID      
     ,@CompanyID      
    END      
      
   --==========================================================      
   --SET INTERVIEW NOTIFICATION TO SOURCEPROS USER AND CANDIDATE      
   --Novartis Client Send Interview Schedule Email      
   --===========================      
   DECLARE @ClientID INT=0      
   select @ClientID =RM.ClientID      
   FROM RequirementMaster RM WITH(NOLOCK)      
    INNER JOIN Selection S WITH(NOLOCK)      
     ON S.RequirementID=RM.RequirementID      
    WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID      
    IF @ClientID=87 AND @IsScheduleMail=1      
     BEGIN      
      EXEC Beta_usp_Insert_InterviewSchedule_Notification_ToUser @SelectionID,@UserID,@ClientAccountTypeID,@CompanyID      
     END      
         
   --END OF NOTIFICATION BLOCK      
   --==========================================================      
   --INSERT Client Entrance Photo If not Present 20-12-2019      
   IF(@ClientID <> 0)      
   BEGIN      
         
    IF EXISTS(SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID AND EntranceFile IS NULL)      
       BEGIN      
        Update ClientMaster SET EntranceFile=@EntrancePhotoFile,EntranceFileName=@EntrancePhotoName,EntranceFileType=@EntrancePhotoType      
        WHERE ClientID=@ClientID      
    END      
   END       
      
      
   --============Starts Add Rejection Entry Here =========      
   --SET @InterviewComment=ISNULL(@InterviewComment,'Reject from interview')      
   --IF(@InterviewResultID = 4)      
   --  BEGIN      
   --   EXEC [dbo].[Beta_usp_IU_Rejected]      
   --     0      
   --     ,@InterviewComment      
   --     ,5      
   --     ,0      
   --     ,@UserID      
   --     ,@SelectionID      
   --     ,@CompanyID      
   --  END      
      
   --============End Rejection Entry Here =========         
      
            SELECT @ID;      
            --COMMIT TRAN;      
            SET NOCOUNT OFF;      
         END TRY      
         BEGIN CATCH      
             EXEC uspErrorHandling;      
             --ROLLBACK TRAN;      
         END CATCH;      
     END;

GO

