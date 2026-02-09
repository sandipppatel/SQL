CREATE PROCEDURE Usp_SC_GetAll_CandidateJobCollectionTxn                  
-- =============================================                  
-- Author:  Suchit Khunt                  
-- Create date: 11-11-2025                  
-- Description: Get data in Candidate Job Collection Txn                   
-- EXEC Usp_SC_GetAll_CandidateJobCollectionTxn @CandidateID = 2971                 
-- =============================================                  
                   
    @CandidateID INT,                  
    @PageNumber INT = 1,                  
    @PageSize INT = 10,                  
    @SearchText VARCHAR(200) = NULL                  
                   
AS                  
BEGIN                  
 SET NOCOUNT ON;                  
                
    IF @PageNumber < 1 SET @PageNumber = 1;                  
    IF @PageSize < 1 SET @PageSize = 10;                  
                
    DECLARE @StartRow INT = (@PageNumber - 1) * @PageSize;                
                
                
    --------------------------------------------------------------------                
    -- 1. FILTER DATA USING CTE                
    --------------------------------------------------------------------                
    ;WITH FilteredData AS                  
    (                  
        SELECT                  
            CJCT.CandidateJobCollectionTxnID,                  
            CJCT.JobCollectionID,                  
            CJCT.CandidateID,                  
            CJCT.CompanyName,                  
            CJCT.JobTitle,                  
            CJCT.Source,                  
            CJCT.Location,                  
            CJCT.ZipCode,                  
            CJCT.Description,                  
            CJCT.URL,                  
            CJCT.IsExpired,                  
            CJCT.ExpirationDate,                  
            CJCT.IsJobCreatedByCandidate,                  
            CJCT.LinkedAuditLogID,                  
            CJCT.IsActive,                  
            CJCT.CreatedDate,                  
            CJCT.CreatedBy,                  
            CJCT.LinkID,            
   AL.JobActivityDate AS LastViewDate,        
            
    CAST(        
    CASE          
        WHEN EXISTS (        
            SELECT 1        
            FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)        
            WHERE CRA.JobActivityTypeID = 2      
              AND CRA.JobCollectionID = CJCT.JobCollectionID        
        ) THEN 1        
        ELSE 0        
    END         
AS BIT) AS IsJobSaved        
        
        FROM CandidateJobCollectionTxn CJCT WITH(NOLOCK)                  
   OUTER APPLY (            
        SELECT TOP 1 *            
        FROM CandidateRequirementActivityTxn AL WITH(NOLOCK)            
        WHERE AL.JobActivityTypeID = 4          
          AND AL.JobcollectionID = CJCT.JobCollectionID                
        ORDER BY AL.CandidateRequirementActivityTxnID DESC            
    ) AL            
            
        WHERE CJCT.CandidateID = @CandidateID     
          AND (                  
                @SearchText IS NULL                   
                OR CJCT.CompanyName LIKE '%' + @SearchText + '%'                  
                OR CJCT.JobTitle LIKE '%' + @SearchText + '%'                  
                OR CJCT.Location LIKE '%' + @SearchText + '%'                  
              )                  
    )                
    --------------------------------------------------------------------                
    -- 2. INSERT PAGED DATA INTO TEMP TABLE                
    --------------------------------------------------------------------                
    SELECT * INTO #PagedData                
    FROM                 
    (                
        SELECT *, (SELECT COUNT(*) FROM FilteredData) AS TotalCount                  
        FROM FilteredData                  
        ORDER BY CreatedDate DESC                  
        OFFSET @StartRow ROWS                
        FETCH NEXT @PageSize ROWS ONLY                  
    ) AS P;                
                
        
    --------------------------------------------------------------------                
    -- 3. RETURN FIRST RESULT SET                
    --------------------------------------------------------------------                
    SELECT * FROM #PagedData;                
                
                  
    --------------------------------------------------------------------                
    -- 4. RETURN STATUS TABLE FOR ONLY RETURNED IDs                
    --------------------------------------------------------------------                
         WITH LatestStatus AS               
(              
    SELECT                
        CJCS.CandidateJobCollectionStatusTxnID,                
        CJCS.CandidateJobCollectionTxnID,                
        CJCS.DirectJobStatusMasterID,                
        CJCS.StatusDate,                
        CJCS.IsActive,                
        CJCS.CreatedDate,                
        CJCS.CreatedBy,                
        CJCS.ModifiedDate,                
        CJCS.ModifedBy,                
        CJCS.LinkID,                
        DJSM.StatusName,     
  SortNumber  ,    
        ROW_NUMBER() OVER (              
            PARTITION BY CJCS.CandidateJobCollectionTxnID, CJCS.DirectJobStatusMasterID              
            ORDER BY CJCS.StatusDate DESC, CJCS.CandidateJobCollectionStatusTxnID DESC              
        ) AS rn              
    FROM CandidateJobCollectionStatusTxn CJCS WITH (NOLOCK)              
    INNER JOIN DirectJobStatusMaster DJSM WITH (NOLOCK)               
        ON CJCS.DirectJobStatusMasterID = DJSM.DirectJobStatusMasterID              
   INNER JOIN #PagedData PD                
        ON PD.CandidateJobCollectionTxnID = CJCS.CandidateJobCollectionTxnID              
    WHERE CJCS.IsActive = 1              
)              
SELECT *              
FROM LatestStatus              
WHERE rn = 1              
ORDER BY StatusDate DESC;              
              
              
    DROP TABLE #PagedData;                
END;

GO

