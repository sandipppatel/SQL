CREATE PROCEDURE [Beta_usp_Get_ControlValidationRuleMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06/17/2021
	-- Description	: ControlValidationRuleMaster for individual ControlValidationRuleMasterID	
	-- =============================================
	@CompanyID tinyint=1
	,@ControlValidationRuleMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ControlValidationRuleMasterID
			,Name
			,[Rule]
			,ErrorMessage
			,CompanyID			
		FROM ControlValidationRuleMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ControlValidationRuleMasterID = @ControlValidationRuleMasterID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

