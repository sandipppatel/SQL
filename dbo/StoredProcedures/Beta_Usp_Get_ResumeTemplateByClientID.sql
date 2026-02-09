
CREATE PROCEDURE [Beta_Usp_Get_ResumeTemplateByClientID]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 2-10-2020
	-- Description	: Client Resume Template Document for individual ClientResumeTemplateID
	--Parameters	: Exec [Beta_Usp_Get_ResumeTemplateByClientID] @ClientID=159,@CompanyID=1
	-- =============================================
	@ClientID INT = 0,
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
		WHERE ClientID = @ClientID
		AND IsActive=1
		AND CompanyID=@CompanyID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

