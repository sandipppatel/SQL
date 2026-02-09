
CREATE PROCEDURE [Usp_SC_App_Get_SurveyStatistics]
-- -- =============================================
-- Author:      Toseef Khilji
-- Create date: 25-04-2024
-- Description: Get survey response statistics
-- EXEC Usp_SC_App_Get_SurveyStatistics 1768
-- EXEC Usp_SC_Get_SurveyStatistics 2, 55, 17680
-- =============================================
-- DECLARE
@CandidateID AS INT = 0
AS
BEGIN 
BEGIN TRY
    DECLARE @SurveyMemberTypeID INT = 2,
            @SurveyMasterId INT = 55;
    DECLARE @AnsweredQuestions INT = 0,
            @TotalQuestions INT = 0,
            @Percentage INT,
            @Status NVARCHAR(50),
            @SurveyResponseId INT;

    SELECT @SurveyResponseId = sr.SurveyResponseId
    FROM SurveyResponse sr WITH (NOLOCK)
    WHERE sr.SurveyMemberTypeID = @SurveyMemberTypeID
    AND sr.MemberId = @CandidateID
    AND sr.SurveyMasterID = @SurveyMasterId;

    SELECT @AnsweredQuestions = COUNT(srt.SurveyResponseTxnId)
    FROM SurveyResponseTxn srt WITH (NOLOCK)
    WHERE srt.SurveyResponseId = @SurveyResponseId;

    SELECT @TotalQuestions = COUNT(sqm.SurveyQuestionMasterId)
    FROM SurveyQuestionMaster sqm WITH (NOLOCK)
    JOIN SurveySectionMaster ssm WITH (NOLOCK) ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
    WHERE ssm.SurveyMasterID = @SurveyMasterId
    AND ssm.IsActive = 1;

    SET @Percentage = ROUND((CONVERT(DECIMAL(5, 2), @AnsweredQuestions) / NULLIF(@TotalQuestions, 0)) * 100, 0);

    IF @Percentage = 100
        SET @Status = 'Completed';
    ELSE
        SET @Status = 'In Progress';

    SELECT @SurveyResponseId AS SurveyResponseId,
           @TotalQuestions AS TotalQuestions,
           @AnsweredQuestions AS AnsweredQuestions,
           @Percentage AS Percentage,
           @Status AS Status,
           @SurveyMasterId AS SurveyMasterId,
           SM.SurveyTypeMasterId,
           SM.Name,
           SM.Description
           FROM SurveyMaster SM
           WHERE SurveyMasterId = @SurveyMasterId;
END TRY
BEGIN CATCH
    EXEC uspErrorHandling;
END CATCH;
END;

GO

