CREATE PROCEDURE [USP_AI_IU_CandidateProfessionalSummaryDetails]
-- =============================================
-- Author : Anugrah Shrivastava
-- Create date	: 3/10/2023
-- Description	: Insert/Update Candidate Professional summary details
-- Parameters	: Exec [USP_AI_IU_CandidateProfessionalSummaryDetails]
-- =============================================       	
		 @ResumeSummary varchar(max)      = null	
		,@ExecutiveSummary varchar(max)   = null
		,@ManagementSummary varchar(max)  = null		
		,@CandidateID	INT               = 0
		,@UserID         INT              = 0
		,@CompanyID TINYINT               = NULL

AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;
IF @CandidateID <>0 AND @CandidateID IS NOT NULL AND @CandidateID <>''
  BEGIN
	IF(@ResumeSummary IS NOT NULL OR @ResumeSummary != '' AND @CandidateID != 0 AND @CandidateID IS NOT NULL)
	  BEGIN
			IF NOT EXISTS (SELECT 1 FROM CandidateProfessionalSummaryDetails WITH (NOLOCK) WHERE CandidateID= @CandidateID)
 				BEGIN
					INSERT INTO [dbo].[CandidateProfessionalSummaryDetails]
					  (
					   [ResumeSummary]
					  ,[ExecutiveSummary]
					  ,[ManagementSummary]
					  ,[CandidateID]
					  ,[UserID]
					  ,[CreatedOrModifiedDate]
					  ,[CompanyID])
					Values
					   (
					   @ResumeSummary,
					   @ExecutiveSummary,
					   @ManagementSummary,
					   @CandidateID,
					   @UserID,
					   GETDATE(),
					   @CompanyID
					   )
				
				END
			ELSE
				BEGIN
					UPDATE [dbo].[CandidateProfessionalSummaryDetails]
					SET 
						[ResumeSummary] = @ResumeSummary
						,[ExecutiveSummary] = @ExecutiveSummary
						,[ManagementSummary] = @ManagementSummary
						,[CreatedOrModifiedDate]=GETDATE()
					WHERE CandidateID=@CandidateID
				END
	 END	
	END		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

