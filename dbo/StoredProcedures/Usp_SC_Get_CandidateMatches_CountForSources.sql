      
      
CREATE PROCEDURE [dbo].[Usp_SC_Get_CandidateMatches_CountForSources]      
-- =============================================      
-- Author: vishakha Thorave      
-- Create date: 03/17/2022      
-- Description: send email alert based on subscirbe score set      
--- EXEC Usp_SC_Get_CandidateMatches_CountForSources 42506,115,1      
--- EXEC Usp_SC_Get_CandidateMatches_CountForSources 128838,254,14     
      
-- Revised History:      
--  Name : Vishakha thorave      
-- Date : 05/02/2022      
-- DESC :To find and update SourceAbled logged in clientid into sourcepros      
-- =============================================      
--  Name : Aravindhan       
-- Date : 21-Jul-2022      
-- DESC : Changes in TotalCandidates       
-- =============================================      
--  Name : Aravindhan       
-- Date : 09-Aug-2022      
-- DESC : Changes in Potential Matches Count (candidate will not be considered in Potential matches if moved to interview staging)       
-- =============================================      
@RequirementID INT = 0,      
@ClientID INT = 0,  
@CompanyID INT=14  
AS      
 BEGIN      
  BEGIN TRY      
   SET NOCOUNT ON;      
      DECLARE @SPCLientID INT=0      
      SELECT @SPCLientID =@ClientID --FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID  
	  
      SELECT      
       COALESCE(COUNT(CASE WHEN SS.ActionID= 3 AND SM.SubmissionStatus = 2 THEN SS.ActionID  END),0) AS 'Submission'      
       ,COALESCE(COUNT(CASE WHEN SS.ActionID  = 3 AND SM.SubmissionStatus = 1 THEN SS.ActionID  END),0) AS 'ReadyToSubmit'      
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 4 THEN SS.ActionID  END),0) AS 'Shortlisted'       
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 5 THEN SS.ActionID  END),0) AS 'Interview'      
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 6 THEN SS.ActionID  END),0) AS 'Offered'      
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 7 THEN SS.ActionID  END),0) AS 'Accepted'      
       ,COALESCE(COUNT(CASE SS.ActionID  WHEN 9 THEN SS.ActionID  END),0) AS 'Rejected'      
       ,PotentialMatches = ISNULL((SELECT COUNT(CD.CandidateID) FROM ResumeMatch RSM WITH (NOLOCK)      
        INNER JOIN CandidateMaster CD WITH (NOLOCK)       
         ON RSM.CandidateID =CD.CandidateID      
         WHERE RSM.RequirementID = @RequirementID),0)      
       ,QualifiedSubmissions = ISNULL((SELECT SUM(TotalSubmission)      
        FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)      
        WHERE TSubmission.RequirementID = @RequirementID), 0),      
       TotalCandidates=      
         COALESCE(COUNT(CASE SS.ActionID  WHEN 4 THEN SS.ActionID  END),0)       
        +COALESCE(COUNT(CASE SS.ActionID  WHEN 5 THEN SS.ActionID  END),0)       
        +COALESCE(COUNT(CASE SS.ActionID  WHEN 6 THEN SS.ActionID  END),0)      
        +COALESCE(COUNT(CASE SS.ActionID  WHEN 7 THEN SS.ActionID  END),0)       
        +COALESCE(COUNT(CASE SS.ActionID  WHEN 9 THEN SS.ActionID  END),0)      
        +ISNULL((SELECT COUNT(CD.CandidateID) FROM ResumeMatch RSM WITH (NOLOCK)      
        INNER JOIN CandidateMaster CD WITH (NOLOCK)       
          ON RSM.CandidateID =CD.CandidateID      
          WHERE RSM.RequirementID = @RequirementID      
         AND CD.CandidateID NOT IN (SELECT candidateID from selection WITH (NOLOCK) Where RequirementID = @RequirementID)      
          ),0)               
        +ISNULL((SELECT SUM(TotalSubmission)      
        FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)      
        WHERE TSubmission.RequirementID = @RequirementID), 0)      
      FROM requirementMAster RM  WITH (NOLOCK)      
      LEFT JOIN Selection S WITH (NOLOCK)      
       ON RM.RequirementID = S.RequirementID      
      LEFT JOIN SingleSelection SS WITH (NOLOCK)      
       ON SS.SelectionID=s.SelectionID      
      LEFT JOIN MultipleSelection MSub WITH (NOLOCK)      
       ON MSub.SelectionID = SS.SelectionID AND MSub.ActionTaken=3      
      LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)      
       ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID      
      LEFT JOIN SubmissionMaster SM WITH (NOLOCK)      
       ON SM.SubmissionID = sTxn.SubmissionID      
      WHERE RM.RequirementID = @RequirementID       
      AND rm.ClientID =@SPCLientID        
   AND RM.CompanyID=@CompanyID  
      GROUP BY rm.RequirementID      
              
      END TRY      
      BEGIN CATCH      
    EXEC uspErrorHandling;      
      END CATCH;      
END;

GO

