CREATE PROCEDURE [USP_Get_ARTIE_CandidateDetails]
-- =============================================
-- Author : Sunil Jadhav
-- Create date : 14-03-2023
-- Description : Select Candidate INFO 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- =============================================
--DECLARE
@CandidateID INT =0 
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
	 
         DECLARE @CAndidateInfo Table (
             CandidateID INT,
             JobTitleText VARCHAR(500),
             ExperienceStart DateTime ,
             ExperienceEnd DateTime,
             Degree VARCHAR(500),
             DegreeName VARCHAR(500),
             DegreeAbbrv VARCHAR(500),
             ExperienceYears DECIMAL (5,2),
             ExperienceDetails VARCHAR (MAX),
             SkillIDs VARCHAR (MAX)
             )

         INSERT INTO @CAndidateInfo (CandidateID,JobTitleText,ExperienceStart,ExperienceEnd,ExperienceYears,ExperienceDetails,SkillIDS)

            SELECT CPE.CandidateID, CPE.JobTitle AS JobTitleText, CPE.StartDate AS ExperienceStart, CPE.EndDate AS ExperienceEnd,
                   CPE.YearsOfExperience AS ExperienceYears, CPE.PastEmploymentDescription AS ExperienceDetails, CPE.SkillsID AS SkillIDs
		    FROM CandidatePastEmployment AS CPE 
		    WHERE CPE.CandidateID = @CandidateID

          ;WITH CTE  (Degree ,DegreeName ,DegreeAbbrv)
          AS( SELECT CASE WHEN RE.DegreeType ='' THEN NULL ELSE RE.DegreeType END, 
                                  CASE WHEN RE.DegreeName ='' THEN NULL ELSE RE.DegreeName END ,
          						CASE WHEN  RE.DegreeAbrreviation ='' THEN NULL ELSE RE.DegreeAbrreviation END 
                       FROM  CandidateResume AS CR 
          INNER JOIN ResumeEducation AS RE ON  RE.ResumeID = CR.ResumeID
          WHERE CR.CandidateID = @CandidateID)
          INSERT INTO @CAndidateInfo (Degree,DegreeName,DegreeAbbrv)
          SELECT * from CTE



            SELECT * FROM @CAndidateInfo


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

