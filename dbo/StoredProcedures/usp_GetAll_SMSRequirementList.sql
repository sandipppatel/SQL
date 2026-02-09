



CREATE PROCEDURE [usp_GetAll_SMSRequirementList]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 12-01-2018
-- Description	: Get All SMS Requirement List
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select Distinct RM.RequirementID,RM.RequirementCode from SMSMaster SMS With(NOLOCK)
				Inner Join RequirementMaster RM With(NOLOCK) ON SMS.RequirementID = RM.RequirementID
				Order by RM.RequirementCode ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

