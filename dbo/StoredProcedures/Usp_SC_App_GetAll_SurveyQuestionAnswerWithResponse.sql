
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 25-04-2024
-- Description:	Get Survey Question & Answers Data
-- EXEC Usp_SC_App_GetAll_SurveyQuestionAnswerWithResponse 41,52,NULL,1,14342,2
-- =============================================
CREATE PROCEDURE [Usp_SC_App_GetAll_SurveyQuestionAnswerWithResponse] 
@SurveyTypeMasterId AS INT = NULL,
@SurveyMasterId AS INT = NULL,
@MemberId AS INT = NULL,
@SurveyMemberTypeID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
        EXEC Usp_SC_GetAll_SurveyQuestionAnswerWithResponse
                @SurveyTypeMasterId = @SurveyTypeMasterId,
                @SurveyMasterId = @SurveyMasterId,
                @MemberId = @MemberId,
                @SurveyMemberTypeID = @SurveyMemberTypeID;

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

