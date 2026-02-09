

CREATE PROCEDURE [Beta_Usp_App_GetAll_CandidateJobSearchPriority]
-- =============================================
	-- Author       : SURBHI YADAV
	-- Create date	: 2/10/2021
	-- Description	: Get  JobSearchPriority
	-- Parameters	: Exec [Beta_Usp_App_GetAll_CandidateJobSearchPriority] 360596
-- =============================================
-- Add the parameters for the stored procedure here		
@JobSearchPriorityID int = 0

AS

BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;

	
					
						SELECT 
					    CSPM.JobSearchPriorityID,
                        CSPM.JobSearchPriorityText,
						CSPM.CompanyID 
						FROM JobSearchPriorityMaster CSPM WITH (NOLOCK)
						ORDER BY  JobSearchPriorityID
						--WHERE CJSP.CandidateID = @CandidateID
   
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
		SELECT 0
	END CATCH;
END

GO

