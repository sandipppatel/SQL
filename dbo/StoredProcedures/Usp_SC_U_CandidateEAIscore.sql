
CREATE PROCEDURE[Usp_SC_U_CandidateEAIscore]
-- =========================================================
-- Author:		 Vishakha Thorave
-- Create date:  11/12/2021
-- Description:	 To Insert EAI Score
-- EXEC command: EXEC [Usp_SC_I_EAIscore] 67 122
-- ==========================================================
@EAIScore INT = 0,
@CandidateId INT = 0
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;
		declare @ScoreId int;		
		IF(@CandidateId > 0)
		    BEGIN
               update CandidateSurveyTxn
			   set 
				   EAI=@EAIScore,
				   ScoreDate=GetDate()
		        where CandidateID = @CandidateId
            END
		SELECT  1;
	END TRY
	BEGIN CATCH 
        EXEC dbo.Usperrorhandling;
	END CATCH;
    SET NOCOUNT OFF;
END

GO

