      
      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_Candidate_Location]      
-- =============================================      
-- Author:  Aravindhan      
-- Create date: 06-Apr-2022      
-- Description: Get all status with count for candidate      
-- EXEC Usp_SC_GetAll_Candidate_Location 303,'PotentialMatches'      
-- =============================================      
-- Author:  Aravindhan      
-- Create date: 29-Jun-2022      
-- Description: Included ClientID       
-- EXEC Usp_SC_GetAll_Candidate_Location 46191,3462,'QualifiedSubmission'      

-- Author:  Aravindhan      
-- Create date: 04-Jul-2025     
-- Changes: Updated where clause in Qualified submission    

      
@RequirementID AS INT = 0,      
@ClientID INT = 0,      
@CandidateType VARCHAR(50) = null    
    
      
AS      
BEGIN      
 BEGIN TRY      
   SET NOCOUNT ON;      
       
      
   BEGIN      
   IF @CandidateType = 'PotentialMatches'         
  SELECT       
   VCA.CityID AS Id,      
   ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label,       
    Count(VCA.CandidateID)  AS [Count]      
   FROM vw_SC_Candidate_Address VCA      
  INNER JOIN ResumeMatch RMatch WITH (NOLOCK)      
   ON RMatch.CandidateID = VCA.CandidateID       
  INNER JOIN RequirementMaster RM WITH (NOLOCK)      
   ON RM.RequirementID = RMatch.RequirementID        
  WHERE  VCA.CityID IS NOT NULL and RM.RequirementID = @RequirementID AND RM.CLientID = @ClientID -- AND RM.CompanyID = @CompanyID    
   Group BY VCA.CityID, ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, ''), Rm.RequirementID       
   ORDER BY Count(VCA.CandidateID) DESC      
   END      
      
   BEGIN      
   IF @CandidateType = 'QualifiedSubmission'      
   SELECT       
   VCA.CityID AS Id,      
   ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label,       
    Count(VCA.CandidateID)  AS [Count]      
   FROM vw_SC_Candidate_Address VCA          
   INNER JOIN vw_Submission TSubmission WITH (NOLOCK)      
   ON TSubmission.CandidateID = VCA.CandidateID                      
    AND  VCA.CityID IS NOT NULL and TSubmission.RequirementID = @RequirementID AND TSubmission.ClientID = @ClientID  
 AND TSubmission.SubmissionStatus = 2  AND TSubmission.ActionID NOT IN (8, 9,10)
 -- AND RM.CompanyID = @CompanyID  
   Group BY VCA.CityID, ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, ''), TSubmission.RequirementID     
    ORDER BY Count(VCA.CandidateID) DESC      
   END      
      
   BEGIN      
   IF @CandidateType = 'All'      
   SELECT       
   VCA.CityID AS Id,      
   ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label,       
    Count(VCA.CandidateID)  AS [Count]      
   FROM vw_SC_Candidate_Address VCA      
   INNER JOIN vw_Submission TSubmission WITH (NOLOCK)      
   ON TSubmission.CandidateID = VCA.CandidateID                    
    AND  VCA.CityID IS NOT NULL and TSubmission.RequirementID = @RequirementID AND TSubmission.ClientID = @ClientID  
 AND TSubmission.SubmissionStatus = 2 AND TSubmission.ActionID NOT IN (8, 9,10)
   Group BY VCA.CityID, ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, ''), TSubmission.RequirementID      
UNION      
  SELECT       
   VCA.CityID AS Id,      
   ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label,       
    Count(VCA.CandidateID)  AS [Count]      
   FROM vw_SC_Candidate_Address VCA      
  INNER JOIN ResumeMatch RMatch WITH (NOLOCK)      
   ON RMatch.CandidateID = VCA.CandidateID       
  INNER JOIN RequirementMaster RM WITH (NOLOCK)      
   ON RM.RequirementID = RMatch.RequirementID        
  WHERE  VCA.CityID IS NOT NULL and RM.RequirementID = @RequirementID AND RM.CLientID = @ClientID       
   Group BY VCA.CityID, ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, ''), Rm.RequirementID ORDER BY Count(VCA.CandidateID) DESC      
   END      
      
      
   SET NOCOUNT OFF;      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
    END CATCH;      
END

GO

