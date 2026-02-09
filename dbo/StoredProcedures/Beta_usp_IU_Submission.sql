CREATE PROCEDURE [Beta_usp_IU_Submission]
	
/*
Author		: Haresh Kyada
Created On	: 01/06/2018
Description	: [Beta_usp_IU_Submission]
Parameters	: EXEC  [dbo].[Beta_usp_IU_Submission]				
*/

@SubmissionID INT=0
,@BillRateFromClient NUMERIC(9, 2)=0
,@PayRateToCandidate NUMERIC(9, 2)=0
,@PayRateTypeID INT=0
,@SubmissionStatus INT=0
,@Avaliability VARCHAR(100)=NULL
,@FedralID VARCHAR(15)=NULL
,@SubmissionComment VARCHAR(MAX)=NULL	
,@IsReadyForBGCheck BIT=0
,@IsReadyForDrugTest BIT=0
,@IsRTS BIT=0
,@IsSubmitted BIT=0
,@IsReadyFor401K BIT=0
,@IsReadyToSubmitNotification BIT=0

,@UserID INT=0
,@SelectionID INT=0	
,@CandidateID INT=0
,@CreatedOrModifiedUser INT=0
,@CompanyID TINYINT=0
,@IsGenerateFollowupEmail BIT=0
AS
     BEGIN
         BEGIN TRY
            ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
            SET NOCOUNT ON;
			DECLARE @OldStatus INT=1
            DECLARE @MultipleSelectionID INT= 0;
            --BEGIN TRAN;
			
			--MULTIPLE SELECTION LOG
            EXEC [dbo].[Beta_usp_IU_MultipleSelection]
				0,
				3, -- Submission Action Id
				@UserID,
				@SelectionID,
				@CompanyID,
				@MultipleSelectionID OUTPUT;		  
			--=================================
			IF @SubmissionStatus=7 --new SP v2.0 -submitted 
				SET @OldStatus=2 --as old process /Submitted
			ELSE 
				SET @OldStatus =1--as old process/Pending

			--update previous status back to submission from not submitted or other stages
			DECLARE @PreviousStatus int=0
			   
			IF @OldStatus=2
				BEGIN
					SELECT @PreviousStatus=SubmissionStatus 
					FROM SubmissionMaster WITH(NOLOCK) 
					WHERE SubmissionID =@SubmissionID AND CompanyID=@CompanyID
					IF(@PreviousStatus=1) 
						BEGIN
							UPDATE MultipleSelection
							SET ActionTakenDate = GETDATE()
							WHERE MultipleSelectionID = @MultipleSelectionID
							AND CompanyID=@CompanyID
						END
				END
			ELSE
				BEGIN 
					IF EXISTS (SELECT 1
						FROM MultipleSelection WITH(NOLOCK)
						WHERE SelectionID=@SelectionID AND ActionTaken>3 AND CompanyID=@CompanyID)
					BEGIN
						UPDATE MultipleSelection
						SET ActionTakenDate = GETDATE()
						WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID
					END
				END
		     --==========================================================================         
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
                           WHERE SubmissionID = @SubmissionID AND CompanyID=@CompanyID
                       ))
                         BEGIN
                             INSERT INTO [dbo].[SubmissionMaster]
                             (BillRateFromClient,
                              PayRateToCandidate,
                              PayRateTypeID,
                              SubmissionStatus,
                              [Availability],
							  FederalID,
                              IsReadyForBackgroundCheck,
                              IsReadyForDrugTest,
                              IsRTS,
							  CompanyID
                             )
                             VALUES
                             (@BillRateFromClient,
                              @PayRateToCandidate,
                              @PayRateTypeID,
                              @OldStatus,
							  @Avaliability,
							  @FedralID,
                              @IsReadyForBGCheck,
                              @IsReadyForDrugTest,                              
                              @IsRTS,
							  @CompanyID
                             );
                             SET @SubmissionID = IDENT_CURRENT('SubmissionMaster');
                             
                            INSERT INTO [dbo].SubmissionTXN
							  (MultipleSelectionID,SubmissionID,CompanyID)
                            VALUES
							(@MultipleSelectionID,@SubmissionID,@CompanyID);
						END
                END;
            ELSE
				BEGIN
                    SELECT @SubmissionID = SubmissionID
                    FROM SubmissionTXN WITH (NOLOCK)
                    WHERE MultipleSelectionID = @MultipleSelectionID AND CompanyID=@CompanyID;
					UPDATE [dbo].[SubmissionMaster]
						SET
						BillRateFromClient = @BillRateFromClient,
						PayRateToCandidate =@PayRateToCandidate,
						PayRateTypeID = @PayRateTypeID,
						SubmissionStatus = @OldStatus,
						[Availability] = @Avaliability					
					WHERE SubmissionID = @SubmissionID;
				END
                    
    --        --=============End Of Submission Master============================
            IF(@SubmissionID <> 0)
                 BEGIN
					IF(NOT EXISTS(SELECT 1 FROM [dbo].SubmissionComment WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID))
						BEGIN
							IF(@SubmissionComment IS NOT NULL)
								BEGIN
									INSERT INTO [dbo].SubmissionComment
									(SubmissionID,SubmissionComment,CompanyID)
									VALUES(@SubmissionID,@SubmissionComment,@CompanyID);
                                END                                                     
						END
					ELSE
						BEGIN
							UPDATE [dbo].SubmissionComment
                            SET
								SubmissionID = @SubmissionID,
								SubmissionComment = @SubmissionComment
                            WHERE SubmissionID = @SubmissionID 
								AND CompanyID=@CompanyID;
                        END;
                    
					--IF(NOT EXISTS(SELECT 1 FROM [dbo].SubmissionAccountManagerComment WITH (NOLOCK)
     --                          WHERE SubmissionID = @SubmissionID))
					--	BEGIN
					--		IF(@AccountManagerComment IS NOT NULL)
					--			BEGIN
					--				INSERT INTO [dbo].SubmissionAccountManagerComment
     --                                    (SubmissionID,
     --                                     AccountManagerComment
					--					  ,CompanyID
     --                                    )
     --                                    VALUES
     --                                    (@SubmissionID,
     --                                     @AccountManagerComment
					--					  ,@CompanyID
     --                                    );
     --                            END							
					--	END
					--ELSE
					--	BEGIN
					--		UPDATE [dbo].SubmissionAccountManagerComment
					--		SET SubmissionID = @SubmissionID,
					--			AccountManagerComment = @AccountManagerComment
     --                       WHERE SubmissionID = @SubmissionID AND CompanyID=@CompanyID;
					--	END;
                    
					IF(NOT EXISTS(SELECT 1 FROM [dbo].SubmissionByUser WITH (NOLOCK)
                               WHERE SubmissionID = @SubmissionID))
						BEGIN
							INSERT INTO [dbo].SubmissionByUser
							(UserId,submissionId,SubmissionDate,IsSubmitted,CompanyID)
                            VALUES
                            (@UserID,@SubmissionID,GETDATE(),@IsSubmitted,@CompanyID);
                        END;
					ELSE
						BEGIN
							UPDATE [dbo].SubmissionByUser
								SET
                                UserId = @UserID,
                                SubmissionID = @SubmissionID,
                                SubmissionDate = GETDATE(),
                                IsSubmitted = @IsSubmitted
                                WHERE submissionId = @SubmissionID AND CompanyID=@CompanyID;
                        END;
                 END;


			----========Single Selection===============================
			EXEC [dbo].[Beta_usp_IU_SingleSelection]
			3, -- Submission Action Id
			@SelectionID
			,@CompanyID
			----========================================================
			--==send submission notification email to AM/TL
			--Jan-31 - allowed system to send multiple notification for same status. Put below EXEC code in below IF block
			IF(@IsGenerateFollowupEmail=0)
				BEGIN
					EXEC [dbo].Beta_usp_Insert_Submission_Notification_ToUser 
						@SelectionID,
						@CreatedOrModifiedUser,
						@CompanyID
				END

			--IF (SELECT COUNT(0) FROM IntensityDetailSelection WITH(NOLOCK)
			--	WHERE SelectionID=@SelectionID
			--		AND CompanyID=@CompanyID 
			--		AND ResumeStatus=@SubmissionStatus)=1
			--	BEGIN
					
			--	END 
			--===========================================

		   SELECT @SubmissionID;
           --COMMIT TRAN;

           SET NOCOUNT OFF;
		   RETURN @SubmissionID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             --ROLLBACK TRAN;
         END CATCH;
     END;

GO

