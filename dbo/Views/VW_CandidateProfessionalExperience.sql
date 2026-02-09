
CREATE VIEW [dbo].[VW_CandidateProfessionalExperience]
AS
SELECT CR.CandidateID,   ISNULL([Achievements],'') as [Achievements]
			   , ISNULL([LinkedInProfileUrl],'') as [LinkedInProfileUrl]
			   , ISNULL([Certification],'') as [Certification]
			   , ISNULL([AverageStay],'') as [AverageStay]
			   , ISNULL([GapPeriod],'') as [GapPeriod]
  					FROM [dbo].[CandidateProfessionalExperienceDetails] ed WITH(NOLOCK)
  						INNER JOIN ResumeExperiences RS WITH(NOLOCK) 
  							ON rs.ExperiencesID=ed.ExperiencesID
  						INNER JOIN CandidateResume cr WITH(NOLOCK) 
  							ON cr.ResumeID=rs.ResumeID 
  							WHERE  ed.CompanyID=1

GO

