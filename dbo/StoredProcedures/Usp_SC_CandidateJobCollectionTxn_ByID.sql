CREATE PROCEDURE Usp_SC_CandidateJobCollectionTxn_ByID          
-- =============================================          
-- Author:  Suchit Khunt          
-- Create date: 11-11-2025          
-- Description: Get data in Candidate Job Collection Txn           
-- EXEC Usp_SC_CandidateJobCollectionTxn_ByID 114        
-- =============================================          
@CandidateJobCollectionTxnID INT           
AS          
BEGIN          
    SET NOCOUNT ON;          
          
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
        CJCT.ModifiedDate,          
        CJCT.ModifedBy,          
        CJCT.LinkID   ,    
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
    WHERE CJCT.CandidateJobCollectionTxnID = @CandidateJobCollectionTxnID;         
         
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
  UM.DisplayUserName AS CreatedByName,  
        ROW_NUMBER() OVER (      
            PARTITION BY CJCS.DirectJobStatusMasterID      
            ORDER BY CJCS.StatusDate DESC, CJCS.CandidateJobCollectionStatusTxnID DESC      
        ) AS rn        
    FROM CandidateJobCollectionStatusTxn CJCS WITH (NOLOCK)      
    INNER JOIN DirectJobStatusMaster DJSM WITH (NOLOCK)       
        ON CJCS.DirectJobStatusMasterID = DJSM.DirectJobStatusMasterID      
  LEFT JOIN UserMaster UM WITH(NOLOCK) ON CJCS.CreatedBy = UM.UserID  
    WHERE CJCS.CandidateJobCollectionTxnID = @CandidateJobCollectionTxnID      
      AND CJCS.IsActive = 1      
)      
SELECT *      
FROM LatestStatus      
WHERE rn = 1      
ORDER BY StatusDate DESC;      
      
END;

GO

