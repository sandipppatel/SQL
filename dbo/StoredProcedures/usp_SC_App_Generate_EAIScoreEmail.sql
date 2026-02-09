
-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 01 May 2024
-- Description   : EAI Score update for canidate and  Send Mail
-- EXEC usp_SC_App_Generate_EAIScoreEmail 'sajs3@app.com'
-- =============================================
CREATE PROCEDURE [usp_SC_App_Generate_EAIScoreEmail]
    -- DECLARE
    @CandidateID int = 0,
    @SurveyResponseId INT = 0,
    @ReportId INT = 0
AS
BEGIN
        --Temp table for Result
    DECLARE @TempResult TABLE ( EAIScore INT );

     BEGIN TRY
         SET NOCOUNT ON;

        BEGIN TRAN;
            -- Insert the result from SP 1 into the table variable
            INSERT INTO @TempResult
            EXEC [dbo].[Usp_SC_Get_CalculateEAIScore] @SurveyResponseId;

            -- Get the calculated EAI score from the table variable
            DECLARE @EAIScore INT, @ScoreId INT;
            SELECT @EAIScore = EAIScore FROM @TempResult;
           
            IF(@CandidateId > 0)
                BEGIN
                update CandidateSurveyTxn
                set 
                    EAI=@EAIScore,
                    ScoreDate=GetDate()
                    where CandidateID = @CandidateId
                END

            IF(@ReportId > 0)
                BEGIN
                    insert into IndicatorScoreOutput (EAIScore)
                    values (@EAIScore)
                    SET @ScoreId =IDENT_CURRENT('IndicatorScoreOutput')
            
                    insert into IndicatorScoreTxn 
                    (   IndicatorScoreOutputID,
                        IndicatorSendReportID,
                        SendReportDate)
                    values 
                    (@ScoreId,
                        @ReportId,
                        GETDATE())               
                END

            DECLARE @EProgress NVARCHAR(10);

            SELECT @EProgress = 
                CASE 
                    WHEN @EAIScore > 0 AND @EAIScore < 50 THEN '#dc3545'
                    WHEN @EAIScore > 50 AND @EAIScore < 75 THEN '#ffc107'
                    ELSE '#198754'
                END;

            -- Email verification and sending logic
            DECLARE @EmailTemplateID INT = 36;
            DECLARE @EmailBody VARCHAR(MAX) = '', @EmailTitle VARCHAR(512) = '', @Email VARCHAR(512) = '';
            DECLARE @SurveyResponseUrl VARCHAR(1000) = ''
            DECLARE @EncrytRID NVARCHAR(512) = dbo.AESEncrypt(LTRIM(STR(@SurveyResponseId)))
            DECLARE @EncodedRID NVARCHAR(512) = dbo.URLEncode(@EncrytRID)
            SET @SurveyResponseUrl = (SELECT URLName FROM dbo.WebsiteURL WITH(NOLOCK) WHERE URLID = 14) + 'IndicatorEAI/CandidateSurveyIndex?responseId=' + LTRIM(@EncodedRID) + '&cid=' + LTRIM(STR(@CandidateID))  

            SELECT @Email = [Email]
            FROM vw_SC_CandidateBasicDetail
            WHERE CandidateID = @CandidateID;

         -- Fetch email template
            SELECT @EmailBody = [EmailBody], @EmailTitle = [Subject]
            FROM vw_SC_App_MergedEmailTemplate
            WHERE TenantTemplateTxnId = @EmailTemplateID;

            SET @EmailBody = REPLACE(@EmailBody, '#siteUrl#', @SurveyResponseUrl);
            SET @EmailBody = REPLACE(@EmailBody, '#responseId#', @EncodedRID);
            SET @EmailBody = REPLACE(@EmailBody, '#jscore#', RTRIM(LTRIM(STR(@EAIScore))));
            SET @EmailBody = REPLACE(@EmailBody, '#eprogress#', @EProgress);
            SET @EmailBody = REPLACE(@EmailBody, '#created-date#', GETDATE());
            SET @EmailBody = REPLACE(@EmailBody, '#jobcollectionid#', '0');
            SET @EmailBody = REPLACE(@EmailBody, '#candidateid#', RTRIM(LTRIM(STR(@CandidateID))));
            SET @EmailBody = REPLACE(@EmailBody, '#eaisurveyurl#', @SurveyResponseUrl);

            EXEC usp_SC_App_SentEmail @Email, @EmailTitle,  @EmailBody;

        COMMIT TRAN;

        DECLARE @Status BIT = 1;
        SELECT @Status as [Status], 'We have emailed you your report.' AS [Message],
          @EAIScore as EAIScore, 
          @SurveyResponseUrl as SurveyResponseUrl;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
        SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 15);
    END;

        -- Handle the error, log it, or take appropriate actions
        EXEC dbo.uspErrorHandling; -- Consider replacing this with a custom error handling procedure
    END CATCH;
END;

GO

