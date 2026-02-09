

CREATE PROCEDURE [USP_SC_Get_RequirementDocument]
-- =============================================
-- Author		: Sunil Patel
-- Created date	: 19th April 2022
-- Description	: Get Single Record of dbo.RequirementDocument
-- Parameters	: Exec [USP_SC_Get_RequirementDocument] @RequirementID=1
						
-- =============================================
 -- Parameters for RequirementDocument Table
 @RequirementID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
				RequirementDocumentID 
				,[RequirementID]
				,[FileName]
				,[FileType]
				,[FileExtension]
				,[FileContent]
				,[FileUploadedDate]
				,[FileUploadedBy]
				,[CompanyID]
  		FROM dbo.RequirementDocument WITH(NOLOCK)
  		WHERE RequirementID= @RequirementID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

