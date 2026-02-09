

-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 21/03/2017
-- Description	: Insert/Update RequirementSearchString From Assessment Candidate On Requirement Level
-- Parameters	: Exec [Usp_IU_RequirementSearchStringFromAssessment]
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementSearchStringFromAssessment]		        	
		@SearchString varchar(1000)=null	
		,@RequirementID	int=0
		,@UserID	int=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;				
 				BEGIN
					INSERT INTO  RequirementSearchString(SearchString,RequirementID,UserID,CreatedDate)
					VALUES(@SearchString,@RequirementID,@UserID,GETDATE())
				END		
		SET NOCOUNT OFF;		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

