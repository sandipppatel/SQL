

CREATE PROCEDURE [Usp_SC_Get_CandidateBasicDetailsById]
-- =============================================
-- Author:		Aravindhan
-- Create date:	03-Jun-2022
-- Description:	Candidates basic detail by its id
-- Parameters:		Exec Usp_SC_Get_CandidateBasicDetailsById  @CandidateID=10783
-- Altered to add view for Hiring status and clientID by Aravindhan on 15-May-2023
-- =============================================
-- Included ResumeId on 14-Jul-2022 by Aravindhan 
@CandidateID INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT cbd.CandidateID,
                    cbd.Email,                    
                    cbd.CandidateName,
					cbd.FirstName,
					cbd.LastName,
					SR.ResumeId,
					IsCurrentHired=CASE WHEN Hired.CandidateID>0 THEN 1 ELSE 0 END,
					Hired.ClientID,
					CM.ClientName
             FROM vw_CandidateBasicDetail cbd WITH (NOLOCK)   
			 LEFT JOIN SubmissionResume  SR WITH (NOLOCK) 
				ON  SR.CandidateID = cbd.CandidateID
			LEFT JOIN vw_SC_CurrentHiredCandidateList Hired
				ON hired.CandidateID=cbd.CandidateID 
			LEFT JOIN ClientMaster CM
				ON CM.ClientID=Hired.ClientID        
             WHERE cbd.CandidateID = @CandidateID                   
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

