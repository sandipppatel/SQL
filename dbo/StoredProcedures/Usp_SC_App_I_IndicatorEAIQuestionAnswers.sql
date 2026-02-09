
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 30-04-2024
-- Description:	To Store EAI Survey Response
-- =============================================
CREATE PROCEDURE [Usp_SC_App_I_IndicatorEAIQuestionAnswers] 
    @CandidateID int = 0,
    @SurveyMemberTypeID AS INT = 0,
    @SurveyMasterID AS INT = 0,
    @StartDateUtc AS DATETIME = NULL,
    @SurveyQuestionIDs VARCHAR(MAX),
    @SurveyAnswerIDs VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
       BEGIN
        DECLARE @surveyResponseId int;
        DECLARE @ReportId int, @IsRegister bit = 1,
            @Name VARCHAR(50) = NULL,
            @Email VARCHAR(250) = NULL,
            @Phone VARCHAR(20)= NULL;

            BEGIN TRANSACTION;

            SELECT @Name = CandidateName, @Email = Email, @Phone = Mobile  from vw_CandidateBasicDetail WHERE  CandidateID = @CandidateID;

            SET @ReportId = (SELECT top 1 IndicatorSendReportID  FROM IndicatorSendReport WITH(NOLOCK) where Email = @Email);
			IF (@ReportId IS NULL)
			BEGIN
				INSERT INTO IndicatorSendReport(Name,Email,Phone,IsRegister)
					VALUES
						(@Name,
						@Email,
						@Phone,
						@IsRegister);
				SET @ReportId = IDENT_CURRENT('IndicatorSendReport');
			END;


            INSERT INTO [dbo].[SurveyResponse] ([MemberId]
                , [SurveyMemberTypeID]
                , [SurveyMasterID]
                , [StartDateUtc]
                , [EndDateUtc])
            VALUES (@ReportId, @SurveyMemberTypeID, @SurveyMasterID, @StartDateUtc, GETUTCDATE());

            SET @SurveyResponseId = IDENT_CURRENT('SurveyResponse');

            ;WITH SplitQuestionIDs AS (
                SELECT 
                    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum,
                    CAST(value AS INT) AS ID
                FROM STRING_SPLIT(@SurveyQuestionIDs, ',')
            ),
            SplitAnswerIDs AS (
                SELECT 
                    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum,
                    CAST(value AS INT) AS ID
                FROM STRING_SPLIT(@SurveyAnswerIDs, ',')
            )

            INSERT INTO [dbo].[SurveyResponseTxn] 
                ([SurveyResponseId]
                , [SurveyQuestionMasterId]
                , [SurveyAnswerMasterId])
            SELECT 
                @SurveyResponseId,
                sq.ID,
                sa.ID
            FROM 
                SplitQuestionIDs sq
                JOIN SplitAnswerIDs sa ON sq.RowNum = sa.RowNum

            IF(@CandidateID > 0)
			    BEGIN
                    INSERT INTO [dbo].[CandidateSurveyTxn] (CandidateID,SurveyResponseId)
                    values (@CandidateID,@surveyResponseId)
                END	
            COMMIT TRANSACTION;
        END;

        DECLARE @Status BIT = 1;
        SELECT @Status as [Status], 'Survey successfully saved.' AS [Message], @SurveyResponseId as SurveyResponseId, @ReportId as ReportId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        EXEC uspErrorHandling;
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,215);
    END CATCH;
    SET NOCOUNT OFF;
END

GO

