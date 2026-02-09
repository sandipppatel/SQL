

CREATE PROCEDURE [USP_Get_ARTIE_CandidateDegree]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 18-04-2023
-- Description : Select Candidate Degree INFO 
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

          ;WITH CTE  (CandidateID ,Degree ,DegreeName ,DegreeAbbrv)
           AS( SELECT CR.CandidateID, 
		              CASE WHEN RE.DegreeType ='' THEN NULL ELSE RE.DegreeType END, 
                      CASE WHEN RE.DegreeName ='' THEN NULL ELSE RE.DegreeName END ,
          		      CASE WHEN  RE.DegreeAbrreviation ='' THEN NULL ELSE RE.DegreeAbrreviation END 
               FROM  CandidateResume AS CR WITH (NOLOCK)
                INNER JOIN ResumeEducation AS RE WITH (NOLOCK) ON  RE.ResumeID = CR.ResumeID
               WHERE CR.CandidateID = @CandidateID)

		  SELECT * from CTE


		SET NOCOUNT OFF;
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

