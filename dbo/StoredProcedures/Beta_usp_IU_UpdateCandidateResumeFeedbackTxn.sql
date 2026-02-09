CREATE PROCEDURE [Beta_usp_IU_UpdateCandidateResumeFeedbackTxn]
-- =============================================
-- Author		: Kruti Tur
-- Create date	: 26-09-2023
-- Description	: Insert/update dbo.CandidateResumeFeedback
-- Parameters	: Exec [Beta_usp_IU_UpdateCandidateResumeFeedbackTxn] @CandidateID=995685,@RequirementID=46191,@UserID=2420
				  --@IsFeedbackHelpful=0,@FeedbackComments=NULL,@ResumeFeedback=NULL
-- =============================================
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.                           16-Feb-2024					  Kruti Tur                     Added @ActionId,@TabId for candidate feedback - 10219
----------------------------------------------------------------------------------------------------

 @CandidateID int =0 
 ,@RequirementID int =0 
 ,@UserID int=0
 ,@IsFeedbackHelpful int =0
 ,@FeedbackComments varchar(255) = null
 ,@ResumeFeedback varchar(50) = null
 ,@ActionId int=0
 ,@TabId int=0
 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @ID INT
	
				IF( NOT EXISTS 
					(
						SELECT 1 
						FROM dbo.CandidateResumeFeedbackHelpfulTxn WITH(NOLOCK)
						WHERE CandidateID = @CandidateID
					)
				) 
				BEGIN 

						INSERT INTO CandidateResumeFeedbackHelpfulTxn ( CandidateID, RequirementID, UserID, IsFeedbackHelpful, ResumeFeedback,FeedbackComments, CreatedDate, UpdatedDate,CreatedBy,ActionId,TabId)
						VALUES ( @CandidateID, @RequirementID, @UserID, @IsFeedbackHelpful, @ResumeFeedback,@FeedbackComments, GETDATE(), GETDATE(),@UserID,@ActionId,@TabId)
	
						SET @ID = IDENT_CURRENT('CandidateResumeFeedbackHelpfulTxn')
										SELECT @ID

	    		END
				ELSE
				BEGIN
						UPDATE CandidateResumeFeedbackHelpfulTxn
							SET 
								
								RequirementID = @RequirementID,
								UserID = @UserID,
								IsFeedbackHelpful = @IsFeedbackHelpful,
								ResumeFeedback = @ResumeFeedback,
								FeedbackComments = @FeedbackComments,
								UpdatedDate = GETDATE(),
								UpdatedBy = @UserID,
								ActionId = @ActionId,
								TabId = @TabId
							WHERE CandidateID = @CandidateID
					 
							    SET @ID = @CandidateID
								SELECT @ID
END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
			 SELECT 0
		END CATCH;
END

GO

