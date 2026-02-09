CREATE PROCEDURE [Usp_CandidateMatches_MovePipeline_To_ActualRequirement] 
/*
Author		: Haresh
Created On	: 27/11/2016
Description	: Move Pipeline Requirement Candidate to actual Requirement in ReadyToSubmit Stages
Parameters	: 
			EXEC  [dbo].[Usp_CandidateMatches_MovePipeline_To_ActualRequirement]
				@PipelineRequirementID=33640,
				@RequirementID=33624
*/
	@PipelineRequirementID INT = NULL
	,@RequirementID INT = NULL
	

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF (@PipelineRequirementID IS NOT NULL OR @PipelineRequirementID<>0)
			AND @RequirementID IS NOT NULL OR @RequirementID<>0
			BEGIN
				
				CREATE TABLE #TempSelection(RowID int identity,
					SelectionID INT,
					SingleSelectionID INT,
					MultipleSelectionID INT,
					SubmissionID INT,
					RequirementID INT)
			
				
				INSERT INTO #TempSelection
					SELECT S.SelectionID,ss.SingleSelectionID,Ms.MultipleSelectionID,st.SubmissionID,@RequirementID FROM Selection s WITH(NOLOCK) 
						INNER JOIN SingleSelection ss WITH(NOLOCK) ON  ss.SelectionID=s.SelectionID
						INNER JOIN MultipleSelection ms WITH(NOLOCK) ON  ms.SelectionID=s.SelectionID
						INNER JOIN SubmissionTXN st WITH(NOLOCK) ON  st.MultipleSelectionID=ms.MultipleSelectionID
						LEFT JOIN SubmissionConfirmedDetail  SD WITH(NOLOCK) ON sd.SelectionID=s.SelectionID
					WHERE s.RequirementID=@PipelineRequirementID and ms.ActionTaken=3
						AND NOT EXISTS(SELECT candidateID FROM Selection   si WHERE si.CandidateID=s.CandidateID and  requirementID=@RequirementID)

				DECLARE @Min INT =1
				DECLARE @Max INT =0
				SELECT @Max=COUNT(0) FROM #TempSelection
				
				WHILE(@Min<=@Max)
					BEGIN
					
					DECLARE @SelectionID INT 
					DECLARE @MultipleSelectionID INT 
					DECLARE @SubmissionID INT 

					BEGIN TRANSACTION
						INSERT INTO Selection(CandidateID,PriorityID,RequirementID,SelectionDate)
							SELECT candidateID,PriorityID,@RequirementID,GETDATE()
							FROM Selection S WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SelectionID=S.SelectionID
							WHERE TS.RowID=@Min
						SET @SelectionID = IDENT_CURRENT('Selection')


						INSERT INTO SubmissionConfirmedDetail(SelectionID,JoiningTimeText,IsConfirmationReceived,ConfRcvDetail,
								IsReferenceReceived,RefRcvDetail,Nationality,IsCrimeAdmitted,CrimeDetail,ReasonForChange,IsSubmittedIn3MonthsForClient,SubmissionDetail,
								IsGraduate,EducationDetail,CanProvideEducationProof,AnyOtherInterviewOrJobOffer,Transportation,DeviceConfirmation,DressCode,ManufacturingEnvironment,Attendance,Keypoints)
						SELECT @SelectionID,JoiningTimeText,IsConfirmationReceived,ConfRcvDetail,
								IsReferenceReceived,RefRcvDetail,Nationality,IsCrimeAdmitted,CrimeDetail,ReasonForChange,IsSubmittedIn3MonthsForClient,SubmissionDetail,
								IsGraduate,EducationDetail,CanProvideEducationProof,AnyOtherInterviewOrJobOffer,Transportation,DeviceConfirmation,DressCode,ManufacturingEnvironment,Attendance,Keypoints
							FROM SubmissionConfirmedDetail S WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SelectionID=S.SelectionID
							WHERE TS.RowID=@Min
						
						INSERT INTO SingleSelection(SelectionID,ActionID)
							SELECT @SelectionID,ActionID
							FROM SingleSelection SS WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SingleSelectionID=Ss.SingleSelectionID
							WHERE TS.RowID=@Min
					
						INSERT INTO MultipleSelection(ActionTaken,ActionTakenDate,UserID,SelectionID,CreationDate)
							SELECT ActionTaken,ActionTakenDate,UserID,@SelectionID,GETDATE()
							FROM MultipleSelection MS WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.MultipleSelectionID=MS.MultipleSelectionID
							WHERE TS.RowID=@Min
						SET @MultipleSelectionID = IDENT_CURRENT('MultipleSelection')

						INSERT INTO SubmissionMaster(BillRateFromClient,PayRateToCandidate,PayRateTypeID,
							SubmissionStatus,[Availability],ResumeID,FederalID,IsReadyForBackgroundCheck,IsReadyForDrugTest,IsRTS)
						SELECT RT.BillRateFromClient,RT.PayRateToCandidate,RT.PayRateTypeID
							,SM.SubmissionStatus,sm.[Availability],SM.ResumeID,sm.FederalID,sm.IsReadyForBackgroundCheck,sm.IsReadyForDrugTest,sm.IsRTS
						FROM SubmissionMaster SM WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SubmissionID=SM.SubmissionID
							INNER JOIN Selection S on S.SelectionID=TS.SelectionID
							INNER JOIN RequirementRate RT on RT.RequirementID=TS.RequirementID
							WHERE TS.RowID=@Min
						SET @SubmissionID = IDENT_CURRENT('SubmissionMaster')

						INSERT INTO SubmissionTXN(MultipleSelectionID,SubmissionID)
						SELECT @MultipleSelectionID,@SubmissionID

						INSERT INTO SubmissionComment(SubmissionID,SubmissionComment)
						SELECT @SubmissionID,SC.SubmissionComment
							FROM SubmissionComment SC WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SubmissionID=SC.SubmissionID
							WHERE TS.RowID=@Min
						
						INSERT INTO SubmissionAccountManagerComment(SubmissionID,AccountManagerComment)
						SELECT @SubmissionID,SAMC.AccountManagerComment
							FROM SubmissionAccountManagerComment SAMC WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SubmissionID=SAMC.SubmissionID
							WHERE TS.RowID=@Min

						INSERT INTO SubmissionByUser(UserId,submissionId,SubmissionDate,IsSubmitted)
						SELECT SU.UserId,@SubmissionID,GETDATE(),su.IsSubmitted
							FROM SubmissionByUser SU WITH(NOLOCK) 
							INNER JOIN #TempSelection TS ON TS.SubmissionID=SU.SubmissionID
							WHERE TS.RowID=@Min

						COMMIT TRANSACTION
						SET @Min=@Min+1
					END
			END

			DROP TABLE #TempSelection
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

