
CREATE PROCEDURE [Beta_usp_Get_Interview_ReferenceDocument]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06-12-2018
-- Description	: Get interview details log 
--Parameters	: Exec [Beta_usp_Get_Interview_ReferenceDocument] 
	-- =============================================
 @InterviewDetailID INT =0
 ,@CompanyID TINYINT =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	SELECT  I.RefDocumentName
		,I.RefDocumentFile
		,I.RefDocumentType
		FROM InterviewDetail I WITH(NOLOCK)												
		WHERE I.InterviewDetailID = @InterviewDetailID
	AND I.CompanyID=@CompanyID					
	
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

