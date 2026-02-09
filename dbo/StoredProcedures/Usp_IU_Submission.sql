


CREATE PROCEDURE [Usp_IU_Submission]
	
/*
Author		: Nehal
Created On	: 01/06/2015
Description	: [Usp_IU_Submission]
Parameters	:
			EXEC  [dbo].[Usp_IU_Submission]
				//Will provide you param soon				
-- Change History 
--	No		Date		Author			Desc
--	1		17/05/2017	Haresh Kyada	when candidate click CRA link then added prospective user as submisison 
--	2		25/05/2017	Sandip Patel.  When Candidate reply by mail that time candidate had rejected/withdraw or any action less then submission action, so that sp takes no any action when @isRTS is 1.  										

*/

@SubmissionID          INT           = 0,
@BillRateFromClient    NUMERIC(9, 2) = 0,
@PayRateToCandidate    NUMERIC(9, 2) = 0,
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
					IF EXISTS (SELECT 1
						FROM MultipleSelection WITH(NOLOCK)
						WHERE SelectionID=@SelectionID AND ActionTaken>3)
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
                             SET @SubmissionID = IDENT_CURRENT('SubmissionMaster');
                             
                            INSERT INTO [dbo].SubmissionTXN
						  (
							 MultipleSelectionID,
							 SubmissionID
						  )
                            VALUES
						  (
						  @MultipleSelectionID,
						  @SubmissionID
						  );

					   INSERT INTO [dbo].SubmissionByUser
						  (
							 UserId,
							 submissionId,
							 SubmissionDate,
							 IsSubmitted
						  )
						  VALUES
						  (
							 @UserID,
							 @SubmissionID,
							 GETDATE(),
							 @IsSubmitted
						  );
					   END;
                         
                 END;
             ELSE
                 BEGIN
                     SELECT @SubmissionID = SubmissionID
                     FROM SubmissionTXN WITH (NOLOCK)
                     WHERE MultipleSelectionID = @MultipleSelectionID;

					 IF @IsRTS = 1
							BEGIN
								UPDATE [dbo].[SubmissionMaster]
								   SET
									   IsReadyForBackgroundCheck = @IsReadyForBGCheck,
									   IsReadyForDrugTest = @IsReadyForDrugTest,
									   IsRTS=@IsRTS
									WHERE SubmissionID = @SubmissionID;								 
							END
					ELSE
						BEGIN
							 UPDATE [dbo].[SubmissionMaster]
							   SET
								   BillRateFromClient = @BillRateFromClient,
								   PayRateToCandidate =@PayRateToCandidate,
								   PayRateTypeID = @PayRateTypeID,
								   SubmissionStatus = @SubmissionStatus,
								   [Availability] = @Avaliability,
								   ResumeID = @ResumeID,
								   FederalID = @FedralID,
								   IsReadyForBackgroundCheck = @IsReadyForBGCheck,
								   IsReadyForDrugTest = @IsReadyForDrugTest								   
							 WHERE SubmissionID = @SubmissionID;
						END
                    
                 END;

             IF(@SubmissionID <> 0 AND @IsRTS=0)
                 BEGIN
                     BEGIN

				 IF NOT EXISTS(Select 1 from IntensityDetailSelection Where SelectionID = @SelectionID and ResumeStatus = 6)
				    BEGIN
					   INSERT INTO IntensityDetailSelection
							 (SelectionID	,IntensityMasterID	,UserID	,ResumeStatus	,IntensityComment	,CommentDate	,CommentBy	,CompanyID)
						  Select @SelectionID, 9, @UserID, 6, 'Ready for Submission from SP 1.0', GETDATE(), @UserID, 1

				    END
				    ELSE  IF NOT EXISTS(Select 1 from IntensityDetailSelection Where SelectionID = @SelectionID and ResumeStatus = 7)
				    BEGIN
					   INSERT INTO IntensityDetailSelection
							 (SelectionID	,IntensityMasterID	,UserID	,ResumeStatus	,IntensityComment	,CommentDate	,CommentBy	,CompanyID)
						  Select @SelectionID, 9, @UserID, 7, 'Submitted from SP 1.0', GETDATE(), @UserID, 1

				    END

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
                                         (@SubmissionID,
                                          @SubmissionComment
                                         );
                                     END;
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionComment
                                   SET
                                       SubmissionID = @SubmissionID,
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
                                         (@SubmissionID,
                                          @AccountManagerComment
                                         );
                                     END;
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionAccountManagerComment
                                   SET
                                       SubmissionID = @SubmissionID,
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
                                  @SubmissionID,
                                  GETDATE(),
                                  @IsSubmitted
                                 );
                             END;
                         ELSE
                             BEGIN
                                 UPDATE [dbo].SubmissionByUser
                                   SET
                                       UserId = @UserID,
                                       SubmissionID = @SubmissionID,
                                       SubmissionDate = GETDATE(),
                                       IsSubmitted = @IsSubmitted
                                 WHERE submissionId = @SubmissionID;
                             END;
                     END;				
                     --EXEC dbo.usp_Candidate_Flags @CandidateID,@FlagID, NULL
                 END;
            
		  IF @IsRTS = 1 
			 BEGIN
				IF  Exists (Select 1 from SingleSelection SS WITH(NOLOCK) Where ActionID <= 3 and SelectionID = @SelectionID)
				    BEGIN  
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
						SELECT DISTINCT 0 AS IsSend,
							xx.UserId  UserId,
							CM.CandidateID,
							isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
							RM.RequirementID,
							RM.RequirementCode,
							@Time,
							4 AS NotificationID
					   FROM [dbo].Selection S WITH (NOLOCK)
						   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
						   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID                         
						   INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						   LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID and IsRequirementAssignedActive = 1
						   CROSS APPLY
										  (
											 SELECT UT.TokenID,
												   UT.UserId
											 FROM UserTokenTxn UT WITH (NOLOCK)
												 INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
																				   AND um.IsActive = 1
																				   AND (RUT.TeamLead = UM.UserID
																						  OR 
																						  RAT.UserID = UM.UserID)
										  ) xx
						   WHERE S.SelectionID = @SelectionID	
						   


						   -- Notification for Resume Review ---
						   DECLARE @FinaleURL VARCHAR(255)
								,@url varchar(50)='https://www.sourcepros.com/'
							SET @FinaleURL=@url +'Stages/submissiondetails/?selid='+rtrim(ltrim(str(@SelectionID))) +'&aid=3'
							--for cloud notification resume review on submission 
													
						INSERT INTO [dbo].CloudNotification
						 (IsSend,
						  UserID,
						  CandidateID,
						  CandidateName,
						  RequirementID,
						  RequirementCode,
						  NotificationRequestDateTime,
						  NotificationID,
						  NotificationOpenUrl
						 )

						 SELECT DISTINCT 0 AS IsSend,
							xx.UserId  UserId,
							CM.CandidateID,
							isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
							RM.RequirementID,
							RM.RequirementCode,
							@Time,
							14 AS NotificationID,
							@FinaleURL
					     FROM [dbo].Selection S WITH (NOLOCK)
						   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
						   INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID                         
						   INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						   CROSS APPLY
										  (
											 SELECT UT.TokenID,
												   UT.UserId
											 FROM UserTokenTxn UT WITH (NOLOCK)
												 INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
																				   AND um.IsActive = 1
																				   AND (RUT.TeamLead = UM.UserID
																						  OR 
																						  rut.AccountManager = UM.UserID)
										  ) xx
						   WHERE S.SelectionID = @SelectionID


					-- END Notification for Resume Review ---		

							   EXEC [dbo].[Usp_IU_SingleSelection]
								  3, -- Submission Action Id
								  @SelectionID;
				    END
			 END
		  ELSE
			 BEGIN
				EXEC [dbo].[Usp_IU_SingleSelection]
					 3, -- Submission Action Id
					 @SelectionID;
			 END
		  
		  
		   SELECT @SubmissionID;
             COMMIT TRAN;
             SET NOCOUNT OFF;
		   RETURN @SubmissionID
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             ROLLBACK TRAN;
         END CATCH;
     END;

GO

