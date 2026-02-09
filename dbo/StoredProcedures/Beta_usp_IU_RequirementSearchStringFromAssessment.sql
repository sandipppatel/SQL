

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert/Update RequirementSearchString From Assessment Candidate On Requirement Level
-- Parameters	: Exec [Usp_IU_RequirementSearchStringFromAssessment]
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementSearchStringFromAssessment]		        	
		@SearchString varchar(1000)=null	
		,@RequirementID	int=0
		,@UserID	int=0
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;				
 				BEGIN
					INSERT INTO  RequirementSearchString(SearchString,RequirementID,UserID,CreatedDate,CompanyID )
					VALUES(@SearchString,@RequirementID,@UserID,GETDATE(),@CompanyID )
				END		
		SET NOCOUNT OFF;		
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

