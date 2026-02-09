
CREATE PROCEDURE [Beta_usp_GetAll_SMSClientList]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 5-3-2019
-- Description	: Get All SMS Client List Requirement Based
-- =============================================
@CompanyID TINYINT=0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		Select Distinct CM.ClientID,CM.ClientName from SMSMaster SMS With(NOLOCK)
			Inner Join RequirementMaster RM With(NOLOCK) ON SMS.RequirementID = RM.RequirementID
			Inner Join ClientMaster CM With(NOLOCK) ON CM.ClientID = RM.ClientID
			Where SMS.CompanyID=@CompanyID	
			Order by CM.ClientName ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

