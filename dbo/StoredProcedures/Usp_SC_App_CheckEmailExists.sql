
-- =============================================
-- Author        : Toseef Khilji
-- Create date   : 23 Oct 2023
-- Description   : Check User Exists
-- EXEC  Usp_SC_App_CheckEmailExists 'nojs1@app.coym'
-- =============================================

CREATE PROCEDURE [Usp_SC_App_CheckEmailExists]
-- DECLARE
@Email VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Check if @Email is null or blank
    IF @Email IS NULL OR LTRIM(RTRIM(@Email)) = ''
    BEGIN
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 9);
        RETURN; -- Exit the stored procedure
    END

    DECLARE @EmailExists INT = 0, @CompanyUserTypeID INT = 0, @TalentChannelID INT = 0, @CandidateID INT = NULL, @CandidateName VARCHAR(500) = NULL;
 
    BEGIN TRY
        -- Check the first table in the current database
        IF EXISTS (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE Email = @Email)
        BEGIN
            SET @EmailExists = 1;
            SET @CompanyUserTypeID = 5; -- CompanyUserTypeMaster Job Seeker
            SET @TalentChannelID = 3;
                -- Fetch @CandidateID and @CandidateName from CandidateMaster
            SELECT @CandidateID = CandidateID, @CandidateName = isnull(CM.FirstName, '') + ' ' + ISNULL(CM.LastName, '')
            FROM CandidateMaster CM WITH (NOLOCK)
            WHERE Email = @Email;
        END
        ELSE
        BEGIN
            -- Check the second table in the current database
            IF EXISTS (SELECT 1 FROM UserMaster WITH (NOLOCK) WHERE UserEmail = @Email)
            BEGIN
                SET @EmailExists = 1;
                SET @CompanyUserTypeID = 3; -- CompanyUserTypeMaster User (in the future it will be ServiceProvider or Employer)
                SET @TalentChannelID = 3;
            END
        END

        IF @EmailExists = 1
        BEGIN
            SELECT *, 
            @TalentChannelID as TalentChannelID, 
            @CompanyUserTypeID AS CompanyUserTypeID,
            @CandidateID as CandidateID,
            @CandidateName as CandidateName 
            FROM dbo.UDF_GetSPStatusAndMessage(0, 262);
        END
        ELSE 
        BEGIN
            SELECT *, NULL as TalentChannelID, NULL AS CompanyUserTypeID, NULL as CandidateID, NULL AS CandidateName  FROM dbo.UDF_GetSPStatusAndMessage(1, 266);
        END

    END TRY
    BEGIN CATCH
        -- Execute the error handling procedure
        SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 262);
        EXEC uspErrorHandling;
    END CATCH;
END;

GO

