      
      
CREATE PROCEDURE[dbo].[Usp_SC_GetAll_Candidate_Skills]      
-- =============================================      
-- Author:  Aravindhan Ravi      
-- Create date: 08-Apr-2022      
-- Description: Get all Skills with count for my candidate matched with Requirement       
-- EXEC Usp_SC_GetAll_Candidate_Skills 49547,'PotentialMatches'      
-- =============================================      
-- Modified By : Aravindhan        
-- Modified Date :06-May-2022       
-- Description : Included search for Qualified submission skills for given requirement       
-- =============================================      
-- =============================================      
-- Author:  Aravindhan      
-- Create date: 20-Jun-2022      
-- Description: Included CandidateType filter      
-- EXEC Usp_SC_GetAll_Candidate_Skills 49547,'QualifiedSubmission'      
-- =============================================      
-- Author:  Aravindhan      
-- Create date: 29-Jun-2022      
-- Description: Included ClientID       
-- EXEC Usp_SC_GetAll_Candidate_Skills 46191,3462,'QualifiedSubmission'      
-- =============================================     
-- Author:  Aravindhan        
-- Create date: 04-Jul-2025       
-- Changes: Updated where clause in Qualified submission    
--EXEC Usp_SC_GetAll_Candidate_Skills 129306,514,'QualifiedSubmission'   
-- =============================================     
-- Author:  Aravindhan        
-- Create date: 06-Jul-2025       
-- Changes: changes made for ALL count  
--EXEC Usp_SC_GetAll_Candidate_Skills 129306,514,'ALL'  


-- =============================================     
@RequirementID AS INT = 0,      
@ClientID INT = 0,      
@CandidateType VARCHAR(50) = null      
      
AS      
BEGIN      
 BEGIN TRY      
   SET NOCOUNT ON;      
    --SELECT @ClientID=ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID      
    BEGIN      
   IF @CandidateType = 'PotentialMatches'   
   SELECT 
        'ALL' AS Label,
        0 AS Id,
        COUNT(DISTINCT Rmatch.CandidateID) AS [Count]
    FROM RequirementMaster REQ
    INNER JOIN ResumeMatch Rmatch WITH (NOLOCK)
        ON REQ.RequirementID = Rmatch.RequirementID
    WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID

    UNION
 SELECT       
   DISTINCT SM.SkillName AS Label, 0 AS Id, count(Rmatch.CandidateID) AS [Count]        
   FROM Requirementmaster REQ      
  INNER JOIN Resumematch Rmatch WITH (NOLOCK)       
   ON REQ.RequirementID = Rmatch.RequirementID      
  INNER JOIN CandidateResume CR WITH (NOLOCK)       
   ON Rmatch.CandidateID = CR.CandidateID      
  INNER JOIN ResumeSkills RS WITH (NOLOCK)       
   ON CR.ResumeID = RS.ResumeID      
  LEFT join SkillDetail SD WITH (NOLOCK)       
   ON RS.SkillsID = SD.SkillsID      
  LEFT join SkillMaster SM WITH (NOLOCK)       
   ON SD.SkillID = SM.SkillID      
WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID AND SM.SkillID IS NOT NULL      
GROUP BY SM.SkillName      
      
ORDER BY  [Count] Desc      
   END      
    BEGIN      
   IF @CandidateType = 'QualifiedSubmission' 
   
    SELECT 
         'ALL' AS Label,
        0 AS Id,
        COUNT(DISTINCT TSubmission.CandidateID) AS [Count]
    FROM vw_Submission TSubmission WITH (NOLOCK)
    INNER JOIN RequirementMaster RM WITH (NOLOCK)
        ON RM.RequirementID = TSubmission.RequirementID
    WHERE TSubmission.RequirementID = @RequirementID 
      AND RM.ClientID = @ClientID 
      AND TSubmission.SubmissionStatus = 2 
      AND TSubmission.ActionID NOT IN (8, 9, 10)

    UNION

  SELECT       
   DISTINCT SM.SkillName AS Label, 0 AS Id, count(TSubmission.CandidateID) AS [Count]                        
    FROM vw_Submission TSubmission WITH (NOLOCK)           
   INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = TSubmission.RequirementID               
  INNER JOIN CandidateResume CR WITH (NOLOCK)       
   ON TSubmission.CandidateID = CR.CandidateID      
  INNER JOIN ResumeSkills RS WITH (NOLOCK)       
   ON CR.ResumeID = RS.ResumeID      
  LEFT join SkillDetail SD WITH (NOLOCK)       
   ON RS.SkillsID = SD.SkillsID      
  LEFT join SkillMaster SM WITH (NOLOCK)       
   ON SD.SkillID = SM.SkillID      
WHERE TSubmission.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND SM.SkillID IS NOT NULL     
AND  TSubmission.SubmissionStatus  = 2   AND TSubmission.ActionID NOT IN (8, 9,10)  
    
GROUP BY SM.SkillName       
      
ORDER BY  [Count] Desc      
   END      
   BEGIN      
   IF @CandidateType = 'All'     
   SELECT 
        'ALL' AS Label,
        0 AS Id,
        (
            SELECT COUNT(DISTINCT Rmatch.CandidateID)
            FROM RequirementMaster REQ
            INNER JOIN ResumeMatch Rmatch WITH (NOLOCK) 
                ON REQ.RequirementID = Rmatch.RequirementID
            WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID
        ) +
        (
            SELECT COUNT(DISTINCT TSubmission.CandidateID)
            FROM vw_Submission TSubmission WITH (NOLOCK)
            INNER JOIN RequirementMaster RM WITH (NOLOCK)
                ON RM.RequirementID = TSubmission.RequirementID
            WHERE TSubmission.RequirementID = @RequirementID 
              AND RM.ClientID = @ClientID 
              AND TSubmission.SubmissionStatus = 2 
              AND TSubmission.ActionID NOT IN (8, 9, 10)
        ) AS [Count]

    UNION
 SELECT      
   
   DISTINCT SM.SkillName AS Label, 0 AS Id, count(Rmatch.CandidateID) AS [Count]        
   FROM Requirementmaster REQ      
  INNER JOIN Resumematch Rmatch WITH (NOLOCK)       
   ON REQ.RequirementID = Rmatch.RequirementID      
  INNER JOIN CandidateResume CR WITH (NOLOCK)       
   ON Rmatch.CandidateID = CR.CandidateID      
  INNER JOIN ResumeSkills RS WITH (NOLOCK)       
   ON CR.ResumeID = RS.ResumeID      
  LEFT join SkillDetail SD WITH (NOLOCK)       
   ON RS.SkillsID = SD.SkillsID      
  LEFT join SkillMaster SM WITH (NOLOCK)       
   ON SD.SkillID = SM.SkillID      
WHERE REQ.RequirementID = @RequirementID AND REQ.ClientID = @ClientID AND  SM.SkillID IS NOT NULL      
GROUP BY SM.SkillName      
      
UNION ALL      
      
SELECT       
   DISTINCT SM.SkillName AS Label, 0 AS Id, count(TSubmission.CandidateID) AS [Count]          
--   FROM dbo.Selection AS S WITH (NOLOCK)       
--   INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID      
--   INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID       
--   INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID       
--   INNER JOIN dbo.SubmissionMaster AS SBM WITH (NOLOCK) ON SBM.SubmissionID = ST.SubmissionID      
--   INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = S.RequirementID          
--  INNER JOIN CandidateResume CR WITH (NOLOCK)       
--   ON S.CandidateID = CR.CandidateID      
--  INNER JOIN ResumeSkills RS WITH (NOLOCK)       
--   ON CR.ResumeID = RS.ResumeID      
--  LEFT join SkillDetail SD WITH (NOLOCK)       
--   ON RS.SkillsID = SD.SkillsID      
--  LEFT join SkillMaster SM WITH (NOLOCK)       
--   ON SD.SkillID = SM.SkillID      
--WHERE S.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND SM.SkillID IS NOT NULL AND      
--(SS.ActionID >= 3) AND (SS.ActionID NOT IN (8, 9)) AND SBM.SubmissionStatus in (1,2)     
          
        
    FROM vw_Submission TSubmission WITH (NOLOCK)           
   INNER JOIN dbo.RequirementMaster AS RM  WITH (NOLOCK) ON  RM.RequirementID = TSubmission.RequirementID               
  INNER JOIN CandidateResume CR WITH (NOLOCK)       
   ON TSubmission.CandidateID = CR.CandidateID      
  INNER JOIN ResumeSkills RS WITH (NOLOCK)       
   ON CR.ResumeID = RS.ResumeID      
  LEFT join SkillDetail SD WITH (NOLOCK)       
   ON RS.SkillsID = SD.SkillsID      
  LEFT join SkillMaster SM WITH (NOLOCK)       
   ON SD.SkillID = SM.SkillID      
WHERE TSubmission.RequirementID = @RequirementID AND RM.ClientID = @ClientID AND SM.SkillID IS NOT NULL    
AND  TSubmission.SubmissionStatus  = 2   AND TSubmission.ActionID NOT IN (8,9,10)  
    
GROUP BY SM.SkillName    
      
ORDER BY  [Count] Desc      
   END      
   SET NOCOUNT OFF;      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
    END CATCH;      
END

GO

