CREATE PROCEDURE [Beta_Usp_Career_Candidate_UnSubscribe] 

/*
Author		:	Shailesh Desai
Created ON.	:	15/05/2020
Description :	Candidate UnSubScribe Info
Parameter	:	exec [Beta_Usp_Career_Candidate_UnSubscribe] 'shaileshdesai@rangam.com'
*/

@Email    NVARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             
                     SELECT DISTINCT
                            CF.FlagID
			      FROM CandidateMaster cand WITH (NOLOCK)
                          LEFT JOIN CandidatePortal cp WITH (NOLOCK) ON cp.CandidateID = cand.CandidateID                          
                          LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = cand.CandidateID                          
                     WHERE cand.Email = @Email                          
                           AND CF.FlagID = 11
                          -- AND (CF.FlagID NOT IN(11, 4) OR CF.FlagID IS NULL); -- Cooment By Shailesh Desai for Send Forgot Password email to Candidate
                 
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

