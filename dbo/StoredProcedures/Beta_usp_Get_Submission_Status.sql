

CREATE PROCEDURE [Beta_usp_Get_Submission_Status]
	/*
Author		:	Haresh Kyada
Created ON.	:	11/15/2018
Parameter	:	exec [Beta_usp_Get_Submission_Status] 1,10949188,3
					--Will provide you param soon   
*/
@CompanyID TINYINT=0
,@SelectionID INT = 0
,@UserID INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Status BIT=NULL
		DECLARE @SubID INT
		DECLARE @OpenSlotOver INT = 0
		DECLARE @CallConfirm BIT = 0
		DECLARE @CandidateID INT = 0
		DECLARE @RequirementID INT = 0
		DECLARE @cache TABLE (CountCol INT NOT NULL)
		DECLARE @IsPipelineReq BIT = 0
		DECLARE @SubmissionForAM BIT = 0
		DECLARE @CurrentStatus INT= 1 --pending in submission 

		DECLARE @ResumeStatus INT= 4 --default under review in reviews

		SELECT @CandidateID = CandidateID
				,@RequirementID = RequirementID
			FROM Selection WITH (NOLOCK)
			WHERE SelectionID = @SelectionID
		
		SELECT @ResumeStatus=INS.ResumeStatus FROM IntensityDetailSelection INS WITH (NOLOCK) 
			LEFT JOIN(
					SELECT SelectionID,MAX(IntensityDetailID) AS IntensityDetailID 
						FROM IntensityDetailSelection WITH (NOLOCK) 
						GROUP BY SelectionID
					) AS Reviews ON Reviews.SelectionID=ins.SelectionID
		WHERE ins.SelectionID=@SelectionID AND Reviews.IntensityDetailID=ins.IntensityDetailID
		
		

		SELECT @CurrentStatus=SM.SubmissionStatus
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
			INNER JOIN SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = Ms.MultipleSelectionID			
			INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = STXN.SubmissionID
			
		WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID
		IF (@CandidateID <> 0 AND @RequirementID <> 0)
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
			END
		
		--=============Check Pending/Submission list bind based on critearea
		DECLARE @RoleID INT
		SELECT @RoleID=RoleID FROM UserMaster WITH(NOLOCK) 
			WHERE UserID=@UserID
				AND CompanyID=@CompanyID
		
		DECLARE @SeasonedProcessRoleID INT=0
		SELECT @SeasonedProcessRoleID =RoleID FROM UserRoles WITH(NOLOCK) 
			WHERE UserID=@UserID AND RoleID=46
				AND CompanyID=@CompanyID		
		--Finance Manager
		--HR Manager
		--Recruiter
		--Search Associate
		--Trainer
		--==submission status ===--
		--==Reject = 0
        --==HoldOff = 2,
        --==Accept = 1, 
        --==PendingReview=3
        --==Submitted =4
		IF @RoleID IN(4, 5, 8, 10, 15,35,36) AND (@ResumeStatus=1 OR @ResumeStatus=6)
			BEGIN
				--SELECT 4 AS ID, 'Pending Action' as Name				
				--UNION ALL
				SELECT 5 AS ID, 'Under Review' as Name
				UNION ALL
				SELECT 6 AS ID, 'Ready for Submission' as Name
			END
		ELSE IF (@SeasonedProcessRoleID IN(46) AND @RoleID IN(8,35)) --Updated By Sweta - 25/2/2022 (After consulting Hareshbhai) To provide access of Submitted status to TL
			BEGIN
				SELECT 5 AS ID, 'Under Review' as Name
				UNION ALL
				SELECT 1 AS ID, 'Accept' as Name
				UNION ALL
				SELECT 2 AS ID, 'Hold Off' as Name
				UNION ALL
				SELECT 3 AS ID, 'Reject' as Name
				UNION ALL
				SELECT 6 AS ID, 'Ready for Submission' as Name	
			END
		ELSE IF @RoleID IN(4, 5, 8, 10, 15,35,36) 
			BEGIN
				--SELECT 4 AS ID, 'Pending Action' as Name				
				--UNION ALL
				SELECT 5 AS ID, 'Under Review' as Name
			END		 
		ELSE IF @RoleID=2 AND @SubmissionForAM=1
			BEGIN
				--SELECT 4 AS ID, 'Pending Action' as Name
				--UNION ALL
				SELECT 5 AS ID, 'Under Review' as Name
				UNION ALL
				SELECT 1 AS ID, 'Accept' as Name
				UNION ALL
				SELECT 2 AS ID, 'Hold Off' as Name
				UNION ALL
				SELECT 3 AS ID, 'Reject' as Name				
				
				UNION ALL
				SELECT 6 AS ID, 'Ready for Submission' as Name
				UNION ALL
				SELECT 7 AS ID, 'Submitted' as Name
			END	
			
		ELSE IF (@IsPipelineReq=1 OR @CallConfirm=0 OR (@CurrentStatus = 1 AND @OpenSlotOver = 0))
			BEGIN
				--SELECT 4 AS ID, 'Pending Action' as Name
				--UNION ALL
				SELECT 5 AS ID, 'Under Review' as Name
				UNION ALL
				SELECT 1 AS ID, 'Accept' as Name
				UNION ALL
				SELECT 2 AS ID, 'Hold Off' as Name
				UNION ALL
				SELECT 3 AS ID, 'Reject' as Name
				UNION ALL
				SELECT 6 AS ID, 'Ready for Submission' as Name				
				
			END
		ELSE
			BEGIN
				--SELECT 4 AS ID, 'Pending Review' as Name
				--UNION ALL
				SELECT 5 AS ID, 'Under Review' as Name
				UNION ALL
				SELECT 1 AS ID, 'Accept' as Name
				UNION ALL
				SELECT 2 AS ID, 'Hold Off' as Name
				UNION ALL
				SELECT 3 AS ID, 'Reject' as Name
				UNION ALL
				SELECT 6 AS ID, 'Ready for Submission' as Name
				UNION ALL
				SELECT 7 AS ID, 'Submitted' as Name
			END
		--==================================================================

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

