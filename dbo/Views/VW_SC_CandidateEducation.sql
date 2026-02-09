CREATE VIEW [dbo].[VW_SC_CandidateEducation]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 14-Mar-2022
-- Description	: Get all Candidate Education 
-- =============================================

AS
SELECT CR.CandidateID, ED.DEgreeName, 
				CA.CityName, CA.StateName,ED.StartDate
  					FROM [dbo].[ResumeEducation] ed (NOLOCK)
  						INNER JOIN CandidateResume cr WITH(NOLOCK) 
  							ON cr.ResumeID = ed.ResumeID
						INNER JOIN [dbo].[View_Candidate_Address] CA WITH(NOLOCK) 
							ON CA.CandidateID = CR.CandidateID
  							WHERE   ED.DEgreeName is not null and ED.DEgreeName <> '' and ED.DEgreeName <> '0'
					AND NOT Exists(SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) 
						WHERE CF.FlagID IN (9,8,12) and  CF.CandidateID  = cr.CandidateID)

GO

