

CREATE VIEW [dbo].[VW_SC_SA_CandidateEducation]
AS
SELECT CR.CandidateID, ED.DEgreeName, InstitutionName, EducationDetails,PassingYear ,
				CA.CityName, CA.StateName
  					FROM [dbo].[ResumeEducation] ed (NOLOCK)
  						INNER JOIN CandidateResume cr WITH(NOLOCK) 
  							ON cr.ResumeID = ed.ResumeID
						INNER JOIN [dbo].[View_Candidate_Address] CA WITH(NOLOCK) 
							ON CA.CandidateID = CR.CandidateID
  							WHERE  ed.CompanyID=14 and ED.DEgreeName is not null and ED.DEgreeName <> '' and ED.DEgreeName <> '0'

GO

