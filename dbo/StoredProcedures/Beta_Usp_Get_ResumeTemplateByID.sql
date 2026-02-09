
CREATE PROCEDURE [Beta_Usp_Get_ResumeTemplateByID]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 31-oct-2018
	-- Description	: Client Resume Template Document for individual ClientResumeTemplateID
	--Parameters	: Exec [Beta_Usp_Get_ResumeTemplate] @ClientResumeTemplateID=1,@CompanyID=1
	-- =============================================
	@ClientResumeTemplateID INT = 0,
	@CompanyID tinyint=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT ClientResumeTemplateID
					,FileDocument
					,FileType
					,FileExtension
					,[FileName]
					,ClientID
					,UserName = (SELECT TOP 1 DisplayUserName FROM UserMaster UM WITH(NOLOCK) WHERE UM.UserID = ClientResumeTemplateDocument.CreatedBy)
					,CreatedDate	
					,IsActive				
		FROM ClientResumeTemplateDocument WITH (NOLOCK)
		WHERE ClientResumeTemplateID = @ClientResumeTemplateID
		AND CompanyID=@CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

