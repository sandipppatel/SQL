
CREATE PROCEDURE [Beta_usp_GetAllRequirementPostedOnPortal]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 27-05-2019	
	-- Description	: Get All Records for Requirement Posted on Portal
	--Parameters	: 
	/*Exec [Beta_usp_GetAllRequirementPostedOnPortal] 
				 @CompanyID=1,
				 @RequirementID =46153
	 */
	-- =============================================
	@CompanyID tinyint=1,
	@RequirementID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RCTxn.RequirementID,RequirementPostedOn as PortalNameID,RequirementPostedText as PortalPostedText 
			FROM RequirementPostedOnPortalTxn RCTxn WITH(NOLOCK) 
		JOIN RequirementMaster RM WITH(NOLOCK) ON
		RCTxn.RequirementID=RM.RequirementID
		WHERE RCTxn.RequirementID=@RequirementID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

