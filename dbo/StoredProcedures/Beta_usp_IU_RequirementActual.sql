
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	-- Description: Insert/update RequirementMaster
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementActual]
@CompanyID TINYINT=NULL
,@RequirementID INT = 0
,@ActualRequirement VARCHAR(MAX) = NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		UPDATE  RequirementMaster SET ActualRequirement = @ActualRequirement 				  
		WHERE  RequirementID = @RequirementID			 			
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

