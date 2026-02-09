CREATE PROCEDURE [dbo].[GetRequirementAndCandidateResumes]
    @requirement_id INT,
    @candidate_ids VARCHAR(MAX)
AS
BEGIN
    -- Get the Requirement JD and CreatedDate
    DECLARE @RequirementJD NVARCHAR(MAX);
    DECLARE @CreatedDate DATETIME;

    SELECT 
        @RequirementJD = RequirementJobDescription,
        @CreatedDate = CreatedDate
    FROM 
        RequirementMaster
    WHERE 
        RequirementID = @requirement_id;

    -- Return one row per candidate with JD, Resume, and metadata
    SELECT 
        rm.RequirementID,
        @CreatedDate AS CreatedDate,
        cm.CandidateID,
        @RequirementJD AS RequirementJobDescription,
        dcr.HTMLResumeContent
    FROM 
        displaycandidateresume dcr
    INNER JOIN CandidateMaster cm ON cm.CandidateID = dcr.CandidateID
    CROSS JOIN RequirementMaster rm  -- so we can pull back the RequirementID
    WHERE 
        rm.RequirementID = @requirement_id AND
        dcr.CandidateID IN (
            SELECT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
            FROM STRING_SPLIT(@candidate_ids, ',')
            WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL
        );
END

GO

