CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_Candidate_Status_PartnerJobs]              
-- =============================================             
-- Author  : Haresh Kyada    
-- Create date : 17 NOV 2025           
-- Description : Get Candidate Hiring status for Support Provider Linked Procedure for HW DB             
-- EXEC [Usp_SC_SupportProvider_Candidate_Status_PartnerJobs]  2781,1,10             
-- =============================================    
  
           
@CandidateID INT=0,           
@PageNo Int=1,             
@PageSize Int=10          
AS             
BEGIN             
SET NOCOUNT ON;             
 BEGIN TRY             
               
--  --set @SupportProviderID=1             
             
  DECLARE @FirstRec INT             
     SELECT @FirstRec = (@PageNo - 1) * @PageSize;             
   
SELECT   
 Count(1)Over() TotalCount  
 ,xTxn.CandidateJobCollectionTxnID as RequirementID  
 ,cm.CandidateID  
 ,cm.FirstName+' '+cm.LastName as CandidateName  
 ,xTxn.JobTitle as JobTitleText  
 ,xTxn.Description  
 ,xTxn.CompanyName  
 ,xTxn.CandidateJobCollectionTxnID  
    ,applied.StatusDate AS AppliedDate  
 ,applied.DirectJobStatusMasterID as AppliedStatusID  
 ,applied.AppliedBy  
  
 ,interview.StatusDate as InterviewDate  
 ,interview.DirectJobStatusMasterID as InterviewStatusID  
 ,interview.InterviewBy  
  
 ,hired.StatusDate as HiredDate  
 ,hired.DirectJobStatusMasterID as HiringStatusID  
 ,hired.HiredBy  
  
 ,notSelected.StatusDate as NotSelectedDate  
 ,notSelected.DirectJobStatusMasterID as NotSelectedStausID  
 ,notSelected.NotSelectedBy  
  
 ,NotInterested.StatusDate as NotInterestedDate  
 ,NotInterested.DirectJobStatusMasterID as NotInterestedID  
 ,NotInterested.NotInteresteBy  
 ,AppliedBySelf  
FROM CandidateJobCollectionTxn xTxn WITH(NOLOCK)  
LEFT JOIN (  
    SELECT CandidateJobCollectionTxnID, DirectJobStatusMasterID,StatusDate,CreatedBy,CreatedDate,AppliedBy,AppliedBySelf  
    FROM (  
        SELECT   
            cJtxn.CandidateJobCollectionTxnID,  
   cJtxn.DirectJobStatusMasterID,  
            cJtxn.StatusDate,  
   cJtxn.CreatedBy,  
   cJtxn.CreatedDate,  
   COALESCE(c.FirstName,u.DisplayUserName) AS AppliedBy,  
   CASE WHEN cJtxn.CreatedBy = c.CandidateID THEN 1 ELSE 0 END as AppliedBySelf,  
            ROW_NUMBER() OVER (  
                PARTITION BY cJtxn.CandidateJobCollectionTxnID   
                ORDER BY cJtxn.StatusDate DESC  
            ) AS rn  
        FROM CandidateJobCollectionStatusTxn cJtxn WITH(NOLOCK)  
  INNER JOIN CandidateJobCollectionTxn cTxn WITH(NOLOCK)  
   ON cTxn.CandidateJobCollectionTxnID=cJtxn.CandidateJobCollectionTxnID  
  -- Join CandidateMaster if CreatedBy is a Candidate  
  LEFT JOIN UserMaster u WITH(NOLOCK)   
   ON cJtxn.CreatedBy = u.UserID  
        AND cJtxn.CreatedBy !=cTxn.CandidateID  
  LEFT JOIN CandidateMaster c   
        ON cJtxn.CreatedBy = c.CandidateID           
       WHERE DirectJobStatusMasterID = 1 AND cTxn.CandidateID=@CandidateID  
    ) t  
    WHERE rn = 1  
) applied   
    ON applied.CandidateJobCollectionTxnID = xTxn.CandidateJobCollectionTxnID  
LEFT JOIN (  
    SELECT CandidateJobCollectionTxnID, DirectJobStatusMasterID,StatusDate,CreatedBy,CreatedDate,InterviewBy  
    FROM (  
        SELECT   
            cJtxn.CandidateJobCollectionTxnID,  
   cJtxn.DirectJobStatusMasterID,  
            cJtxn.StatusDate,  
   cJtxn.CreatedBy,  
   cJtxn.CreatedDate,  
   COALESCE(c.FirstName,u.DisplayUserName) AS InterviewBy,  
            ROW_NUMBER() OVER (  
                PARTITION BY cJtxn.CandidateJobCollectionTxnID   
                ORDER BY cJtxn.StatusDate DESC  
            ) AS rn  
        FROM CandidateJobCollectionStatusTxn cJtxn WITH(NOLOCK)  
  INNER JOIN CandidateJobCollectionTxn cTxn WITH(NOLOCK)  
   ON cTxn.CandidateJobCollectionTxnID=cJtxn.CandidateJobCollectionTxnID  
  -- Join CandidateMaster if CreatedBy is a Candidate  
  LEFT JOIN UserMaster u WITH(NOLOCK)   
   ON cJtxn.CreatedBy = u.UserID  
        AND cJtxn.CreatedBy !=cTxn.CandidateID  
  LEFT JOIN CandidateMaster c   
   ON cJtxn.CreatedBy = c.CandidateID           
        WHERE DirectJobStatusMasterID =2 AND cTxn.CandidateID=@CandidateID  
    ) t  
    WHERE rn = 1  
) interview   
    ON interview.CandidateJobCollectionTxnID = xTxn.CandidateJobCollectionTxnID  
LEFT JOIN (  
    SELECT CandidateJobCollectionTxnID, DirectJobStatusMasterID,StatusDate,CreatedBy,CreatedDate,HiredBy  
    FROM (  
        SELECT   
            cJtxn.CandidateJobCollectionTxnID,  
   cJtxn.DirectJobStatusMasterID,  
            cJtxn.StatusDate,  
   cJtxn.CreatedBy,  
   cJtxn.CreatedDate,  
   COALESCE(c.FirstName,u.DisplayUserName) AS HiredBy,  
            ROW_NUMBER() OVER (  
                PARTITION BY cJtxn.CandidateJobCollectionTxnID   
                ORDER BY cJtxn.StatusDate DESC  
            ) AS rn  
         FROM CandidateJobCollectionStatusTxn cJtxn WITH(NOLOCK)  
  INNER JOIN CandidateJobCollectionTxn cTxn WITH(NOLOCK)  
   ON cTxn.CandidateJobCollectionTxnID=cJtxn.CandidateJobCollectionTxnID  
  -- Join CandidateMaster if CreatedBy is a Candidate  
  LEFT JOIN UserMaster u WITH(NOLOCK)   
   ON cJtxn.CreatedBy = u.UserID  
        AND cJtxn.CreatedBy !=cTxn.CandidateID  
  LEFT JOIN CandidateMaster c   
        ON cJtxn.CreatedBy = c.CandidateID           
        WHERE DirectJobStatusMasterID =3 AND cTxn.CandidateID=@CandidateID  
    ) t  
    WHERE rn = 1  
) hired   
    ON hired.CandidateJobCollectionTxnID = xTxn.CandidateJobCollectionTxnID  
LEFT JOIN (  
    SELECT CandidateJobCollectionTxnID, DirectJobStatusMasterID,StatusDate,CreatedBy,CreatedDate,NotSelectedBy  
    FROM (  
        SELECT   
            cJtxn.CandidateJobCollectionTxnID,  
   cJtxn.DirectJobStatusMasterID,  
            cJtxn.StatusDate,  
   cJtxn.CreatedBy,  
   cJtxn.CreatedDate,  
   COALESCE(c.FirstName,u.DisplayUserName) AS NotSelectedBy,  
            ROW_NUMBER() OVER (  
                PARTITION BY cJtxn.CandidateJobCollectionTxnID   
                ORDER BY cJtxn.StatusDate DESC  
            ) AS rn  
         FROM CandidateJobCollectionStatusTxn cJtxn WITH(NOLOCK)  
  INNER JOIN CandidateJobCollectionTxn cTxn WITH(NOLOCK)  
   ON cTxn.CandidateJobCollectionTxnID=cJtxn.CandidateJobCollectionTxnID  
  -- Join CandidateMaster if CreatedBy is a Candidate  
  LEFT JOIN UserMaster u WITH(NOLOCK)   
   ON cJtxn.CreatedBy = u.UserID  
        AND cJtxn.CreatedBy !=cTxn.CandidateID  
  LEFT JOIN CandidateMaster c   
        ON cJtxn.CreatedBy = c.CandidateID           
        WHERE DirectJobStatusMasterID =4 AND cTxn.CandidateID=@CandidateID  
    ) t  
    WHERE rn = 1  
) notSelected   
    ON notSelected.CandidateJobCollectionTxnID = xTxn.CandidateJobCollectionTxnID  
LEFT JOIN (  
    SELECT CandidateJobCollectionTxnID, DirectJobStatusMasterID,StatusDate,CreatedBy,CreatedDate,NotInteresteBy  
    FROM (  
        SELECT   
            cJtxn.CandidateJobCollectionTxnID,  
   cJtxn.DirectJobStatusMasterID,  
            cJtxn.StatusDate,  
   cJtxn.CreatedBy,  
   cJtxn.CreatedDate,  
   COALESCE(c.FirstName,u.DisplayUserName) AS NotInteresteBy,  
            ROW_NUMBER() OVER (  
                PARTITION BY cJtxn.CandidateJobCollectionTxnID   
                ORDER BY cJtxn.StatusDate DESC  
            ) AS rn  
        FROM CandidateJobCollectionStatusTxn cJtxn WITH(NOLOCK)  
  INNER JOIN CandidateJobCollectionTxn cTxn WITH(NOLOCK)  
   ON cTxn.CandidateJobCollectionTxnID=cJtxn.CandidateJobCollectionTxnID  
  -- Join CandidateMaster if CreatedBy is a Candidate  
  LEFT JOIN UserMaster u WITH(NOLOCK)   
   ON cJtxn.CreatedBy = u.UserID  
        AND cJtxn.CreatedBy !=cTxn.CandidateID  
  LEFT JOIN CandidateMaster c   
        ON cJtxn.CreatedBy = c.CandidateID           
        WHERE DirectJobStatusMasterID =5 AND cTxn.CandidateID=@CandidateID  
    ) t  
    WHERE rn = 1  
) NotInterested   
    ON NotInterested.CandidateJobCollectionTxnID = xTxn.CandidateJobCollectionTxnID  
inner join CandidateMaster CM WITH(NOLOCK)  
 ON CM.CandidateID=xTxn.CandidateID  
WHERE xTxn.CandidateID = @CandidateID  
  
ORDER BY xTxn.CandidateJobCollectionTxnID DESC  
OFFSET @FirstRec ROWS  
FETCH NEXT @PageSize ROWS ONLY;  
             
 END TRY             
 BEGIN CATCH                 
     EXEC uspErrorHandling;             
 END CATCH;             
SET NOCOUNT OFF;             
END

GO

