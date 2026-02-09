

CREATE PROCEDURE [dbo].[Beta_usp_IU_MergeCandidate] 
--======================================================
--	Author		: Ravisha Joshi
--	Updated On	: 11 Mar 2024
--	Description	: Fetch Basic Details for Duplicate Candidates
--	Parameters	: 
/*			 @CandidateId	INT	= 0,
			 @MergeCandidateIds	INT  = 0,
			 @CreatedOrModifiedBy	INT  = 0

		  Exec  : [Beta_usp_IU_MergeCandidate] 1, '2,3', 2424 

--==================================================================*/
/*        
Change History ----------------------------------------------------------------------------        
SrNo.				Changed by        Changed Date                           Desc.        
1                  Srishti Gaur       2-July-2024                    for merge communication   
*/ 
 @CandidateId	INT	= 0,
 @MergeCandidateIds	VARCHAR(100)  = 0,
 @CreatedOrModifiedBy	INT  = 0
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON;		
			BEGIN TRANSACTION

			IF OBJECT_ID('tempdb..#MergedCandidate') IS NOT NULL
  				BEGIN
  					DROP TABLE #MergedCandidate
  				END  

  			CREATE TABLE #MergedCandidate(CandidateID INT)			

			IF(@MergeCandidateIds IS NOT NULL AND @MergeCandidateIds <> '')
			BEGIN
				INSERT INTO #MergedCandidate 
				SELECT CASE WHEN data IS NOT NULL AND data <> '' THEN data ELSE NULL END
				 FROM dbo.Split(@MergeCandidateIds,',')
			END		

  			IF EXISTS (SELECT DISTINCT CandidateID FROM #MergedCandidate)
			BEGIN
				
				INSERT INTO [dbo].[CandidateMergeTxn]
						   ([CandidateID]
						   ,[MergedCandidateID]
						   ,[IsActive]
						   ,[CreatedBy]
						   ,[CreatedDate])
					 SELECT
						   @CandidateID
						   ,CandidateID
						   ,1
						   ,@CreatedOrModifiedBy
						   ,GETDATE()
					FROM #MergedCandidate				
				DECLARE @CandidateMergeTxnID INT = IDENT_CURRENT('CandidateMergeTxn')
			--save details in selectionCandidatelogTxn table before updating in Selection table
				DECLARE @OldCandidate INT

				-- Get the first CandidateID from #MergedCandidate
				SELECT TOP 1 @OldCandidate = CandidateID
				FROM #MergedCandidate

				-- Loop until all candidates are processed
				WHILE @@ROWCOUNT > 0
				BEGIN				
					--add candidateid in candidateflag
					IF NOT EXISTS(SELECT 1 FROM CandidateFlag WITH(NOLOCK) WHERE Candidateid = @OldCandidate AND FlagID = 11)
					BEGIN
						INSERT INTO [dbo].[CandidateFlag]
							   ([CandidateID]
							   ,[FlagID]
							   ,[Comment]
							   ,[UserId]
							   ,[CreatedDate]
							   ,[CompanyID]
							   ,[LinkID])
						 VALUES
							   (@OldCandidate
							   ,11
							   ,'Merged with another candidate with email '+ (SELECT TOP 1 Email FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateId)
							   ,@CreatedOrModifiedBy
							   ,GETDATE()
							   ,1
							   ,NULL)
					END
					
					-- for merge communication
   						BEGIN TRANSACTION
    					IF EXISTS(Select 1 from EmailToCandidateTxn WITH(NOLOCK) Where CandidateID = @OldCandidate)
    					BEGIN
      						UPDATE EmailToCandidateTxn SET CandidateID = @CandidateId Where CandidateID = @OldCandidate
    					END
    					IF EXISTS(Select 1 from [dbo].[EmailReceiveFromSvcCandidate] WITH(NOLOCK) Where CandidateID = @OldCandidate)
    					BEGIN
      						UPDATE [dbo].[EmailReceiveFromSvcCandidate] SET CandidateID = @CandidateId Where CandidateID = @OldCandidate
    					END
    					IF EXISTS(Select 1 from CandidateCallConversationTxn WITH(NOLOCK) Where CandidateID = @OldCandidate)
    					BEGIN
      						UPDATE CandidateCallConversationTxn SET CandidateID = @CandidateId Where CandidateID = @OldCandidate
    					END
    					IF EXISTS(Select 1 from SMSMaster WITH(NOLOCK) Where CandidateID = @OldCandidate)
    					BEGIN
      						UPDATE SMSMaster SET CandidateID = @CandidateId Where CandidateID = @OldCandidate
    					END

  						--Select 'Call Log -> Email/Call/SMS'
  						COMMIT TRANSACTION
					
					--update Selection table
					IF EXISTS (SELECT 1 FROM Selection WITH (NOLOCK) WHERE CandidateID = @OldCandidate)
					BEGIN
						
						IF OBJECT_ID('tempdb..#CandidateReq') IS NOT NULL
  						BEGIN
  							DROP TABLE #CandidateReq
  						END  
				
						CREATE TABLE #CandidateReq(RequirementID INT,ActionID INT)

						IF EXISTS(SELECT 1 FROM Selection S WITH(NOLOCK)
								INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
								WHERE CandidateID = @CandidateID )
						BEGIN
							INSERT INTO #CandidateReq
							SELECT S.RequirementID, SS.ActionID
							FROM Selection S WITH(NOLOCK) 
							INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
									 WHERE CandidateID = @CandidateID 
						END
						
						IF EXISTS (SELECT 1 FROM #CandidateReq)
						BEGIN
							DECLARE @RequirementID INT,@ActionID INT

							SELECT TOP 1 @RequirementID = RequirementID, @ActionID = ActionID FROM #CandidateReq 
							
							WHILE @@ROWCOUNT > 0
							BEGIN
								DECLARE @SelectionID INT, @ProspectiveID INT  = 0 
								--if both the candidates exits for same requirement
								--if old candidate has stage less than equal to new candidate
								--then we delete old data								
								IF EXISTS(SELECT 1 FROM Selection S WITH (NOLOCK) 
											INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
											 WHERE CandidateID = @OldCandidate AND S.RequirementID = @RequirementID
												AND SS.ActionID <= @ActionID)						
								BEGIN
									SET @SelectionID = (SELECT SelectionID FROM Selection WITH(NOLOCK) WHERE CandidateID = @OldCandidate AND RequirementID = @RequirementID)
									
									--delete from prospective tables
									IF EXISTS(SELECT 1 FROM ProspectiveTXN WITH(NOLOCK) WHERE MultipleSelectionID in (
										Select MultipleSelectionID FROM MultipleSelection WITH(NOLOCK) WHERE  
											SelectionID = @selectionID ))
									BEGIN
										
										SELECT @ProspectiveID  =  ProspectiveID FROM ProspectiveTXN WITH(NOLOCK) WHERE MultipleSelectionID in (
										Select MultipleSelectionID FROM MultipleSelection WITH(NOLOCK) WHERE  
											SelectionID = @selectionID )

										INSERT INTO ProspectiveVendorLog
													(ProspectiveVendorID
													,ProspectiveID
													,VendorID
													,CompanyID
													,LinkID)
											SELECT ProspectiveVendorID,
													ProspectiveID,
													VendorID,
													CompanyID,
													LinkID													
											FROM ProspectiveVendor WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID
										
										INSERT INTO ProspectiveTXNLog
													(ProspectiveTXNID
													,MultipleSelectionID
													,ProspectiveID
													,CompanyID
													,LinkID)
											SELECT ProspectiveTXNID,
													MultipleSelectionID,
													ProspectiveID,
													CompanyID,
													LinkID 
											FROM ProspectiveTXN WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID

										INSERT INTO ProspectiveMasterLog
													(ProspectiveID
													,ContractTypeID
													,ProspectiveDistanceInMiles
													,Amount
													,PayRateID
													,Availability
													,Comments
													,CompanyID
													,LinkID)
											SELECT ProspectiveID,
													ContractTypeID,
													ProspectiveDistanceInMiles,
													Amount,
													PayRateID,
													Availability,
													Comments,
													CompanyID,
													LinkID 
											FROM ProspectiveMaster WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID

										DELETE FROM [ProspectiveVendor]  WHERE @ProspectiveID  =  ProspectiveID
										DELETE FROM ProspectiveTXN WHERE @ProspectiveID  =  ProspectiveID
										DELETE FROM ProspectiveMaster  WHERE @ProspectiveID  =  ProspectiveID
									END

									--store data in Log before delete
									INSERT INTO IntensityDetailSelectionLog
												(IntensityDetailID
												,SelectionID
												,IntensityMasterID
												,UserID
												,ResumeStatus
												,IntensityComment
												,CommentDate
												,CommentBy
												,CompanyID
												,LinkID)
										SELECT IntensityDetailID,
												SelectionID,
												IntensityMasterID,
												UserID,
												ResumeStatus,
												IntensityComment,
												CommentDate,
												CommentBy,
												CompanyID,
												LinkID 
										FROM IntensityDetailSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO SelectionResumeTxnLog
												(SelectionResumeTxnID
												,SelectionID
												,ResumeID
												,LinkID)
										SELECT SelectionResumeTxnID,
												SelectionID,
												ResumeID,
												LinkID 
										FROM SelectionResumeTxn WITH (NOLOCK) 
										WHERE   SelectionID   = @selectionID

									INSERT INTO SelectionUserLogTxnLog
												(SelectionUserLogTxnID
												,SelectionID
												,UserID
												,ActionID
												,HiringStatusID
												,ActionTakenDate
												,CompanyID
												,LinkID)
										SELECT SelectionUserLogTxnID,
												SelectionID,
												UserID,
												ActionID,
												HiringStatusID,
												ActionTakenDate,
												CompanyID,
												LinkID 
										FROM SelectionUserLogTxn WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO MultipleSelectionLog
												(MultipleSelectionID
												,ActionTaken
												,ActionTakenDate
												,UserID
												,SelectionID
												,CreationDate
												,CompanyID
												,LinkID)
										SELECT MultipleSelectionID,
												ActionTaken,
												ActionTakenDate,
												UserID,
												SelectionID,
												CreationDate,
												CompanyID,
												LinkID 
										FROM MultipleSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID
		
									INSERT INTO SingleSelectionLog	
												(SingleSelectionID
												,SelectionID
												,ActionID
												,CompanyID
												,LinkID)									
										SELECT SingleSelectionID,
												SelectionID,
												ActionID,
												CompanyID,
												LinkID 
										FROM SingleSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO SubmissionConfirmedDetailLog 
												(SubmissionConfirmedDetailID
												,SelectionID
												,JoiningTimeText
												,IsConfirmationReceived
												,ConfRcvDetail
												,IsReferenceReceived
												,RefRcvDetail
												,Nationality
												,IsCrimeAdmitted
												,CrimeDetail
												,ReasonForChange
												,IsSubmittedIn3MonthsForClient
												,SubmissionDetail
												,IsGraduate
												,EducationDetail
												,CanProvideEducationProof
												,AnyOtherInterviewOrJobOffer
												,Transportation
												,DeviceConfirmation
												,DressCode
												,ManufacturingEnvironment
												,Attendance
												,Keypoints
												,CompanyID
												,LinkID)
										SELECT SubmissionConfirmedDetailID,
												SelectionID,
												JoiningTimeText,
												IsConfirmationReceived,
												ConfRcvDetail,
												IsReferenceReceived,
												RefRcvDetail,
												Nationality,
												IsCrimeAdmitted,
												CrimeDetail,
												ReasonForChange,
												IsSubmittedIn3MonthsForClient,
												SubmissionDetail,
												IsGraduate,
												EducationDetail,
												CanProvideEducationProof,
												AnyOtherInterviewOrJobOffer,
												Transportation,
												DeviceConfirmation,
												DressCode,
												ManufacturingEnvironment,
												Attendance,
												Keypoints,
												CompanyID,
												LinkID 
										FROM SubmissionConfirmedDetail WITH(NOLOCK) 
										WHERE SelectionID  = @selectionID

									INSERT INTO [dbo].[SelectionCandidateLogTxn]
											   ([SelectionID]
											   ,[OldCandidateID]
											   ,[CandidateMergeTxnID]
											   ,[CreatedBy]
											   ,[CreatedDate]
											   ,[LinkID])
										VALUES (@SelectionID
											   ,@OldCandidate
											   ,@CandidateMergeTxnID
											   ,@CreatedOrModifiedBy
											   ,GETDATE()
											   ,NULL)

									--delete from other tables that have selectionid as foreign key
									DELETE from IntensityDetailSelection   WHERE   SelectionID  = @selectionID
									DELETE from SelectionResumeTxn   WHERE   SelectionID   = @selectionID
									DELETE from SelectionUserLogTxn   WHERE   SelectionID  = @selectionID
									DELETE from MultipleSelection   WHERE   SelectionID  = @selectionID
									DELETE from SingleSelection   WHERE   SelectionID  = @selectionID
									DELETE FROM SubmissionConfirmedDetail WHERE SelectionID  = @selectionID
									
									--delete data from Selection
									DELETE from Selection   WHERE  SelectionID  = @selectionID	
								END
								--if old candidate has stage more than new candidate
								--then we delete new candidate data and replace old candidateid with new candidateid
								ELSE IF EXISTS(SELECT 1 FROM Selection S WITH (NOLOCK) 
											INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
											 WHERE CandidateID = @OldCandidate AND S.RequirementID = @RequirementID
												AND SS.ActionID > @ActionID)	
								BEGIN
																		
									SET @SelectionID = (SELECT SelectionID FROM Selection WITH(NOLOCK) WHERE CandidateID = @CandidateID AND RequirementID = @RequirementID)
									
									--delete from prospective tables
									IF EXISTS(SELECT 1 FROM ProspectiveTXN WITH(NOLOCK) WHERE MultipleSelectionID in (
										Select MultipleSelectionID FROM MultipleSelection WITH(NOLOCK) WHERE  
											SelectionID = @selectionID ))
									BEGIN
										SELECT @ProspectiveID  =  ProspectiveID FROM ProspectiveTXN WITH(NOLOCK) WHERE MultipleSelectionID in (
										Select MultipleSelectionID FROM MultipleSelection WITH(NOLOCK) WHERE  
											SelectionID = @selectionID )

										INSERT INTO ProspectiveVendorLog
											SELECT ProspectiveVendorID,
													ProspectiveID,
													VendorID,
													CompanyID,
													LinkID 
											FROM ProspectiveVendor WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID

										INSERT INTO ProspectiveTXNLog
											SELECT ProspectiveTXNID,
													MultipleSelectionID,
													ProspectiveID,
													CompanyID,
													LinkID 
											FROM ProspectiveTXN WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID
				
										INSERT INTO ProspectiveMasterLog
											SELECT ProspectiveID,
													ContractTypeID,
													ProspectiveDistanceInMiles,
													Amount,
													PayRateID,
													Availability,
													Comments,
													CompanyID,
													LinkID 
											FROM ProspectiveMaster WITH (NOLOCK) 
											WHERE @ProspectiveID  =  ProspectiveID

										DELETE FROM [ProspectiveVendor] WHERE @ProspectiveID  =  ProspectiveID
										DELETE FROM ProspectiveTXN WHERE @ProspectiveID  =  ProspectiveID
										DELETE FROM ProspectiveMaster WHERE @ProspectiveID  =  ProspectiveID
									END

									--store data in Log before delete
									INSERT INTO IntensityDetailSelectionLog
												(IntensityDetailID
												,SelectionID
												,IntensityMasterID
												,UserID
												,ResumeStatus
												,IntensityComment
												,CommentDate
												,CommentBy
												,CompanyID
												,LinkID)
										SELECT IntensityDetailID,
												SelectionID,
												IntensityMasterID,
												UserID,
												ResumeStatus,
												IntensityComment,
												CommentDate,
												CommentBy,
												CompanyID,
												LinkID 
										FROM IntensityDetailSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO SelectionResumeTxnLog
												(SelectionResumeTxnID
												,SelectionID
												,ResumeID
												,LinkID)
										SELECT SelectionResumeTxnID,
												SelectionID,
												ResumeID,
												LinkID 
										FROM SelectionResumeTxn WITH (NOLOCK) 
										WHERE   SelectionID   = @selectionID

									INSERT INTO SelectionUserLogTxnLog
												(SelectionUserLogTxnID
												,SelectionID
												,UserID
												,ActionID
												,HiringStatusID
												,ActionTakenDate
												,CompanyID
												,LinkID)
										SELECT SelectionUserLogTxnID,
												SelectionID,
												UserID,
												ActionID,
												HiringStatusID,
												ActionTakenDate,
												CompanyID,
												LinkID 
										FROM SelectionUserLogTxn WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO MultipleSelectionLog
												(MultipleSelectionID
												,ActionTaken
												,ActionTakenDate
												,UserID
												,SelectionID
												,CreationDate
												,CompanyID
												,LinkID)
										SELECT MultipleSelectionID,
												ActionTaken,
												ActionTakenDate,
												UserID,
												SelectionID,
												CreationDate,
												CompanyID,
												LinkID 
										FROM MultipleSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID
		
									INSERT INTO SingleSelectionLog	
												(SingleSelectionID
												,SelectionID
												,ActionID
												,CompanyID
												,LinkID)									
										SELECT SingleSelectionID,
												SelectionID,
												ActionID,
												CompanyID,
												LinkID 
										FROM SingleSelection WITH (NOLOCK) 
										WHERE   SelectionID  = @selectionID

									INSERT INTO SubmissionConfirmedDetailLog 
												(SubmissionConfirmedDetailID
												,SelectionID
												,JoiningTimeText
												,IsConfirmationReceived
												,ConfRcvDetail
												,IsReferenceReceived
												,RefRcvDetail
												,Nationality
												,IsCrimeAdmitted
												,CrimeDetail
												,ReasonForChange
												,IsSubmittedIn3MonthsForClient
												,SubmissionDetail
												,IsGraduate
												,EducationDetail
												,CanProvideEducationProof
												,AnyOtherInterviewOrJobOffer
												,Transportation
												,DeviceConfirmation
												,DressCode
												,ManufacturingEnvironment
												,Attendance
												,Keypoints
												,CompanyID
												,LinkID)
										SELECT SubmissionConfirmedDetailID,
												SelectionID,
												JoiningTimeText,
												IsConfirmationReceived,
												ConfRcvDetail,
												IsReferenceReceived,
												RefRcvDetail,
												Nationality,
												IsCrimeAdmitted,
												CrimeDetail,
												ReasonForChange,
												IsSubmittedIn3MonthsForClient,
												SubmissionDetail,
												IsGraduate,
												EducationDetail,
												CanProvideEducationProof,
												AnyOtherInterviewOrJobOffer,
												Transportation,
												DeviceConfirmation,
												DressCode,
												ManufacturingEnvironment,
												Attendance,
												Keypoints,
												CompanyID,
												LinkID 
										FROM SubmissionConfirmedDetail WITH(NOLOCK) 
										WHERE SelectionID  = @selectionID

									INSERT INTO [dbo].[SelectionCandidateLogTxn]
											([SelectionID]
											,[OldCandidateID]
											,[CandidateMergeTxnID]
											,[CreatedBy]
											,[CreatedDate]
											,[LinkID])
									VALUES (@SelectionID
											,@CandidateId
											,@CandidateMergeTxnID
											,@CreatedOrModifiedBy
											,GETDATE()
											,NULL)

									--delete from other tables that have selectionid as foreign key
									DELETE from IntensityDetailSelection   WHERE   SelectionID  = @selectionID
									DELETE from SelectionResumeTxn   WHERE   SelectionID   = @selectionID
									DELETE from SelectionUserLogTxn   WHERE   SelectionID  = @selectionID
									DELETE from MultipleSelection   WHERE   SelectionID  = @selectionID
									DELETE from SingleSelection   WHERE   SelectionID  = @selectionID
									DELETE FROM SubmissionConfirmedDetail WHERE SelectionID  = @selectionID
									
									--delete data from Selection
									DELETE from Selection   WHERE  SelectionID  = @selectionID
																		
									SELECT @SelectionID = SelectionID 
									FROM Selection WITH(NOLOCK) 
									WHERE CandidateID = @OldCandidate and RequirementID = @RequirementID

									INSERT INTO [dbo].[SelectionCandidateLogTxn]
											([SelectionID]
											,[OldCandidateID]
											,[CandidateMergeTxnID]
											,[CreatedBy]
											,[CreatedDate]
											,[LinkID])
									VALUES (@SelectionID
											,@OldCandidate
											,@CandidateMergeTxnID
											,@CreatedOrModifiedBy
											,GETDATE()
											,NULL)
									
									UPDATE Selection
									   SET CandidateID = @CandidateId
									 WHERE CandidateID = @OldCandidate and RequirementID = @RequirementID
								END	
								
								DELETE FROM #CandidateReq WHERE RequirementID = @RequirementID
								SELECT TOP 1 @RequirementID = RequirementID,@ActionID = ActionID FROM #CandidateReq	
							END								
						END						
						
						IF EXISTS (SELECT 1 FROM Selection WITH (NOLOCK) WHERE CandidateID = @OldCandidate)
						BEGIN
							IF OBJECT_ID('tempdb..#SelectionList') IS NOT NULL
							BEGIN
								DROP TABLE #SelectionList
							END

							CREATE TABLE #SelectionList (SelectionID INT)

							INSERT INTO #SelectionList
							SELECT SelectionID
							FROM Selection WITH (NOLOCK)
							WHERE CandidateID = @OldCandidate

							INSERT INTO [dbo].[SelectionCandidateLogTxn]
										([SelectionID]
										,[OldCandidateID]
										,[CandidateMergeTxnID]
										,[CreatedBy]
										,[CreatedDate]
										,[LinkID])
								SELECT SelectionID
									   ,@OldCandidate
									   ,@CandidateMergeTxnID
									   ,@CreatedOrModifiedBy
									   ,GETDATE()
									   ,NULL
								  FROM #SelectionList								

							UPDATE Selection
							   SET CandidateID = @CandidateId
							 WHERE CandidateID = @OldCandidate	
						END
					END

					IF EXISTS (SELECT 1 FROM EmploymentMaster WITH (NOLOCK) WHERE CandidateID = @OldCandidate)
					BEGIN
						IF OBJECT_ID('tempdb..#EMList') IS NOT NULL
						BEGIN
							DROP TABLE #EMList
						END

						CREATE TABLE #EMList (EmploymentMasterID INT)

						INSERT INTO #EMList
						SELECT EmploymentMasterID
						FROM EmploymentMaster WITH (NOLOCK)
						WHERE CandidateID = @OldCandidate
												
						INSERT INTO [dbo].[EmploymentMasterCandidateLogTxn]
								   ([EmploymentMasterID]
								   ,[OldCandidateID]
								   ,[CandidateMergeTxnID]
								   ,[CreatedBy]
								   ,[CreatedDate]
								   ,[LinkID])
							SELECT EmploymentMasterID
								   ,@OldCandidate
								   ,@CandidateMergeTxnID
								   ,@CreatedOrModifiedBy
								   ,GETDATE()
								   ,NULL
							  FROM #EMList

						UPDATE EmploymentMaster
						   SET CandidateID = @CandidateId
						 WHERE CandidateID = @OldCandidate
					END

					-- Get the next CandidateID from #MergedCandidate
					DELETE  FROM #MergedCandidate where CandidateID = @OldCandidate
					SELECT TOP 1 @OldCandidate = CandidateID
					FROM #MergedCandidate
				END

			END
			
			DROP TABLE #MergedCandidate		
			SELECT 1

			COMMIT TRANSACTION
			SET NOCOUNT OFF;
		END
	END TRY

	BEGIN CATCH
		ROLLBACK TRANSACTION
		EXEC uspErrorHandling		
		 
		IF OBJECT_ID('tempdb..#MergedCandidate') IS NOT NULL
		BEGIN
			DROP TABLE #MergedCandidate
		END
		IF OBJECT_ID('tempdb..#SelectionList') IS NOT NULL
		BEGIN
			DROP TABLE #SelectionList
		END
		IF OBJECT_ID('tempdb..#EMList') IS NOT NULL
		BEGIN
			DROP TABLE #EMList
		END 
		
	END CATCH;
END

GO

