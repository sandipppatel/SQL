CREATE PROCEDURE[dbo].[Usp_SC_LinkedServer_Get_Jobseerk_DashboardInfo]     
-- =============================================    
/*    
Author   : Haresh Kyada    
Created date : 09 FEB 2025    
Description  : Get Candidate Dashboard info    
Parameter  : EXEC [Usp_SC_LinkedServer_Get_Jobseerk_DashboardInfo] '0C580ED8-13DE-4085-85E7-2663B0D4FEB7'    
/* History    
Date   User    Description    
22 Sept 2025 Vaibhavi Raval  -- Added CompanyID filter to fetch correct CandidateIDs: @CandidateID (CompanyID=1), @SACandidateID (CompanyID=14)  
*/  
=============================================    
*/    
@LinkID VARCHAR(36)    
AS    
    BEGIN    
        BEGIN TRY    
            SET NOCOUNT ON;    
       
   DECLARE @CandidateID INT=0    
   DECLARE @SACandidateID INT=0    
    
   --select @CandidateID=CandidateID FROM dbo.CandidateMaster with(nolock) WHERE linkID=@LinkID    
   --select @SACandidateID=CandidateID FROM dbo.CandidateMaster with(nolock) WHERE linkID=@LinkID    
    
 -- Added companyID condition to bring both candidateID, in above query both were giving same candidateID  
   select @CandidateID=CandidateID FROM dbo.CandidateMaster with(nolock) WHERE linkID=@LinkID    
   AND CompanyID = 1  
   select @SACandidateID=CandidateID FROM dbo.CandidateMaster with(nolock) WHERE linkID=@LinkID    
   AND CompanyID = 14  
  
   DECLARE @Table as table(AppliedJobs int,SavedJobs int ,SubmittedJobs int)    
    
   INSERT INTO @Table(AppliedJobs,SavedJobs,SubmittedJobs)    
   SELECT (SELECT COUNT(CandidateRequirementActivityTxnID) from dbo.CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND JobActivityTypeID = 1) AS AppliedJobs    
   ,(SELECT COUNT(CandidateRequirementActivityTxnID) from dbo.CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @CandidateID AND JobActivityTypeID = 2) AS SavedJobs    
   ,(SELECT COUNT(s.SelectionID) FROM Selection  s WITH(NOLOCK)    
    INNER JOIN  dbo.SingleSelection ss WITH(NOLOCK) ON s.SelectionID = ss.SelectionID    
    INNER JOIN dbo.MultipleSelection ms WITH(NOLOCK) ON s.SelectionID = ms.SelectionID and ms.ActionTaken = 3    
    INNER JOIN dbo.SubmissionTXN st WITH(NOLOCK) ON ms.MultipleSelectionID = st.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster sm WITH(NOLOCK) ON st.SubmissionID = sm.SubmissionID    
    WHERE sm.SubmissionStatus = 1 and s.CandidateID = @CandidateID) AS SubmittedJobs    
   UNION ALL    
   SELECT (SELECT COUNT(CandidateRequirementActivityTxnID) from dbo.CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @SACandidateID AND JobActivityTypeID = 1) AS AppliedJobs    
   ,(SELECT COUNT(CandidateRequirementActivityTxnID) from dbo.CandidateRequirementActivityTxn WITH(NOLOCK) WHERE CandidateID = @SACandidateID AND JobActivityTypeID = 2) AS SavedJobs    
   ,(SELECT COUNT(s.SelectionID) FROM Selection  s WITH(NOLOCK)    
    INNER JOIN  dbo.SingleSelection ss WITH(NOLOCK) ON s.SelectionID = ss.SelectionID    
    INNER JOIN dbo.MultipleSelection ms WITH(NOLOCK) ON s.SelectionID = ms.SelectionID and ms.ActionTaken = 3    
    INNER JOIN dbo.SubmissionTXN st WITH(NOLOCK) ON ms.MultipleSelectionID = st.MultipleSelectionID    
    INNER JOIN dbo.SubmissionMaster sm WITH(NOLOCK) ON st.SubmissionID = sm.SubmissionID    
    WHERE sm.SubmissionStatus = 1 and s.CandidateID = @SACandidateID) AS SubmittedJobs    
    
   select AppliedJobs=Sum(AppliedJobs),SavedJobs=Sum(SavedJobs),SubmittedJobs=sum(SubmittedJobs),@LinkID as LinkID from @Table    
      END TRY    
        BEGIN CATCH    
            EXEC uspErrorHandling;    
        END CATCH;    
    END;

GO

