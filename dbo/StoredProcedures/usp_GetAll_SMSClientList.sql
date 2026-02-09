



CREATE PROCEDURE [usp_GetAll_SMSClientList]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 12-01-2018
-- Description	: Get All SMS Client List Requirement Based
-- =============================================
 

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select Distinct CM.ClientID,CM.ClientName from SMSMaster SMS With(NOLOCK)
			Inner Join RequirementMaster RM With(NOLOCK) ON SMS.RequirementID = RM.RequirementID
			Inner Join ClientMaster CM With(NOLOCK) ON CM.ClientID = RM.ClientID			
			Order by CM.ClientName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

