CREATE PROCEDURE [Usp_Get_EmploymentWorkersCompORLiabilityInsDocument]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 18-01-2016
	-- Description	:  get EmploymentWorkersCompORLiabilityInsDocument for individual 
	-- Parameters	: Exec [Usp_Get_EmploymentWorkersCompORLiabilityInsDocument] @ClientHiringDocumentID=1
	-- =============================================
	@DocumentID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
				SELECT DocumentID
						,EmploymentWCorLInsID
						,DocumentName
						,DocumentFile
						,DocumentExtension
						,DocumentType
						FROM EmploymentWorkersCompORLiabilityInsDocument WITH(NOLOCK)
						
					WHERE DocumentID = @DocumentID
			
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling		
	END CATCH;
END

GO

