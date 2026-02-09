

CREATE PROCEDURE [Usp_SC_JobSeeker_ReviewInformation]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 OCT 2023
-- Description	: Insert or Update job seeker review information
-- =============================================
@CandidateID INT=0,
@IsReview BIT=0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		IF EXISTS(SELECT 1 FROM CandidateReviewInformation WITH(NOLOCK) WHERE CandidateID=@CandidateID)
			BEGIN
				UPDATE CandidateReviewInformation SET IsReview=@IsReview WHERE CandidateID=@CandidateID
			END
		ELSE
			BEGIN
				INSERT INTO CandidateReviewInformation (CandidateID,IsReview)
				VALUES(@CandidateID,@IsReview)
			END
		SELECT @CandidateID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

