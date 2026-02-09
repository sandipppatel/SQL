CREATE PROCEDURE [USP_RTN_CheckCandidateExists]
-- ================================================
-- Author:		Toseef Khilji
-- Create date: 14-03-2023
-- Description:	 Check if candidate exists or not and return EncodedHash
-- EXEC USP_RTN_CheckCandidateExists 'jim@app.com'
-- ================================================
-- Add the parameters for the stored procedure here
-- DECLARE
@Email VARCHAR(255) = NULL	

AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    SET NOCOUNT ON;
    -- Select statements for procedure here
    BEGIN TRY

    IF @Email IS NULL OR @Email = ''
        BEGIN
            SELECT *
            FROM dbo.UDF_GetSPStatusAndMessage(0, 107)
            RETURN;
        END;
    ELSE
        BEGIN
            IF EXISTS
                (
                    SELECT 1
                    FROM CandidateMaster cand WITH (nolock)
                    WHERE cand.Email = @Email
                )
                BEGIN
                    SELECT 'True' as 'Status', CandidateID,
                        Email,
                        PasswordHashEncoded
                    FROM CandidateMaster CM WITH (NOLOCK)
                    WHERE Email = @Email
                END;
            ELSE
                BEGIN
					SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 123)
                END;
        END;
    END TRY

    BEGIN CATCH
        EXEC uspErrorHandling;
	   SELECT *
    FROM dbo.UDF_GetSPStatusAndMessage(0, 21)
    END CATCH;
END;

GO

