

CREATE PROCEDURE [Beta_usp_Get_Requirement_ClientUpdateDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 23/09/2017
	-- Description	: Client Update Document for individual Requirement
	--Parameters	: Exec [Beta_usp_Get_Requirement_ClientUpdateDocument] @CompanyID=1, @RequirementID=1
	-- =============================================
	@CompanyID TINYINT=0
	,@RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RequirementID
			,FileDocument as FileContent
			,FileType
			,FileExtension
			,[FileName]
		FROM RequirementUpdateClient WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND  RequirementID = @RequirementID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

