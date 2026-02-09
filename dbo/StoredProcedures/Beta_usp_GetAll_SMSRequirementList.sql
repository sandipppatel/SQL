CREATE PROCEDURE [Beta_usp_GetAll_SMSRequirementList]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 4-3-2019
-- Description	: Get All SMS Requirement List
-- =============================================
 @CompanyID TINYINT=0

AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		SELECT DISTINCT RM.RequirementID,RM.RequirementCode,RM.ClientID from SMSMaster SMS With(NOLOCK)
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON SMS.RequirementID = RM.RequirementID
				WHERE RM.CompanyID=@CompanyID
				ORDER BY RM.RequirementCode ASC
  	
	END TRY       
		BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

