CREATE PROCEDURE [USP_AI_IU_CandidatePastEmployment_Skills]

/*
Author		 : Sandip Patel.
Updated On	 : 08 April 2022
Description	 : CandidatePastEmployment.
Parameters	 : EXEC [USP_AI_IU_CandidatePastEmployment_Skills]
DECLARE 
*/
@CandidatePastEmploymentID INT = 0
,@SkillID VARCHAR(MAX)=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			
			UPDATE CandidatePastEmployment SET skillsid = @SkillID where CandidatePastEmploymentID = @CandidatePastEmploymentID
				
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

