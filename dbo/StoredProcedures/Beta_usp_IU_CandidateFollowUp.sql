
CREATE PROCEDURE [dbo].[Beta_usp_IU_CandidateFollowUp] 
--Author		: Haresh Kyada
--Created On	: 18/06/2019
--Description	: Insert candidate followup details on stages

--Update BY : Shailesh Desai On 05 May 2023
--Added Interview Workspace to Latest Interview Details

@FollowUpID INT=0
,@SelectionID INT=0
,@FollowUpTypeID INT=0
,@IsFollowUp BIT=NULL
,@Comment VARCHAR(MAX)=NULL
,@CreatedOrModifiedBy INT=0
,@CompanyID TINYINT=0
,@IsFromWorkSpace BIT=1

AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		IF @SelectionID>0
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateFollowUp WITH(NOLOCK)
					WHERE CompanyID=@CompanyID 
						--AND FollowUpID=@FollowUpID 
						AND FollowUpTypeID=@FollowUpTypeID AND SelectionID=@SelectionID)
					BEGIN
						INSERT INTO CandidateFollowUp(
							SelectionID
							,FollowUpTypeID
							,IsFollowUp
							,Comment
							,CreatedBy
							,CreatedDate
							,CompanyID)
						VALUES(@SelectionID
							,@FollowUpTypeID
							,@IsFollowUp
							,@Comment
							,@CreatedOrModifiedBy
							,GETDATE()
							,@CompanyID
							)
						SET @FollowUpID=IDENT_CURRENT('CandidateFollowUp')
					END
				ELSE IF @FollowUpTypeID IN(8,9) --Log for "Meeting with Consultants,Candidate Follow-up"
					BEGIN
						INSERT INTO CandidateFollowUp(
							SelectionID
							,FollowUpTypeID
							,IsFollowUp
							,Comment
							,CreatedBy
							,CreatedDate
							,CompanyID)
						VALUES(@SelectionID
							,@FollowUpTypeID
							,@IsFollowUp
							,@Comment
							,@CreatedOrModifiedBy
							,GETDATE()
							,@CompanyID
							)
						SET @FollowUpID=IDENT_CURRENT('CandidateFollowUp')
					END
				ELSE
					BEGIN
						UPDATE CandidateFollowUp SET 
							SelectionID=@SelectionID
							,FollowUpTypeID=@FollowUpTypeID
							,IsFollowUp=@IsFollowUp
							,Comment=@Comment
							,ModifiedBy=@CreatedOrModifiedBy
							,ModifiedDate=GETDATE()
						WHERE CompanyID=@CompanyID AND FollowUpID=@FollowUpID
					END


				IF(@IsFromWorkSpace = 1)
					BEGIN
						--Find Interview Detail ID here Based on selection ID
						DECLARE @InterviewID INT = 0,@InterviewDetailID INT = 0;
				
						SELECT TOP 1 @InterviewID = IT.InterviewID ,@InterviewDetailID = ID.InterviewDetailID
						FROM InterviewTXN IT WITH (NOLOCK)
						INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = IT.MultipleSelectionID
						INNER JOIN InterviewDetail ID  WITH (NOLOCK) ON ID.InterviewID = IT.InterviewID
						WHERE MS.SelectionID = @SelectionID
						ORDER BY ID.InterviewDetailID DESC
				
						IF(@InterviewID > 0)
							BEGIN
								IF(@FollowUpTypeID = 1)
								BEGIN
									Update InterviewDetail 
									SET InterviewComment = ISNULL(InterviewComment,'') + ' ' +  @Comment
									WHERE InterviewDetailID = @InterviewDetailID
								END
								ELSE IF(@FollowUpTypeID = 2)
								BEGIN
									Update InterviewDetail 
									SET Notes = ISNULL(Notes,'') + ' ' +  @Comment
									WHERE InterviewDetailID = @InterviewDetailID

									IF NOT EXISTS(SELECT 1 FROM InterviewNotes WITH(NOLOCK)
										WHERE InterviewID=@InterviewID)
										BEGIN
											INSERT INTO InterviewNotes(Notes,InterviewID,CompanyID)
											Values(@Comment,@InterviewID,@CompanyID)
										END
										ELSE
										BEGIN
											UPDATE [dbo].InterviewNotes
											SET Notes = ISNULL(Notes,'') + ' ' +   @Comment                                
											WHERE InterviewID = @InterviewID
										END									

								END
								ELSE IF(@FollowUpTypeID = 3)
								BEGIN
									Update InterviewDetail 
									SET CandidateFeedbackDescription = ISNULL(CandidateFeedbackDescription,'') + ' ' +  @Comment
									WHERE InterviewDetailID = @InterviewDetailID

									IF NOT EXISTS(SELECT 1 FROM FeedbackFromCandidate WITH(NOLOCK)
										WHERE InterviewID=@InterviewID)
										BEGIN
											INSERT INTO FeedbackFromCandidate(CandidateFeedbackDescription,InterviewID,CompanyID)
											Values(@Comment,@InterviewID,@CompanyID)
										END
										ELSE
										BEGIN
											UPDATE [dbo].FeedbackFromCandidate
											SET CandidateFeedbackDescription = ISNULL(CandidateFeedbackDescription,'') + ' ' +   @Comment                               
											WHERE InterviewID = @InterviewID
										END
								END
								ELSE IF(@FollowUpTypeID = 4)
								BEGIN
									Update InterviewDetail 
									SET CandidateThankYouNote = ISNULL(CandidateThankYouNote,'') + ' ' +  @Comment
									WHERE InterviewDetailID = @InterviewDetailID
								END
								ELSE IF(@FollowUpTypeID = 5)
								BEGIN
									Update InterviewDetail 
									SET ClientFollowup = ISNULL(ClientFollowup,'') + ' ' +  @Comment
									WHERE InterviewDetailID = @InterviewDetailID
								END
							END
					END

			END
		SELECT @FollowUpID
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

