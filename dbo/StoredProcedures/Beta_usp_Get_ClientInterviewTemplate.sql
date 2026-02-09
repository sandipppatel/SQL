

CREATE PROCEDURE [Beta_usp_Get_ClientInterviewTemplate]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 05/14/2021
	-- Description	: ClientInterviewTemplate for individual ClientHiringEmailID	
	-- =============================================
@ClientInterviewTemplateID INT=0
,@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientInterviewTemplateID
				,ClientID
				,InterviewTemplateText
				,InterviewTitleText
				,IsActive				
				,CompanyID
				,IsDefault
				,TemplateType
		FROM ClientInterviewTemplate WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND ClientInterviewTemplateID = @ClientInterviewTemplateID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

