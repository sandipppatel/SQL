
CREATE VIEW [dbo].[VW_SC_SA_CandidateExperience]
AS
SELECT CR.CandidateID, ED.TotalYears, CASE WHEN ED.TotalYears <= 1 THEN 'Fresher/Entry Level'
				WHEN ED.TotalYears > 1 AND ED.TotalYears <=3 THEN '1 – 3 Years'
				WHEN ED.TotalYears > 3 AND ED.TotalYears <=5 THEN '4 – 5 Years'
				WHEN ED.TotalYears > 5 AND ED.TotalYears <=10 THEN '6 – 10 Years' 
				WHEN ED.TotalYears > 10 THEN '10 + Years' END Experience, 
				CA.CityName, CA.StateName
  					FROM ExperienceDetail ed WITH(NOLOCK)
  						INNER JOIN ResumeExperiences RS WITH(NOLOCK) 
  							ON rs.ExperiencesID=ed.ExperiencesID
  						INNER JOIN CandidateResume cr WITH(NOLOCK) 
  							ON cr.ResumeID=rs.ResumeID
						INNER JOIN [dbo].[View_Candidate_Address] CA WITH(NOLOCK) 
							ON CA.CandidateID = CR.CandidateID
  							WHERE  ed.CompanyID=14 and TotalYears is not null

GO

