
-- =============================================
-- Author:		Toseef Khilji
-- Create date: 26-04-2024
-- Description:	To Store IU Survey Response
-- =============================================
CREATE PROCEDURE [Usp_SC_App_IU_SurveyResponse] 
    @SurveyResponseId AS INT = 0,
    @MemberId AS INT = 0,
    @SurveyMemberTypeID AS INT = 0,
    @SurveyMasterID AS INT = 0,
    @StartDateUtc AS DATETIME = NULL,
    @EndDateUtc AS DATETIME = NULL,
    @EventMasterId AS INT = NULL,
    @SurveyQuestionIDs VARCHAR(MAX),
    @SurveyAnswerIDs VARCHAR(MAX),
    @OtherResponses VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (
                SELECT TOP 1 * FROM SurveyResponse sr WITH (NOLOCK)
                WHERE sr.MemberId = 0
                AND sr.SurveyMemberTypeID = 0
                AND sr.SurveyMasterID = 0
            )
        BEGIN
            BEGIN TRANSACTION;

            DELETE FROM SurveyResponseTxn
            WHERE SurveyResponseTxnId IN (
                SELECT srt.SurveyResponseTxnId
                FROM SurveyResponseTxn srt WITH(NOLOCK)
                INNER JOIN SurveyResponse sr WITH(NOLOCK)
                    ON srt.SurveyResponseId = sr.SurveyResponseId
                WHERE sr.MemberId = @MemberId
                AND sr.SurveyMemberTypeID = @SurveyMemberTypeID
                AND sr.SurveyMasterID = @SurveyMasterID
            );

            DELETE FROM SurveyResponse
            WHERE MemberId = @MemberId
                AND SurveyMemberTypeID = @SurveyMemberTypeID
                AND SurveyMasterID = @SurveyMasterID;

            INSERT INTO [dbo].[SurveyResponse] ([MemberId]
                , [SurveyMemberTypeID]
                , [SurveyMasterID]
                , [StartDateUtc]
                , [EndDateUtc]
                , [EventMasterId])
            VALUES (@MemberId, @SurveyMemberTypeID, @SurveyMasterID, @StartDateUtc, @EndDateUtc, @EventMasterId);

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
            ),
            SplitOtherResponses AS (
                SELECT 
                    ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum,
                    value AS Response
                FROM STRING_SPLIT(@OtherResponses, ',')
            )
            INSERT INTO [dbo].[SurveyResponseTxn] ([SurveyResponseId]
                , [SurveyQuestionMasterId]
                , [SurveyAnswerMasterId]
                , [OtherResponse])
            SELECT 
                @SurveyResponseId,
                sq.ID,
                sa.ID,
                ors.Response
            FROM 
                SplitQuestionIDs sq
                JOIN SplitAnswerIDs sa ON sq.RowNum = sa.RowNum
                JOIN SplitOtherResponses ors ON sq.RowNum = ors.RowNum;

            COMMIT TRANSACTION;
        END;

        DECLARE @Status BIT = 1;
        SELECT @Status as [Status], 'Survey successfully saved.' AS [Message], @SurveyResponseId as SurveyResponseId;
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

