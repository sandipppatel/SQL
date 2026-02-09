CREATE PROCEDURE GetCandidateEmail
    @CandidateID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Email AS EmailID
    FROM CandidateMaster
    WHERE CandidateID = @CandidateID
        AND Email IS NOT NULL;
END;

GO

