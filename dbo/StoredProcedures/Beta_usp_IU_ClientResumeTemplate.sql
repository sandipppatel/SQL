

CREATE PROCEDURE [Beta_usp_IU_ClientResumeTemplate]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 01/20/2020
	-- Description	: Insert or update ClientResumeTemplate for individual 
	/*
	Parameters	: Exec [Beta_usp_IU_ClientResumeTemplate] 
*/
	-- =============================================
	@ClientID INT = 0
	,@ResumeTemplateText VARCHAR(MAX) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ClientID <> 0 AND @ClientID IS NOT NULL)
			BEGIN
				IF (@ResumeTemplateText <> '' AND @ResumeTemplateText IS NOT NULL)
					BEGIN
						IF ( NOT EXISTS ( SELECT 1 FROM ClientResumeTemplate WITH (NOLOCK) WHERE ClientID = @ClientID))
							BEGIN
								INSERT INTO [dbo].ClientResumeTemplate (ClientID,ResumeTemplateText,CompanyID)
									VALUES (@ClientID,@ResumeTemplateText,@CompanyID)
							END
						ELSE
							BEGIN
								UPDATE [dbo].ClientResumeTemplate
									SET ResumeTemplateText = @ResumeTemplateText
										,CompanyID=@CompanyID
								WHERE @ClientID = @ClientID
							END
					END
				ELSE
					BEGIN
						DELETE ClientResumeTemplate
							WHERE ClientID = @ClientID
					END
			END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

