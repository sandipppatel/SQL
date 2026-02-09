
CREATE PROCEDURE [Usp_IU_Interview]
	
/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_Interview]
Parameters	:
			EXEC  [dbo].[Usp_IU_Interview]
				//Will provide you param soon		
*/

@InterviewID                  INT            = 0,
@ClientHiringManagerID        INT            = NULL,
@InterviewAppeal              INT            = 0,
@InterviewType                INT            = 0,
@InterviewDateTime            DATETIME       = NULL	, -- check for Not Null
@InterviewResultID            INT            = 0	,

--Interview Dress Code	
@DressCode                    VARCHAR(100)   = NULL	,

--Interview Notes	
@Notes                        VARCHAR(MAX)   = NULL	,

--FeedbackFromCandidate	
@CandidateFeedbackDescription VARCHAR(MAX)   = NULL	,

--FeedbackFromClient	
@ClientFeedbackDescription    VARCHAR(MAX)   = NULL	,

--InterviewPhoneTxn	
--,@OtherPhoneNumber varchar(15) = NULL
@PhoneNumber                  VARCHAR(15)    = NULL	, -- Check for not null
@PhoneTypeID                  INT            = 0	,

--InterviewLocation	
@AddressID                    INT            = 0	, 

--InterviewReferenceDocument
@RefDocumentID                INT            = 0,
@RefDocumentFile              VARBINARY(MAX),
@RefDocumentName              VARCHAR(300),
@RefDocumentType              VARCHAR(255),
@InterviewDetailID            INT            = 0,
@UserID                       INT            = 0,
@SelectionID                  INT            = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT= 0, @IntID int = @InterviewID;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
		   DECLARE @AID INT = 0;
 		   SELECT @AID=ActionID FROM SingleSelection WITH(NOLOCK) where SelectionID=@SelectionID
 
 		   IF (@AID = 5 and @IntID > 0) OR (@AID < 5 and @IntID = 0)     
 			 BEGIN
			  EXEC [dbo].[Usp_IU_MultipleSelection]
				  0,
				  5, -- Interview Action Id
				  @UserID,
				  @SelectionID,
				  @MultipleSelectionID OUTPUT;
             END

             IF((@InterviewDateTime IS NOT NULL
                 AND @InterviewDateTime <> 0)
                AND (@InterviewResultID IS NOT NULL
                     AND @InterviewResultID <> 0))
                 BEGIN
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM InterviewTXN WITH (NOLOCK)
                         WHERE MultipleSelectionID = @MultipleSelectionID
                     )
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM dbo.InterviewMaster
                                   WHERE InterviewID = @InterviewID
                               ))
                                 BEGIN
                                     INSERT INTO [dbo].InterviewMaster
                                     (ClientHiringManagerID,
                                      InterviewAppeal,
                                      InterviewType,
                                      InterviewDateTime,
                                      InterviewResultID
                                     )
                                     VALUES
                                     (@ClientHiringManagerID,
                                      @InterviewAppeal,
                                      @InterviewType,
                                      @InterviewDateTime,
                                      @InterviewResultID
                                     );
                                     SET @ID = IDENT_CURRENT('InterviewMaster');
                                     IF(@ID <> 0)
                                         BEGIN
                                             INSERT INTO [dbo].InterviewTxn
                                             (MultipleSelectionID,
                                              InterviewID
                                             )
                                             VALUES
                                             (@MultipleSelectionID,
                                              @ID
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
                                   InterviewResultID = @InterviewResultID
                             WHERE InterviewID = @InterviewID;
                             SET @ID = @InterviewID;
                         END;
                 END;
             IF(@ID <> 0)
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].InterviewDressCode WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@DressCode IS NOT NULL)
                                 BEGIN
                                     INSERT INTO [dbo].InterviewDressCode
                                     (DressCode,
                                      InterviewID
                                     )
                                     VALUES
                                     (@DressCode,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].InterviewDressCode
                               SET
                                   DressCode = @DressCode,
                                   InterviewID = @ID
                             WHERE InterviewID = @InterviewID;
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].InterviewNotes WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@Notes IS NOT NULL)
                                 BEGIN
                                     INSERT INTO [dbo].InterviewNotes
                                     (Notes,
                                      InterviewID
                                     )
                                     VALUES
                                     (@Notes,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].InterviewNotes
                               SET
                                   Notes = @Notes,
                                   InterviewID = @ID
                             WHERE InterviewID = @InterviewID;
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].FeedbackFromCandidate WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@CandidateFeedbackDescription IS NOT NULL)
                                 BEGIN
                                     INSERT INTO [dbo].FeedbackFromCandidate
                                     (CandidateFeedbackDescription,
                                      InterviewID
                                     )
                                     VALUES
                                     (@CandidateFeedbackDescription,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].FeedbackFromCandidate
                               SET
                                   CandidateFeedbackDescription = @CandidateFeedbackDescription,
                                   InterviewID = @ID
                             WHERE InterviewID = @InterviewID;
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].FeedbackFromClient WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@ClientFeedbackDescription IS NOT NULL)
                                 BEGIN
                                     INSERT INTO [dbo].FeedbackFromClient
                                     (ClientFeedbackDescription,
                                      InterviewID
                                     )
                                     VALUES
                                     (@ClientFeedbackDescription,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].FeedbackFromClient
                               SET
                                   ClientFeedbackDescription = @ClientFeedbackDescription,
                                   InterviewID = @ID
                             WHERE InterviewID = @InterviewID;
                         END;
                     IF(@InterviewType = 2)
                         BEGIN
                             IF(NOT EXISTS
                               (
                                   SELECT 1
                                   FROM [dbo].InterviewPhoneTxn WITH (NOLOCK)
                                   WHERE InterviewID = @InterviewID
                               ))
                                 BEGIN
                                     IF(@PhoneNumber IS NOT NULL)
                                         BEGIN
                                             INSERT INTO [dbo].InterviewPhoneTxn
                                             (InterviewID,
                                              PhoneNumber,
                                              PhoneTypeID
                                             )
                                             VALUES
                                             (@ID,
                                              @PhoneNumber,
                                              @PhoneTypeID
                                             );
                                         END;
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE [dbo].InterviewPhoneTXN
                                       SET
                                           InterviewID = @ID,
                                           PhoneNumber = @PhoneNumber,
                                           PhoneTypeID = @PhoneTypeID
                                     WHERE InterviewID = @InterviewID;
                                 END;													
						
                                     --IF(@OtherPhoneNumber IS NOT NULL)																																			
                                     --	BEGIN
                                     --		INSERT INTO [dbo].InterviewPhoneTxn
                                     --		(
                                     --			InterviewID,
                                     --			PhoneNumber,
                                     --			PhoneTypeID
                                     --		)
                                     --		VALUES
                                     --		(
                                     --			@ID,
                                     --			@OtherPhoneNumber,
                                     --			@PhoneTypeID
                                     --		)
                                     --	END						
                                     --END
                         END;
                     ELSE
                         BEGIN
                             IF(@InterviewType = 1)
                                 BEGIN
                                     DELETE FROM [dbo].InterviewPhoneTxn
                                     WHERE InterviewID = @InterviewID;
                                 END;
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].InterviewLocation WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@AddressID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].InterviewLocation
                                     (AddressID,
                                      InterviewID
                                     )
                                     VALUES
                                     (@AddressID,
                                      @ID
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             UPDATE [dbo].InterviewLocation
                               SET
                                   AddressID = @AddressID,
                                   InterviewID = @ID
                             WHERE InterviewID = @InterviewID;
                         END;
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].InterviewReferenceDocument WITH (NOLOCK)
                           WHERE InterviewID = @InterviewID
                       ))
                         BEGIN
                             IF(@RefDocumentName IS NOT NULL
                                AND @RefDocumentName <> '')
                                 BEGIN
                                     INSERT INTO [dbo].InterviewReferenceDocument
                                     (InterviewID,
                                      RefDocumentFile,
                                      RefDocumentName,
                                      RefDocumentType
                                     )
                                     VALUES
                                     (@ID,
                                      @RefDocumentFile,
                                      @RefDocumentName,
                                      @RefDocumentType
                                     );
                                 END;
                         END;
                     ELSE
                         BEGIN
                             IF(@RefDocumentName IS NOT NULL
                                AND @RefDocumentName <> '')
                                 BEGIN
                                     UPDATE [dbo].InterviewReferenceDocument
                                       SET
                                           InterviewID = @ID,
                                           RefDocumentFile = @RefDocumentFile,
                                           RefDocumentName = @RefDocumentName,
                                           RefDocumentType = @RefDocumentType
                                     WHERE InterviewID = @InterviewID;
                                 END;
                         END;
                     EXEC Usp_IU_InterviewDetail
                          @InterviewDetailID,
                          @ID,
                          @ClientHiringManagerID,
                          @InterviewAppeal,
                          @InterviewType,
                          @InterviewDateTime,
                          @InterviewResultID,
                          @DressCode,
                          @Notes,
                          @CandidateFeedbackDescription,
                          @ClientFeedbackDescription,
                          @PhoneNumber,
                          @PhoneTypeID,
                          @AddressID,
                          @RefDocumentFile,
                          @RefDocumentName,
                          @RefDocumentType,
						  @UserID;

                 END;
		    IF (@AID < 5 or @IntID = 0)     
 				BEGIN
				 EXEC [dbo].[Usp_IU_SingleSelection]
					 5, -- Interview Action Id
					 @SelectionID;
				END
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

