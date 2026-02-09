CREATE PROCEDURE [dbo].[Usp_AI_GetRequirementAndCandidateResumes]
-- =============================================
-- Author     : Namira Mujawar
-- Create date: 19-May-2025
-- Description: Get requirement JD, candidate resume, and ClientName
-- Parameters : Exec [Usp_AI_GetRequirementAndCandidateResumes] 130495, '2831204,2831203,2831202,2831201'
-- =============================================
    @requirement_id INT = 0,
    @candidate_ids VARCHAR(MAX) = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        -- Table variable to store candidate IDs
        DECLARE @CandidateIDs TABLE (CandidateID INT);

        -- Populate candidates table from comma-separated string
        INSERT INTO @CandidateIDs (CandidateID)
        SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
        FROM STRING_SPLIT(@candidate_ids, ',')
        WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;

        -- Main select with proper NOLOCK usage
        SELECT
            rm.RequirementID,
            rm.CreatedDate,
            cm.CandidateID,
            rm.RequirementJobDescription,
            rm.ClientJobTitle AS JobTitle,
            dcr.HTMLResumeContent,
            ctm.ClientName
        FROM displaycandidateresume dcr WITH (NOLOCK)
        INNER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = dcr.CandidateID
        INNER JOIN @CandidateIDs cids ON cm.CandidateID = cids.CandidateID
        INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = @requirement_id
        INNER JOIN ClientMaster ctm WITH (NOLOCK) ON rm.ClientID = ctm.ClientID;

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH
END

GO

