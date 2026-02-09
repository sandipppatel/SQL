
CREATE PROCEDURE [Usp_SC_Get_CandidateBasicDetailsByEmail]
-- =============================================
-- Author:		Suchit
-- Create date:	14-04-2023
-- Description:	Candidates basic detail by email
-- EXEC Usp_SC_Get_CandidateBasicDetailsByEmail 'se-1@rangam.com'
-- ============================================= 
@Email VARCHAR(255) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT cbd.CandidateID,
                    cbd.Email,                    
                    cbd.CandidateName,
					cbd.FirstName,
					cbd.LastName,
					SR.ResumeId
             FROM vw_CandidateBasicDetail cbd WITH (NOLOCK)   
			 LEFT JOIN SubmissionResume  SR WITH (NOLOCK) 
				ON  SR.CandidateID = cbd.CandidateID           
             WHERE cbd.Email = @Email                   
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

