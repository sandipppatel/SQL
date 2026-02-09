

CREATE PROCEDURE [Beta_usp_Get_ClientResumeTemplate]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 20-01-2020
	-- Description	: ClientResumeTemplate for individual 
	--Parameters	: Exec [Beta_usp_Get_ClientResumeTemplate] 
	-- =============================================
	@CompanyID tinyint=1
	,@ClientID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ResumeTemplateID
			,ClientID
			,ResumeTemplateText
			,CompanyID
		FROM ClientResumeTemplate WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND ClientID = @ClientID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

