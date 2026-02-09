CREATE PROCEDURE [Beta_usp_Get_CandidateMobileNumbers]
-- =============================================
-- Author        : Final Patel
-- Created Date  : 21-Feb-2025
-- Modified Date : 03-Mar-2025
-- Description   : Fetch Candidate ID, FirstName, LastName, Mobile, and SelectionID for a given list of Candidate IDs and a specific Requirement ID.
-- Parameters    : EXEC [Beta_usp_Get_CandidateMobileNumbers] '123,456,789', 101
-- =============================================
@CandidateIDs VARCHAR(MAX),
@RequirementID INT
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        -- Temporary table to store parsed Candidate IDs
        DECLARE @CandidateTable TABLE (CandidateID INT);

        -- Insert parsed Candidate IDs into the temporary table
        INSERT INTO @CandidateTable (CandidateID)
        SELECT value FROM STRING_SPLIT(@CandidateIDs, ',');

        -- Fetch CandidateID, FirstName, LastName, Mobile, and SelectionID filtered by RequirementID
        SELECT 
            cm.CandidateID, 
            cm.FirstName, 
            cm.LastName, 
            cm.Mobile,
            s.SelectionID
        FROM CandidateMaster cm
        INNER JOIN @CandidateTable c ON cm.CandidateID = c.CandidateID
        LEFT JOIN Selection s 
            ON cm.CandidateID = s.CandidateID 
            AND s.RequirementID = @RequirementID -- Filter by Requirement ID
        ORDER BY cm.CandidateID DESC;

    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END

GO

