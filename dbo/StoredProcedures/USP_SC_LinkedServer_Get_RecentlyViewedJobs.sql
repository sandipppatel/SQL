CREATE PROCEDURE USP_SC_LinkedServer_Get_RecentlyViewedJobs
-- =============================================          
/*          
Author   : Vishakha thorave          
Created date : 25th April 2022          
Description  : Get candidate Profile          
Parameter  : EXEC [USP_SC_LinkedServer_Get_RecentlyViewedJobs] 2832883
=============================================          
*/          
    @CandidateID INT

AS
BEGIN
    SET NOCOUNT ON;

    WITH RecentlyViewedJobs AS
    (
        SELECT TOP 10
            cra.CandidateRequirementActivityTxnID,
            ISNULL(cra.RequirementID, cra.JobCollectionID) AS MainID,
            rm.RequirementID,
            rm.RequirementCode,
            rm.ClientID,
            ISNULL(jtm.JobTitleText, jc.JobTitle) AS JobTitle,
            jc.JobCollectionID,
            cra.JobActivityDate AS CreatedDate,
            ROW_NUMBER() OVER
            (
                PARTITION BY ISNULL(cra.RequirementID, cra.JobCollectionID)
                ORDER BY cra.JobActivityDate DESC
            ) AS rn
        FROM CandidateRequirementActivityTxn cra WITH (NOLOCK)
        LEFT JOIN RequirementMaster rm WITH (NOLOCK)
            ON rm.RequirementID = cra.RequirementID
        LEFT JOIN JobCollection jc WITH (NOLOCK)
            ON jc.JobCollectionID = cra.JobCollectionID
        LEFT JOIN JobTitleMaster jtm WITH (NOLOCK)
            ON jtm.JobTitleID = rm.JobTitleID
        WHERE cra.CandidateID = @CandidateID
          AND cra.JobActivityTypeID = 4   -- Recently viewed
    )
    SELECT 
        RequirementID,
        RequirementCode,
        ClientID,
        JobTitle,
        JobCollectionID,
        CreatedDate
    FROM RecentlyViewedJobs
    WHERE rn = 1
    ORDER BY CreatedDate DESC;
END

GO

