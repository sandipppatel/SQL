

CREATE PROCEDURE [usp_Get_Submission]
	/*
Author		:	Nehal
Created ON.	:	01/11/2016
Description :	usp_Get_Submission
				Task 1467
Parameter	:	exec [usp_Get_Submission] 0,5072897
					--Will provide you param soon   
*/
	@SubmissionID INT = 0
	,@SelectionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @OpenSlotOver INT = 0
		DECLARE @CallConfirm BIT = 0
		DECLARE @CandidateID INT = 0
		DECLARE @RequirementID INT = 0
		DECLARE @cache TABLE (CountCol INT NOT NULL)
		DECLARE @IsPipelineReq BIT = 0
		DECLARE @SubmissionForAM BIT = 0

		--Added By Nikita(for moving candidate back to submission)
		IF (
				@SubmissionID = 0
				AND @SelectionID <> 0
				)
		BEGIN
			SELECT @SubmissionID = stxn.SubmissionID
			FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = Ms.MultipleSelectionID
			WHERE S.SelectionID = @SelectionID
		END

		-- Need to include Submission Resume also if needed	
		IF (@SubmissionID <> 0)
		BEGIN
			SELECT @CandidateID = CandidateID
				,@RequirementID = RequirementID
			FROM Selection WITH (NOLOCK)
			WHERE SelectionID = @SelectionID

			IF (
					@CandidateID <> 0
					AND @RequirementID <> 0
					)
			BEGIN
				--CHECK CALL CONFIRM
				IF EXISTS (
						SELECT 1
						FROM CandidateCallConversationTxn CCT WITH (NOLOCK)
						INNER JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID = CCT.CallConversationID
						WHERE CandidateID = @CandidateID
							AND RequirementID = @RequirementID
							AND CC.TemplateID = 18
						)
				BEGIN
					SET @CallConfirm = 1
				END

				--CHECK Submission For AM
				IF EXISTS (
						SELECT 1
						FROM CandidateCallConversationTxn CCT WITH (NOLOCK)
						INNER JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID = CCT.CallConversationID
						WHERE CandidateID = @CandidateID
							AND RequirementID = @RequirementID
							AND CC.TemplateID = 55
						)
				BEGIN
					SET @SubmissionForAM = 1
				END
			END

			IF (@RequirementID <> 0)
			BEGIN
				INSERT @cache
				EXECUTE Usp_Requirement_CheckSubmission @RequirementID

				SELECT @OpenSlotOver = CountCol
				FROM @cache

				IF EXISTS (
						SELECT 1
						FROM RequirementPipelineTxn WITH (NOLOCK)
						WHERE PipeLinedRequirementID = @RequirementID
						)
				BEGIN
					SET @IsPipelineReq = 1
				END
				ELSE
					SET @IsPipelineReq = 0
			END

			SELECT SM.SubmissionID
				,SM.BillRateFromClient
				,SM.PayRateToCandidate
				,SM.PayRateTypeID
				,SubmittedStatus = SM.SubmissionStatus
				,[Availability] = SM.[Availability]
				,SM.ResumeID
				,SM.FederalID
				,IsBackGroundCheck = SM.IsReadyForBackgroundCheck
				,IsDrugTest = SM.IsReadyForDrugTest
				,SC.SubmissionComment
				,SCA.AccountManagerComment
				,SU.UserID
				,SU.SubmissionDate
				,SU.IsSubmitted
				,S.RequirementID
				,S.CandidateID
				,S.SelectionID
				,CallConfirm = convert(BIT, @CallConfirm)
				,OpenSlotOver = @OpenSlotOver
				,CFLAG.CandidateFlagID
				,IsReadyFor401k = CASE 
					WHEN CFLAG.FlagID IS NULL
						THEN 0
					ELSE 1
					END
				,IsReadyToSubmitNotification = 1
				,IsPipelineReq = @IsPipelineReq
				,SubmissionForAM=@SubmissionForAM
			FROM [dbo].SubmissionMaster SM WITH (NOLOCK)
			INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.SubmissionID = Sm.SubmissionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = sTxn.MultipleSelectionID
			INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			LEFT OUTER JOIN SubmissionComment SC WITH (NOLOCK) ON SC.SubmissionID = SM.SubmissionID
			LEFT OUTER JOIN SubmissionAccountManagerComment SCA WITH (NOLOCK) ON SCA.SubmissionID = SM.SubmissionID
			LEFT OUTER JOIN SubmissionByUser SU WITH (NOLOCK) ON SU.SubmissionID = SM.SubmissionID
			LEFT JOIN (
				SELECT CandidateFlagID
					,CandidateID
					,FlagID
				FROM CandidateFlag WITH (NOLOCK)
				WHERE CandidateID = @CandidateID
					AND FlagID = 6
				) CFLAG ON CFLAG.CandidateID = S.CandidateID
			WHERE SM.SubmissionID = @SubmissionID

			SELECT ResumeID
				,CandidateID
				,[FileName]
			FROM [dbo].SubmissionResume WITH (NOLOCK)
			WHERE CandidateID = @CandidateID
		END
		ELSE IF (@SelectionID <> 0)
		BEGIN
			SELECT @CandidateID = CandidateID
				,@RequirementID = RequirementID
			FROM Selection WITH (NOLOCK)
			WHERE SelectionID = @SelectionID

			IF (
					@CandidateID <> 0
					AND @RequirementID <> 0
					)
			BEGIN
				--CHECK CALL CONFIRM
				IF EXISTS (
						SELECT 1
						FROM CandidateCallConversationTxn CCT WITH (NOLOCK)
						INNER JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID = CCT.CallConversationID
						WHERE CandidateID = @CandidateID
							AND RequirementID = @RequirementID
							AND CC.TemplateID = 18
						)
				BEGIN
					SET @CallConfirm = 1
				END

				--CHECK Submission For AM
				IF EXISTS (
						SELECT 1
						FROM CandidateCallConversationTxn CCT WITH (NOLOCK)
						INNER JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID = CCT.CallConversationID
						WHERE CandidateID = @CandidateID
							AND RequirementID = @RequirementID
							AND CC.TemplateID = 55
						)
				BEGIN
					SET @SubmissionForAM = 1
				END
			END

			IF (@RequirementID <> 0)
			BEGIN
				INSERT @cache
				EXECUTE Usp_Requirement_CheckSubmission @RequirementID

				SELECT @OpenSlotOver = CountCol
				FROM @cache

				IF EXISTS (
						SELECT 1
						FROM RequirementPipelineTxn WITH (NOLOCK)
						WHERE PipeLinedRequirementID = @RequirementID
						)
				BEGIN
					SET @IsPipelineReq = 1
				END
				ELSE
					SET @IsPipelineReq = 0
			END

			SELECT RRATE.BillRateFromClient
				,PayRateToCandidate = PM.Amount
				,PayRateTypeID = PM.PayRateID
				,S.RequirementID
				,S.CandidateID
				,S.SelectionID
				,SCD.SubmissionConfirmedDetailID
				,CFLAG.CandidateFlagID
				,IsReadyFor401k = CASE 
					WHEN CFLAG.FlagID IS NULL
						THEN 0
					ELSE 1
					END
				,CallConfirm = convert(BIT, @CallConfirm)
				,SubmittedStatus = 1 -- DEFAULT PENDING FOR CHECK OPEN SLOT OVER
				,OpenSlotOver = @OpenSlotOver
				,IsReadyToSubmitNotification = 0
				,IsPipelineReq = @IsPipelineReq
				,SubmissionForAM=@SubmissionForAM
			FROM [dbo].Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
			LEFT OUTER JOIN [dbo].SubmissionConfirmedDetail SCD WITH (NOLOCK) ON SCD.SelectionID = S.SelectionID
			INNER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
			LEFT JOIN RequirementRate RRATE WITH (NOLOCK) ON RRATE.RequirementID = RM.RequirementID
			LEFT JOIN (
				SELECT CandidateFlagID
					,CandidateID
					,FlagID
				FROM CandidateFlag WITH (NOLOCK)
				WHERE CandidateID = @CandidateID
					AND FlagID = 6
				) CFLAG ON CFLAG.CandidateID = S.CandidateID
			WHERE S.SelectionID = @SelectionID

			SELECT ResumeID
				,CandidateID
				,[FileName]
			FROM [dbo].SubmissionResume WITH (NOLOCK)
			WHERE CandidateID = @CandidateID
		END

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

