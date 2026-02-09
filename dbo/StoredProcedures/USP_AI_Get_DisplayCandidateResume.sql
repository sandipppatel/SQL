CREATE PROCEDURE [USP_AI_Get_DisplayCandidateResume] 

/*
Author		 : Sandip Patel.
Updated On	 : 08 April 2022
Description	 : Fecth records for Candidate Resume for Diplay
Parameters	 : EXEC [USP_AI_Get_DisplayCandidateResume]  '75052'
DECLARE 
*/
@CandidateID   INT          = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
			 SELECT [CandidateID],
						[HTMLResumeContent]
				FROM [DisplayCandidateResume] WITH (NOLOCK)
				WHERE [CandidateID] =  @CandidateID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

