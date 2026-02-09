    
CREATE PROCEDURE [Usp_Get_Jobseerk_DashboardInfo]    
-- =============================================    
-- Author:  Suchit Khunt    
-- Create date: 12-11-2022    
-- Description: Get job seeker info for the dashboard    
-- EXEC Usp_Get_Jobseerk_DashboardInfo 12140    
/*    
History    
-----------------    
Date		Name		Description    
19/12/22	Suchit		Submission Count Added    
12/29/25	Ravisha		PartnerAppliedJob Count Added       
*/    
-- =============================================    
@CandidateID AS INT = NULL    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY     
 DECLARE @PartnerAppliedJobCount INT = 0;        

  SET @PartnerAppliedJobCount  = (SELECT COUNT(cjs.CandidateJobCollectionStatusTxnID)         
 FROM CandidateJobCollectionStatusTxn cjs WITH(NOLOCK)        
 inner join CandidateJobCollectionTxn cjc WITH(NOLOCK) on        
 cjs.CandidateJobCollectionTxnID = cjc.CandidateJobCollectionTxnID        
 inner join DirectJobStatusMaster djs WITH(NOLOCK) on        
 cjs.DirectJobStatusMasterID = djs.DirectJobStatusMasterID        
 WHERE         
 cjc.CandidateID = @CandidateID        
 AND djs.StatusName = 'Applied');  

  SELECT     
   CM.CandidateID    
   ,CM.FirstName    
   ,CM.MiddleName    
   ,CM.LastName    
   ,CM.CreatedDate    
       
   ,VD.CityName    
   ,VD.StateName    
   ,VD.CountryShortName    
      
   ,(SELECT COUNT(CandidateRequirementActivityTxnID) from CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND JobActivityTypeID = 1) AS AppliedJobs    
   ,(SELECT COUNT(CandidateRequirementActivityTxnID) from CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND JobActivityTypeID = 2) AS SavedJobs    
   ,(SELECT COUNT(s.SelectionID) FROM Selection  s WITH(NOLOCK)    
    INNER JOIN  SingleSelection ss WITH(NOLOCK) ON s.SelectionID = ss.SelectionID    
    INNER JOIN MultipleSelection ms WITH(NOLOCK) ON s.SelectionID = ms.SelectionID and ms.ActionTaken = 3    
    INNER JOIN SubmissionTXN st WITH(NOLOCK) ON ms.MultipleSelectionID = st.MultipleSelectionID    
    INNER JOIN SubmissionMaster sm WITH(NOLOCK) ON st.SubmissionID = sm.SubmissionID    
    WHERE sm.SubmissionStatus = 1 and s.CandidateID = @CandidateID) AS SubmittedJobs    
   ,(select count(CandidateJobAlertID) from CandidateJobAlert where CandidateID = @CandidateID ) AS JobAlerts       
   ,0 AS JobAlerts      
   ,@PartnerAppliedJobCount AS PartnerAppliedJobCount
  FROM     
   CandidateMaster CM WITH(NOLOCK)     
   LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK) ON CCT.CandidateID=CM.CandidateID    
   LEFT JOIN vw_SC_AddressDetail VD ON VD.AddressID=CCT.AddressID    
WHERE CM.CandidateID = @CandidateID    
 END TRY    
 BEGIN CATCH     
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

