
CREATE PROCEDURE [USP_Get_RequirementQuestionsMetaData]
-- =============================================
--  Author : Sandip Patel
-- Optimized Date: 11-26-2024
-- Description : Retrieve MetaData RequirementQuestions
-- =============================================
--DECLARE
    @RequirementID INT = 0,
    @SourceID INT = 1,
    @FormID INT = 2,
    @CandidateID INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

       EXEC AIDataLake.DBO.[USP_Get_RequirementQuestionsMetaData]
	             @RequirementID=@RequirementID,
                   @SourceID=@SourceID,
				   @FormID=@FormID,
				   @CandidateID=@CandidateID

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

