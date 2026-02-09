
-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 26 Oct 2023
-- Description   : Sent Email 
-- EXEC usp_SC_App_SentEmail 'sajs2@app.com', 'This is test Email', 'EMail Body'
-- =============================================
CREATE PROCEDURE [usp_SC_App_SentEmail]
    -- DECLARE
@Email VARCHAR(255) = NULL,
@EmailTitle VARCHAR(512) = NULL,
@EmailBody VARCHAR(MAX) = NULL

AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        IF @Email IS NULL OR @Email = '' OR @EmailTitle IS NULL OR @EmailTitle = '' OR @EmailBody IS NULL OR @EmailBody = ''
            BEGIN
                RETURN;
             END;

        BEGIN TRAN;
            -- Insert the email to candidate table
            INSERT INTO [dbo].[EmailToCandidate]
            (
            [FromEmailID],
            [EmailTo],
            [EmailSubject],
            [EmailBody],
            [EmailSentDate],
            [EmailSentTypeID],
            [RequirementID],
            [UserID],
            [UserTypeID]
            )
            VALUES
            (
                358, -- nocontact
                @Email,
                @EmailTitle,
                @EmailBody,
                GETDATE(),
                1, -- Same as TA Mail 
                NULL,
                1,
                2
                );

            DECLARE @EmailToCandidateID INT = SCOPE_IDENTITY();
            IF @EmailToCandidateID > 0
                BEGIN
                    EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID;
                END
        COMMIT TRAN;

        -- SELECT @EmailToCandidateID;     
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
        ROLLBACK TRANSACTION
    END;
        EXEC dbo.uspErrorHandling; -- Consider replacing this with a custom error handling procedure
    END CATCH;
END;

GO

