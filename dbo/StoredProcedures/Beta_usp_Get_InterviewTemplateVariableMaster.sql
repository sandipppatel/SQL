

CREATE PROCEDURE [Beta_usp_Get_InterviewTemplateVariableMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 05/21/2021	
	-- =============================================
	@CompanyID tinyint=1
	,@InterviewTemplateVariableID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT InterviewTemplateVariableID
			,TemplateVariableText
			,TemplateVariableValue
			,CompanyID
			,TemplateType
		FROM InterviewTemplateVariableMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 InterviewTemplateVariableID = @InterviewTemplateVariableID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

