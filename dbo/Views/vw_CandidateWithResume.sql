  
CREATE VIEW [dbo].[vw_CandidateWithResume]  
AS  
     SELECT DISTINCT  
            CM.CandidateID  
     FROM CandidateMaster CM WITH (NOLOCK)  
          INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID  
  WHERE (CR.ResumeContent IS NOT NULL OR CR.ResumeContent <> '')  
     UNION  
     SELECT DISTINCT  
            CM.CandidateID  
     FROM CandidateMaster CM WITH (NOLOCK)  
          INNER JOIN SubmissionResume SR WITH (NOLOCK) ON SR.CandidateID = CM.CandidateID;

GO

