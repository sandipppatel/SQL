CREATE PROCEDURE [Usp_Delete_EmploymentWorkersCompORLiabilityInsDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	:  delete EmploymentWorkersCompORLiabilityInsDocument] for individual 
	-- Parameters	: Exec [Usp_Delete_EmploymentWorkersCompORLiabilityInsDocument] @ClientHiringDocumentID=1
	-- =============================================
	@DocumentID INT = 0
	,@EmploymentWCorLInsID INT=0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
				DELETE FROM  EmploymentWorkersCompORLiabilityInsDocument WHERE 
					DocumentID=@DocumentID

				SELECT  EDOC.DocumentID
						,EDOC.EmploymentWCorLInsID
						,EDOC.DocumentName
						,EDOC.DocumentFile
						,EDOC.DocumentExtension
						,EDOC.DocumentType 
					FROM EmploymentWorkersCompORLiabilityInsDocument EDOC WITH(NOLOCK) 
					WHERE EDOC.EmploymentWCorLInsID=@EmploymentWCorLInsID

			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

