
CREATE PROCEDURE [Beta_Usp_Career_Get_Candidate_ResumeTab]

/*
Author		:	Shailesh Desai
Created ON.	:	17-Aug-2023
Description :	Candidate Resume for individual candidate
Parameter	:	EXEC [Beta_Usp_Career_Get_Candidate_Resume] 1248636--1205722--1098858 --1242506--1242507--1242506----952789
   
*/

@ID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
              --List of Candidate Resumes
             SELECT sr.ResumeID,
                  sr.FileName,
                    sr.CreatedDate
             FROM SubmissionResume sr WITH (NOLOCK)
             WHERE sr.CandidateID = @ID;
			              
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

