-- =============================================
-- Author:		Chirag Mankani
-- Create date: 01 July 2024
-- Description:	Insert/update Candidate ResumeInfo
-- =============================================
CREATE PROCEDURE [Beta_Usp_Career_App_IU_CandidateResumeInfo]
	-- Add the parameters for the stored procedure here
	 @HTMLResumeContent NVARCHAR(MAX),
     @CandidateID INT

AS
BEGIN
    BEGIN TRY
        -- Check if the record exists
        IF NOT EXISTS (
            SELECT 1
            FROM DisplayCandidateResume WITH (NOLOCK)
            WHERE CandidateID = @CandidateID
        )
        BEGIN
            -- Insert if the record does not exist
            INSERT INTO [dbo].DisplayCandidateResume
            (
                HTMLResumeContent,
                CandidateID
            )
            VALUES
            (
                @HTMLResumeContent,
                @CandidateID
            );
        END
        ELSE
        BEGIN
            -- Update if the record exists
            UPDATE [dbo].DisplayCandidateResume
            SET HTMLResumeContent = @HTMLResumeContent
            WHERE CandidateID = @CandidateID;
        END
        
        -- Return the CandidateID
        SELECT @CandidateID;
    END TRY
    BEGIN CATCH
        -- Handle errors
        EXEC dbo.uspErrorHandling;
    END CATCH
END;

GO

