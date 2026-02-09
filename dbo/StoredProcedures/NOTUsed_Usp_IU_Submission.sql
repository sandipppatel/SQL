CREATE PROCEDURE [NOTUsed_Usp_IU_Submission]
	
/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_Submission]
Parameters	:
			EXEC  [dbo].[Usp_IU_Submission]
				//Will provide you param soon				
*/

@SubmissionID          INT           = 0,
@BillRateFromClient    NUMERIC(9, 2)  = 0,
@PayRateToCandidate    NUMERIC(9, 2)  = 0,
@PayRateTypeID         INT           = 0,
@SubmissionStatus      INT           = 0,
@Avaliability          VARCHAR(100)  = NULL,
@ResumeID              INT           = NULL,
@FedralID              VARCHAR(15)   = NULL,
@IsReadyForBGCheck     BIT           = 0,
@IsReadyForDrugTest    BIT           = 0,
@IsRTS                 BIT           = 0,
-- Submission Comment	
@SubmissionComment     VARCHAR(MAX)  = NULL,	

--Submission Account Manager Comment	
@AccountManagerComment VARCHAR(MAX)  = NULL,

--Submission By User	
@UserID                INT           = 0, -- how about if we do not take this param
@IsSubmitted           BIT           = 0,
@SelectionID           INT           = 0	
---
-- Candidate Flag
--,@CandidateID int = NULL
--,@FlagID int = NULL
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             DECLARE @MultipleSelectionID INT= 0;
             BEGIN TRAN;
				
              EXEC [dbo].[Usp_IU_MultipleSelection]
                  0,
                  3, -- Submission Action Id
                  @UserID,
                  @SelectionID,
			   @MultipleSelectionID OUTPUT;		  
			   
			   DECLARE @PreviousStatus int=0
			   
			   IF @SubmissionStatus = 2
				BEGIN
					SELECT @PreviousStatus=SubmissionStatus 
					FROM SubmissionMaster WITH(NOLOCK) 
					WHERE SubmissionID =@SubmissionID
						IF(@PreviousStatus=1) 
							BEGIN
								UPDATE MultipleSelection
								SET ActionTakenDate = GETDATE()
								WHERE MultipleSelectionID = @MultipleSelectionID
							END
				END
			   ELSE
				BEGIN 
					IF (SELECT COUNT(0) 
						FROM MultipleSelection WITH(NOLOCK)
						WHERE SelectionID=@SelectionID AND ActionTaken>3)>0
					BEGIN
						UPDATE MultipleSelection
						SET ActionTakenDate = GETDATE()
						WHERE MultipleSelectionID = @MultipleSelectionID
					END
				END
		               
             IF NOT EXISTS
             (
                 SELECT 1
                 FROM SubmissionTXN WITH (NOLOCK)
                 WHERE MultipleSelectionID = @MultipleSelectionID
             )
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM dbo.SubmissionMaster
                           WHERE SubmissionID = @SubmissionID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[SubmissionMaster]
                             (BillRateFromClient,
                              PayRateToCandidate,
                              PayRateTypeID,
                              SubmissionStatus,
                              [Availability],
                              ResumeID,
                              FederalID,
                              IsReadyForBackgroundCheck,
                              IsReadyForDrugTest,
                              IsRTS
                             )
                             VALUES
                             (@BillRateFromClient,
                              @PayRateToCandidate,
                              @PayRateTypeID,
                              @SubmissionStatus,
                              @Avaliability,
                              @ResumeID,
                              @FedralID,
                              @IsReadyForBGCheck,
                              @IsReadyForDrugTest,
                              @IsRTS
                             );
                             SET @ID = IDENT_CURRENT('SubmissionMaster');
                             IF(@ID <> 0)
                                 BEGIN
                                     INSERT INTO [dbo].SubmissionTXN
                                     (MultipleSelectionID,
                                      SubmissionID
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
                     SELECT @SubmissionID = SubmissionID
                     FROM SubmissionTXN WITH (NOLOCK)
                     WHERE MultipleSelectionID = @MultipleSelectionID;
                     UPDATE [dbo].[SubmissionMaster]
                       SET
                           BillRateFromClient = @BillRateFromClient,
                           PayRateToCandidate =Case  When @IsRTS = 1 then PayRateToCandidate else @PayRateToCandidate end,
                           PayRateTypeID = @PayRateTypeID,
                           SubmissionStatus = Case  When SubmissionStatus=2 and @IsRTS = 1 then SubmissionStatus else @SubmissionStatus end,
                           [Availability] = @Avaliability,
                           ResumeID = @ResumeID,
                           FederalID = @FedralID,
                           IsReadyForBackgroundCheck = @IsReadyForBGCheck,
                           IsReadyForDrugTest = @IsReadyForDrugTest,
						   IsRTS= Case  When IsRTS=0 then @IsRTS else IsRTS end
                     WHERE SubmissionID = @SubmissionID;
                     SET @ID = @SubmissionID;
                 END;
             IF(@ID <> 0)
                 BEGIN
                     BEGIN
                         IF(NOT EXISTS
                           (
                               SELECT 1
                               FROM [dbo].SubmissionComment WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID
                           ))
                             BEGIN
                                 IF(@SubmissionComment IS NOT NULL)
                                     BEGIN
                                         INSERT INTO [dbo].SubmissionComment
                                         (SubmissionID,
                                          SubmissionComment
                                         )
                                         VALUES
                                         (@ID,
                                          @SubmissionComment
                                         );
                                     END;
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionComment
                                   SET
                                       SubmissionID = @ID,
                                       SubmissionComment = @SubmissionComment
                                 WHERE SubmissionID = @SubmissionID;
                             END;
                     END;
                     BEGIN
                         IF(NOT EXISTS
                           (
                               SELECT 1
                               FROM [dbo].SubmissionAccountManagerComment WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID
                           ))
                             BEGIN
                                 IF(@AccountManagerComment IS NOT NULL)
                                     BEGIN
                                         INSERT INTO [dbo].SubmissionAccountManagerComment
                                         (SubmissionID,
                                          AccountManagerComment
                                         )
                                         VALUES
                                         (@ID,
                                          @AccountManagerComment
                                         );
                                     END;
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionAccountManagerComment
                                   SET
                                       SubmissionID = @ID,
                                       AccountManagerComment = @AccountManagerComment
                                 WHERE SubmissionID = @SubmissionID;
                             END;
                     END;
                     BEGIN
                         IF(NOT EXISTS
                           (
                               SELECT 1
                               FROM [dbo].SubmissionByUser WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID
                           ))
                             BEGIN
                                 INSERT INTO [dbo].SubmissionByUser
                                 (UserId,
                                  submissionId,
                                  SubmissionDate,
                                  IsSubmitted
                                 )
                                 VALUES
                                 (@UserID,
                                  @ID,
                                  GETDATE(),
                                  @IsSubmitted
                                 );
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionByUser
                                   SET
                                       UserId = @UserID,
                                       SubmissionID = @ID,
                                       SubmissionDate = GETDATE(),
                                       IsSubmitted = @IsSubmitted
                                 WHERE submissionId = @SubmissionID;
                             END;
                     END;				
                     --EXEC dbo.usp_Candidate_Flags @CandidateID,@FlagID, NULL
                 END;
             EXEC [dbo].[Usp_IU_SingleSelection]
                  3, -- Submission Action Id
                  @SelectionID;
             SELECT @ID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
			 return @ID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

