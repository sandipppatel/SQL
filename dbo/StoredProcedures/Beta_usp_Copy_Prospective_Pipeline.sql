CREATE PROCEDURE [Beta_usp_Copy_Prospective_Pipeline]
	
/*
Author		:	Haresh Kyada
Created ON.	:	11/19/2018
Description :	Insert prospective,Submission master data from pipelined RTS copyto actual RTS stage				
Parameter	:	exec [Beta_usp_Copy_Prospective_Pipeline] 
					46065,14904,N'811441;,1081',1 
*/

@PipeLineReqID INT = 0,
@ActualReqID INT = 0,
@CandidateIDs VARCHAR(500) = NULL,
@CreatedOrModifiedBy INT = 0,
@CompanyID TINYINT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PipeLineReqID <> 0
                AND @CreatedOrModifiedBy <> 0)
                 BEGIN
                     DECLARE @minCan INT;
                     DECLARE @maxCan INT;
                     DECLARE @tblCandidate TABLE
                     (rowId       INT,
                      CandidateID INT
                     );
                     DECLARE @tblResult TABLE
                     (SelectionID   INT,
                      ProspectiveID INT,
                      SubmisionID   INT
                     );
                     INSERT INTO @tblCandidate
                            SELECT *
                            FROM DelimitedSplit8K(@CandidateIDs, ';')
                            WHERE Item <> 0;
                     DECLARE @ContractTypeID INT= 0,
						  @ProspectiveDistanceInMiles NUMERIC(9, 2)= 0, 
						  @Amount NUMERIC(9, 2)= 0, 
						  @PayRateID INT= 0, 
						  @Avaliability VARCHAR(100)= NULL, 
						  @Comments VARCHAR(1000)= NULL, 
						  @VendorID INT= 0, 
						  @SelectionID INT= 0, 
						  @CandidateID INT= 0, 
						  @ProsID INT= 0, 
						  @OldProspectiveID INT= 0, 
						  @SubID INT= 0, 
						  @OldSubmissionID INT= 0, 
						  @BillRateFromClient NUMERIC(9, 2)= 0, 
						  @PayRateToCandidate NUMERIC(9, 2)= 0, 
						  @PayRateTypeID INT= 0,
						 --,@SubmissionStatus      INT           = 0
						  @SubAvaliability VARCHAR(100)= NULL,
						  @ResumeID INT= NULL, 
						  @FedralID VARCHAR(15)= NULL, 
						  @IsReadyForBGCheck BIT= 0, 
						  @IsReadyForDrugTest BIT= 0, 
						  @IsRTS BIT= 0, 
						  @SubmissionComment VARCHAR(MAX)= NULL, 
						  @AccountManagerComment VARCHAR(MAX)= NULL,
						  @SubmissionUserID INT= 0;
					 SELECT @minCan = 1,
                            @maxCan = COUNT(rowid)
                     FROM @tblCandidate;
                     WHILE(@minCan <= @maxCan)
                         BEGIN
                             SELECT @CandidateID = CandidateID
                             FROM @tblCandidate
                             WHERE rowId = @minCan;
                             IF(@CandidateID <> 0)
                                 BEGIN
                                     --BEGIN TRANSACTION;
                                     SELECT @SelectionID = SelectionID
                                     FROM Selection
                                     WHERE RequirementID = @ActualReqID
                                           AND CandidateID = @CandidateID;
                                     DECLARE @MultipleSelectionID INT= 0;
                                     
									 SELECT @CreatedOrModifiedBy = ms.UserID
                                     FROM Selection s
                                          INNER JOIN MultipleSelection ms ON ms.SelectionID = s.SelectionID
                                     WHERE RequirementID = @PipeLineReqID
                                           AND CandidateID = @CandidateID
                                           AND ActionTaken = 1;
                                    
									 EXEC [dbo].[Beta_usp_IU_MultipleSelection]
                                          0,
                                          2, -- Prospective Action Id
                                          @CreatedOrModifiedBy,
                                          @SelectionID,
										  @CompanyID,
                                          @MultipleSelectionID OUTPUT;
                                     
									 SELECT @OldProspectiveID = psm.ProspectiveID,
                                            @ContractTypeID = psm.ContractTypeID,
                                            @ProspectiveDistanceInMiles = psm.ProspectiveDistanceInMiles,
                                            @Amount = psm.Amount,
                                            @PayRateID = psm.PayRateID,
                                            @Avaliability = psm.Availability,
                                            @Comments = psm.Comments,
                                            @VendorID = psv.VendorID,
                                            @CreatedOrModifiedBy = ms.UserID
                                     FROM Selection s
                                          INNER JOIN MultipleSelection ms ON ms.SelectionID = s.SelectionID
                                          INNER JOIN ProspectiveTXN ptxn ON ptxn.MultipleSelectionID = ms.MultipleSelectionID
                                          INNER JOIN ProspectiveMaster psm ON psm.ProspectiveID = ptxn.ProspectiveID
                                          LEFT JOIN ProspectiveVendor psv ON psv.ProspectiveID = psm.ProspectiveID
                                     WHERE RequirementID = @PipeLineReqID
                                           AND CandidateID = @CandidateID;
                                     IF(@OldProspectiveID <> 0)
                                         BEGIN
											DECLARE @tblProspectiveID table(IDs INT)
											INSERT INTO @tblProspectiveID
                                            EXEC Beta_usp_IU_Prospective
                                                  0, --@ProspectiveID       
                                                  @ContractTypeID,
                                                  @ProspectiveDistanceInMiles,
                                                  @Amount,
                                                  @PayRateID,
                                                  @Avaliability,
                                                  @Comments,
                                                  @VendorID,
                                                  @SelectionID,
                                                  @CreatedOrModifiedBy --@UserID   
												  ,@CompanyID
											select @ProsID=ids from @tblProspectiveID				         
                                             --BackgroundCheck
                                            IF(@ProsID <> 0)
												BEGIN
													INSERT INTO [dbo].CandidateBackGroundCheck
                                                    (CandidateID,
                                                    BackGroundCheckDocument,
                                                    [FileName],
                                                    FileExtension,
                                                    FileType,
                                                    CreatedDate,
                                                    ProspectiveID,
													CompanyID
                                                    )
													SELECT @CandidateID,
														BackGroundCheckDocument,
														[FileName],
														FileExtension,
														FileType,
														GETDATE(),
														@ProsID,
														@CompanyID
													FROM CandidateBackGroundCheck
													WHERE ProspectiveID = @OldProspectiveID;
                                                    
													SELECT @OldSubmissionID = stxn.SubmissionID,
                                                            @BillRateFromClient = sm.BillRateFromClient,
                                                            @PayRateToCandidate = sm.PayRateToCandidate,
                                                            @PayRateTypeID = sm.PayRateTypeID,
                                                            @SubAvaliability = sm.Availability,
                                                            @ResumeID = sm.ResumeID,
                                                            @FedralID = sm.FederalID,
                                                            @IsReadyForBGCheck = sm.IsReadyForBackgroundCheck,
                                                            @IsReadyForDrugTest = sm.IsReadyForDrugTest,
                                                            @IsRTS = sm.IsRTS,
                                                            @SubmissionComment = @SubmissionComment,
                                                            @AccountManagerComment = samc.AccountManagerComment,
                                                            @CreatedOrModifiedBy = Ms.UserID,
															@SubmissionUserID =isnull(SUser.UserId,@CreatedOrModifiedBy)
                                                     FROM Selection s
                                                          INNER JOIN MultipleSelection ms ON ms.SelectionID = s.SelectionID
                                                          INNER JOIN SubmissionTXN stxn ON stxn.MultipleSelectionID = ms.MultipleSelectionID
                                                          INNER JOIN SubmissionMaster sm ON sm.SubmissionID = stxn.SubmissionID
                                                          LEFT JOIN SubmissionComment sc ON sm.SubmissionID = sc.SubmissionID
														  LEFT JOIN SubmissionByUser SUser ON SUser.submissionId = sc.SubmissionID
                                                          LEFT JOIN SubmissionAccountManagerComment samc ON sm.SubmissionID = samc.SubmissionID
                                                     WHERE RequirementID = @PipeLineReqID
                                                           AND CandidateID = @CandidateID;

                                                     --Submission 
													 DECLARE @SubmittedResume CandidateSubmittedResumeType
                                                     IF(@OldSubmissionID <> 0)
                                                         BEGIN
															 DECLARE @tblSubmisisonID table(IDs INT)
															 INSERT INTO @tblSubmisisonID
                                                             EXEC  Beta_usp_IU_Submission
                                                                  0, --@SubmissionID        
                                                                  @BillRateFromClient,
                                                                  @PayRateToCandidate,
                                                                  @PayRateTypeID,
                                                                  1, --,@SubmissionStatus=Pending    
                                                                  @SubAvaliability,                                                                  
                                                                  @FedralID,
                                                                  @SubmissionComment,                                                                  
																  @IsReadyForBGCheck,
                                                                  @IsReadyForDrugTest,
                                                                  @IsRTS,
                                                                  0, --@IsSubmitted
																  0, -- is ready for 401k
																  0, --ready to submit notification
																  @SubmissionUserID,
																  @SelectionID,
																  @CandidateID,
                                                                  @CreatedOrModifiedBy,
                                                                  @CompanyID
																SELECT @SubID=IDs from @tblSubmisisonID																
																IF(@SubID <> 0)
																	BEGIN
																		INSERT INTO [dbo].IntensityDetailSelection
																		(
																		SelectionID,
																		IntensityMasterID,
																		UserID,
																		ResumeStatus,
																		IntensityComment,
																		CommentDate,
																		CommentBy,
																		CompanyID
																		)
																		SELECT @SelectionID,null,@CreatedOrModifiedBy,5,NULL,GETDATE(),@CreatedOrModifiedBy,@CompanyID

																		INSERT INTO @tblResult
																		(SelectionID,
																		ProspectiveID,
																		SubmisionID
																		)
																		VALUES
																		(@SelectionID,
																		@ProsID,
																		@SubID
																		);
																	END;
                                                         END;
                                                 END;
                                         END;
                                     --COMMIT TRANSACTION;
                                 END;
                             SET @minCan = @minCan + 1;
                         END;
                     
                 END;
				SELECT *
                     FROM @tblResult;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

